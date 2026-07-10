<%@ page import="com.dealership.dao.CarDAO, java.util.*" %>
<%
    // Initialize the DAO and fetch live database records
    CarDAO commonCarDao = new CarDAO();
    ArrayList<Map<String, String>> fleet = commonCarDao.getAllCars();
%>

<style>
    /* Styling preserved for dropdown elements and custom components */
    .dropdown-group-container {
        display: flex; 
        gap: 20px; 
        flex-wrap: wrap; 
        margin-top: 15px;
        background-color: #161925;
        padding: 25px;
        border-radius: 10px;
        box-shadow: 0 4px 15px rgba(0, 0, 0, 0.2);
    }

    .dropdown-field-box {
        flex: 1; 
        min-width: 200px;
    }

    .dropdown-field-box label {
        display: block; 
        color: #aaaaaa; 
        font-size: 0.85rem; 
        margin-bottom: 8px;
        font-weight: 600;
        text-transform: uppercase;
        letter-spacing: 0.5px;
    }

    .custom-select-menu {
        width: 100%; 
        padding: 14px; 
        background: #1f2335; 
        border: 1px solid rgba(255,255,255,0.1); 
        border-radius: 6px; 
        color: white; 
        font-size: 0.95rem; 
        outline: none;
        cursor: pointer;
        transition: border-color 0.2s;
    }

    .custom-select-menu:focus {
        border-color: #00d2ff;
    }

    .custom-select-menu:disabled {
        background: #11131c;
        color: #555866;
        cursor: not-allowed;
        border-color: rgba(255,255,255,0.02);
    }

    /* Visual output card matching your original custom detail presentation specs */
    .availability-result-card {
        background: #1f2335; 
        border-radius: 8px; 
        padding: 20px; 
        margin-top: 20px; 
        border: 1px dashed rgba(255,255,255,0.1); 
        display: none;
    }

    .status-badge {
        display: inline-block;
        padding: 5px 12px;
        border-radius: 20px;
        font-size: 0.8rem;
        font-weight: 800; 
        text-transform: uppercase;
        letter-spacing: 0.5px;
        text-align: center;
    }

    .status-available {
        background-color: rgba(0, 230, 118, 0.15);
        color: #00ff87; /* High-intensity neon green */
        border: 1px solid rgba(0, 230, 118, 0.3);
    }

    .status-sold {
        background-color: rgba(255, 51, 68, 0.15);
        color: #ff4d5e; /* Vibrant crimson red */
        border: 1px solid rgba(255, 51, 68, 0.3);
    }

    .car-bold {
        font-weight: 700;
        color: #ffffff;
    }
</style>

<div class="dropdown-group-container">
    <div class="dropdown-field-box">
        <label>Select Car Company</label>
        <select id="lookupBrand" class="custom-select-menu" onchange="onBrandChange()">
            <option value="">-- Select Company --</option>
        </select>
    </div>

    <div class="dropdown-field-box">
        <label>Select Model Name</label>
        <select id="lookupModel" class="custom-select-menu" disabled onchange="onModelChange()">
            <option value="">-- Select Model --</option>
        </select>
    </div>
</div>

<div id="availabilityOutputCard" class="availability-result-card">
    <div style="display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid rgba(255,255,255,0.05); padding-bottom: 12px; margin-bottom: 12px;">
        <h4 id="dispCarTitle" class="car-bold" style="font-size: 1.1rem;"></h4>
        <span id="dispCarStatusBadge" class="status-badge"></span>
    </div>
    <p style="margin: 0; font-size: 0.95rem; color: #a1a1aa;">Valuation: 
        <strong id="dispCarPrice" style="color: #ffcc00; font-weight: 700; margin-left: 5px;"></strong>
    </p>
</div>

<script>
    // Front-end Tree structure built via server array to keep page fluid and zero-reload
    var carStockDataTree = {};

    <% 
        if (fleet != null) {
            for(Map<String, String> vehicle : fleet) { 
                String bName = vehicle.get("brand").replace("\"", "\\\"");
                String mName = vehicle.get("model").replace("\"", "\\\"");
                String priceVal = vehicle.get("price");
                String statusState = vehicle.get("status");
    %>
                if (!carStockDataTree["<%= bName %>"]) {
                    carStockDataTree["<%= bName %>"] = {};
                }
                carStockDataTree["<%= bName %>"]["<%= mName %>"] = {
                    price: "<%= priceVal %>",
                    status: "<%= statusState %>"
                };
    <% 
            }
        } 
    %>

    // Automatically maps master brand manufacturers on script engine load
    window.addEventListener('DOMContentLoaded', function() {
        var compSelect = document.getElementById('lookupBrand');
        var manufacturersList = Object.keys(carStockDataTree);
        
        manufacturersList.forEach(function(company) {
            var el = document.createElement('option');
            el.value = company;
            el.innerHTML = company;
            compSelect.appendChild(el);
        });
    });

    // Manages primary cascading step when selection modifications hit Brand dropdown
    function onBrandChange() {
        var compBox = document.getElementById('lookupBrand');
        var modelBox = document.getElementById('lookupModel');
        var resultPanel = document.getElementById('availabilityOutputCard');
        
        var selectedComp = compBox.value;
        
        modelBox.innerHTML = '<option value="">-- Select Model --</option>';
        modelBox.disabled = true;
        resultPanel.style.display = 'none';
        
        if (selectedComp && carStockDataTree[selectedComp]) {
            var modelsList = Object.keys(carStockDataTree[selectedComp]);
            
            modelsList.forEach(function(model) {
                var el = document.createElement('option');
                el.value = model;
                el.innerHTML = model;
                modelBox.appendChild(el);
            });
            
            modelBox.disabled = false;
        }
    }

    // Handles drawing visual result badges and valuation strings instantly
    function onModelChange() {
        var compVal = document.getElementById('lookupBrand').value;
        var modelVal = document.getElementById('lookupModel').value;
        var resultPanel = document.getElementById('availabilityOutputCard');
        
        if (compVal && modelVal && carStockDataTree[compVal][modelVal]) {
            var carInfo = carStockDataTree[compVal][modelVal];
            
            document.getElementById('dispCarTitle').innerText = compVal + " " + modelVal;
            document.getElementById('dispCarPrice').innerText = "Rs. " + carInfo.price;
            
            var badge = document.getElementById('dispCarStatusBadge');
            badge.innerText = carInfo.status;
            
            if (carInfo.status === "SOLD") {
                badge.className = "status-badge status-sold";
            } else {
                badge.className = "status-badge status-available";
            }
            
            resultPanel.style.display = 'block';
        } else {
            resultPanel.style.display = 'none';
        }
    }
</script>   