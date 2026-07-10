<%@ page import="com.dealership.dao.CarDAO, java.util.*" %>
<%
    // Session Guard - Protect page from unauthorized access
    if(session.getAttribute("role") == null || !"ADMIN".equals(session.getAttribute("role"))) {
        response.sendRedirect("index.jsp");
        return;
    }

    CarDAO carDAO = new CarDAO();
    ArrayList<Map<String, String>> fleet = carDAO.getAllCars();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Manage Fleet Inventory | DriveWithUs</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Segoe UI', sans-serif; }
        body { background-color: #0f111a; color: #e1e1e6; display: flex; min-height: 100vh; }
        
        /* Sidebar Navigation Layout */
        .sidebar { width: 260px; background-color: #161925; border-right: 1px solid rgba(255,255,255,0.05); padding: 30px 20px; display: flex; flex-direction: column; justify-content: space-between; }
        .brand-logo { color: #ffffff; font-size: 1.5rem; font-weight: 700; }
        .brand-logo span { color: #e50914; }
        .nav-links { list-style: none; margin-top: 40px; }
        .nav-item a { color: #aaaaaa; text-decoration: none; padding: 12px 16px; display: block; border-radius: 8px; }
        .nav-item a:hover { background: rgba(229, 9, 20, 0.1); color: #ffffff; }
        .logout-btn { background-color: #e50914; color: white; text-decoration: none; text-align: center; padding: 12px; border-radius: 8px; font-weight: 600; }
        
        /* Central Workspace Panel */
        .main-content { flex: 1; padding: 40px; overflow-y: auto; }
        .welcome-header { margin-bottom: 30px; border-bottom: 1px solid rgba(255,255,255,0.05); padding-bottom: 20px; }
        .welcome-header h2 { font-size: 1.8rem; color: #ffffff; }
        .welcome-header p { color: #ffcc00; font-weight: 600; margin-top: 5px; letter-spacing: 0.5px; text-transform: uppercase; font-size: 0.85rem; }
        
        /* Interactive Tabs Grid */
        .options-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 15px; margin-bottom: 35px; }
        .opt-card { background-color: #161925; border: 1px solid rgba(255,255,255,0.05); padding: 20px; border-radius: 8px; text-align: center; color: white; font-weight: 600; cursor: pointer; transition: all 0.3s ease; }
        .opt-card:hover, .opt-card.active-tab { background-color: rgba(255, 204, 0, 0.1); border-color: #ffcc00; box-shadow: 0 4px 15px rgba(255,204,0,0.15); }
        
        /* Data Display Panels */
        .panel { background-color: #161925; border-radius: 12px; padding: 30px; box-shadow: 0 4px 20px rgba(0,0,0,0.2); display: none; }
        .panel.show-panel { display: block; }
        .panel h3 { font-size: 1.2rem; margin-bottom: 20px; color: #ffffff; border-left: 4px solid #ffcc00; padding-left: 12px; }
        
        /* Option 1 View Limiter - Fixed 10 Row Boundary Scrollbar Container */
        .table-scroll-container { width: 100%; max-height: 540px; overflow-y: auto; border-radius: 8px; border: 1px solid rgba(255, 255, 255, 0.05); }
        
        /* Scrollbar aesthetics */
        .table-scroll-container::-webkit-scrollbar, .select-scroll::-webkit-scrollbar { width: 8px; }
        .table-scroll-container::-webkit-scrollbar-track, .select-scroll::-webkit-scrollbar-track { background: #161925; }
        .table-scroll-container::-webkit-scrollbar-thumb, .select-scroll::-webkit-scrollbar-thumb { background: #2a2f45; border-radius: 4px; }
        .table-scroll-container::-webkit-scrollbar-thumb:hover, .select-scroll::-webkit-scrollbar-thumb:hover { background: #ffcc00; }

        /* Component Select List boxes */
        .select-scroll { width: 100%; max-width: 450px; padding: 12px; background: #1f2335; border: 1px solid rgba(255,255,255,0.1); border-radius: 6px; color: white; font-size: 1rem; outline: none; margin-bottom: 20px; }
        .form-group { margin-bottom: 18px; max-width: 450px; }
        .form-group label { display: block; color: #aaaaaa; font-size: 0.85rem; margin-bottom: 8px; }
        .form-group input, .form-group select { width: 100%; padding: 12px; background: rgba(255, 255, 255, 0.05); border: 1px solid rgba(255,255,255,0.1); border-radius: 6px; color: #ffffff; font-size: 0.95rem; outline: none; }
        .form-group input:focus, .form-group select:focus { border-color: #ffcc00; }
        
        /* Button UI Styles */
        .action-btn { padding: 12px 24px; background-color: #ffcc00; border: none; border-radius: 6px; color: #111; cursor: pointer; font-weight: 700; text-transform: uppercase; font-size: 0.85rem; transition: background 0.2s; }
        .action-btn:hover { background-color: #ffe066; }
        .delete-btn { background-color: #ff3344; color: white; }
        .delete-btn:hover { background-color: #ff5566; }
        
        /* Status Badges */
        .status-tag { display: inline-block; padding: 3px 8px; border-radius: 4px; font-size: 0.75rem; font-weight: 700; text-transform: uppercase; }
        .tag-available { background: rgba(0, 230, 118, 0.15); color: #00ff87; }
        .tag-sold { background: rgba(255, 51, 68, 0.15); color: #ff4d5e; }

        /* Output Summary Box Elements */
        .detail-display-card { background: #1f2335; border-radius: 8px; padding: 20px; margin-top: 15px; border: 1px dashed rgba(255,255,255,0.1); display: none; max-width: 500px; }
        .detail-display-card p { margin-bottom: 10px; font-size: 1rem; }
        .detail-display-card strong { color: #ffcc00; }

        /* Table structural grids */
        .data-table { width: 100%; border-collapse: separate; border-spacing: 0; text-align: left; }
        .data-table th { background-color: #1f2335; color: #ffffff; padding: 16px 18px; font-size: 0.85rem; text-transform: uppercase; position: sticky; top: 0; z-index: 5; border-bottom: 2px solid rgba(255,255,255,0.05); }
        .data-table td { padding: 16px 18px; border-bottom: 1px solid rgba(255,255,255,0.05); color: #ffffff; }
        .data-table tr:hover td { background-color: rgba(255, 255, 255, 0.02); }
        
        /* System Messaging Alerts */
        .alert-success { color: #00ff87; margin-bottom: 20px; font-weight: 600; background: rgba(0, 255, 135, 0.05); padding: 12px; border-radius: 6px; border: 1px solid rgba(0, 255, 135, 0.1); }
        .alert-error { color: #ff3344; margin-bottom: 20px; font-weight: 600; background: rgba(255, 51, 68, 0.05); padding: 12px; border-radius: 6px; border: 1px solid rgba(255, 51, 68, 0.1); }
    </style>
    
    <script>
        // Frontend tab controller switches visible sections
        function switchTab(panelId, tabCard) {
            var panels = document.getElementsByClassName('panel');
            for (var i = 0; i < panels.length; i++) {
                panels[i].classList.remove('show-panel');
            }
            document.getElementById(panelId).classList.add('show-panel');
            
            var cards = document.getElementsByClassName('opt-card');
            for (var i = 0; i < cards.length; i++) {
                cards[i].classList.remove('active-tab');
            }
            tabCard.classList.add('active-tab');
        }

        // Live Javascript Lookup map populated instantly via backend records
        var inventoryMap = {
            <% for(Map<String, String> car : fleet) { %>
                "<%= car.get("id") %>": { "brand": "<%= car.get("brand") %>", "model": "<%= car.get("model") %>", "price": "<%= car.get("price") %>", "status": "<%= car.get("status") %>" },
            <% } %>
        };

        // Populates target visual dashboard info cards for selection scrollbar
        function updateDisplayCard(selectSourceId, displayBoxId) {
            var id = document.getElementById(selectSourceId).value;
            var box = document.getElementById(displayBoxId);
            
            if(id && inventoryMap[id]) {
                document.getElementById(displayBoxId + '_id').innerText = '#' + id;
                document.getElementById(displayBoxId + '_title').innerText = inventoryMap[id].brand + ' ' + inventoryMap[id].model;
                document.getElementById(displayBoxId + '_val').innerText = 'Rs. ' + inventoryMap[id].price;
                document.getElementById(displayBoxId + '_state').innerText = inventoryMap[id].status;
                box.style.display = 'block';
            } else {
                box.style.display = 'none';
            }
        }

        // Pre-fills editable elements inside option 3 form fields
        function populateVehicleForm() {
            var id = document.getElementById('editSelect').value;
            if(id && inventoryMap[id]) {
                document.getElementById('edit_carId').value = id;
                document.getElementById('edit_brand').value = inventoryMap[id].brand;
                document.getElementById('edit_model').value = inventoryMap[id].model;
                document.getElementById('edit_price').value = inventoryMap[id].price;
                document.getElementById('edit_status').value = inventoryMap[id].status;
                document.getElementById('editFormContainer').style.display = 'block';
            } else {
                document.getElementById('editFormContainer').style.display = 'none';
            }
        }

        // Standard modal pop-up intercept handler
        function promptConfirmation(alertText) {
            return confirm(alertText);
        }
    </script>
</head>
<body>

    <div class="sidebar">
        <div>
            <div class="brand-logo">DriveWithUs<span>.</span></div>
            <ul class="nav-links">
                <li class="nav-item"><a href="adminDashboard.jsp"> Back to Overview</a></li>
            </ul>
        </div>
        <a href="LogoutServlet" class="logout-btn">Log Out</a>
    </div>

    <div class="main-content">
        <!-- Spec-Specified Custom Greeting Header -->
        <div class="welcome-header">
            <h2>Hello Admin,</h2>
            <p>what's in your mood dude!!</p>
        </div>
        
        <!-- Action Notification Blocks -->
        <% if(request.getParameter("msg") != null) { %>
            <div class="alert-success"><%= request.getParameter("msg") %></div>
        <% } %>
        <% if(request.getParameter("error") != null) { %>
            <div class="alert-error"><%= request.getParameter("error") %></div>
        <% } %>

        <!-- Core Options Navigation Center -->
        <div class="options-grid">
            <div class="opt-card active-tab" onclick="switchTab('viewPanel', this)">1. See All Cars</div>
            <div class="opt-card" onclick="switchTab('addPanel', this)">2. Add New Vehicle</div>
            <div class="opt-card" onclick="switchTab('editPanel', this)">3. Edit Vehicle Profile</div>
            <div class="opt-card" onclick="switchTab('deletePanel', this)">4. Remove Erroneous Stock</div>
        </div>

        <!-- PANEL 1: SEE ALL CARS (With 10 Row Maximum Height Boundary + Scrollbar) -->
        <div id="viewPanel" class="panel show-panel">
            <h3>Dealership Showroom Floor Records</h3>
            <div class="table-scroll-container">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Stock ID</th>
                            <th>Brand Manufacture</th>
                            <th>Model Name</th>
                            <th>Valuation Price</th>
                            <th>Lot Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if(fleet == null || fleet.isEmpty()) { %>
                            <tr><td colspan="5" style="text-align:center; color:#888;">No active vehicle stock profiles registered in database.</td></tr>
                        <% } else {
                            for(Map<String, String> car : fleet) { %>
                            <tr>
                                <td style="color:#a1a1aa; font-weight:600;">#<%= car.get("id") %></td>
                                <td><%= car.get("brand") %></td>
                                <td style="font-weight:700;"><%= car.get("model") %></td>
                                <td style="color:#ffcc00; font-weight:700;">Rs. <%= car.get("price") %></td>
                                <td>
                                    <% if("SOLD".equals(car.get("status"))) { %>
                                        <span class="status-tag tag-sold">Sold</span>
                                    <% } else { %>
                                        <span class="status-tag tag-available">Available</span>
                                    <% } %>
                                </td>
                            </tr>
                        <%   } 
                           } %>
                    </tbody>
                </table>
            </div>
        </div>

        <!-- PANEL 2: ADD NEW VEHICLE -->
        <div id="addPanel" class="panel">
            <h3>Add New Vehicle into Inventory</h3>
            <form action="CarManagementServlet" method="POST">
                <input type="hidden" name="action" value="add">
                
                <div class="form-group">
                    <label>Brand Manufacturer</label>
                    <input type="text" name="carBrand" placeholder="e.g., Maruti Suzuki, Hyundai, Tata" required>
                </div>
                <div class="form-group">
                    <label>Model Name</label>
                    <input type="text" name="carModel" placeholder="e.g., Swift, Creta, Nexon" required>
                </div>
                <div class="form-group">
                    <label>Ex-Showroom Base Price (Rs.)</label>
                    <input type="number" step="0.01" name="carPrice" placeholder="e.g., 750000" required>
                </div>
                
                <button type="submit" class="action-btn">Insert Stock Profile</button>
            </form>
        </div>

        <!-- PANEL 3: EDIT VEHICLE DETAILS VIA SCROLLBAR LOOKUP WITH CONFIRMATION POPUP -->
        <div id="editPanel" class="panel">
            <h3>Modify Car Inventory Profiles</h3>
            <label style="display:block; margin-bottom:8px; color:#aaa;">Select Target Showroom Car to Modify:</label>
            <select id="editSelect" class="select-scroll" size="5" onchange="populateVehicleForm()">
                <% for(Map<String, String> car : fleet) { %>
                    <option value="<%= car.get("id") %>">Stock #<%= car.get("id") %> | <%= car.get("brand") %> <%= car.get("model") %></option>
                <% } %>
            </select>

            <div id="editFormContainer" style="display:none; margin-top:15px;">
                <form action="CarManagementServlet" method="POST" onsubmit="return promptConfirmation('Are you completely sure you want to save these inventory changes? Please re-verify pricing valuations.');">
                    <input type="hidden" name="action" value="update">
                    <input type="hidden" id="edit_carId" name="carId">
                    
                    <div class="form-group">
                        <label>Brand Manufacturer</label>
                        <input type="text" id="edit_brand" name="carBrand" required>
                    </div>
                    <div class="form-group">
                        <label>Model Name</label>
                        <input type="text" id="edit_model" name="carModel" required>
                    </div>
                    <div class="form-group">
                        <label>Base Price Valuation (Rs.)</label>
                        <input type="number" step="0.01" id="edit_price" name="carPrice" required>
                    </div>
                    <div class="form-group">
                        <label>Showroom Availability Status</label>
                        <select id="edit_status" name="carStatus">
                            <option value="AVAILABLE">AVAILABLE</option>
                            <option value="SOLD">SOLD</option>
                        </select>
                    </div>
                    
                    <button type="submit" class="action-btn">Commit Changes</button>
                </form>
            </div>
        </div>

        <!-- PANEL 4: REMOVE STOCK PERMANENTLY WITH CONFIRMATION POPUP -->
        <div id="deletePanel" class="panel">
            <h3>Remove Stock Item From System</h3>
            <label style="display:block; margin-bottom:8px; color:#aaa;">Select Vehicle Profile to Remove:</label>
            <select id="deleteSelect" class="select-scroll" size="5" onchange="updateDisplayCard('deleteSelect', 'deleteCard')">
                <% for(Map<String, String> car : fleet) { %>
                    <option value="<%= car.get("id") %>">Stock #<%= car.get("id") %> | <%= car.get("brand") %> <%= car.get("model") %></option>
                <% } %>
            </select>

            <div id="deleteCard" style="display:none;">
                <div class="detail-display-card" style="display:block; margin-bottom:20px; border-color:#ff3344;">
                    <p>Stock Unit Reference ID: <strong id="deleteCard_id"></strong></p>
                    <p>Vehicle Specifications: <strong id="deleteCard_title"></strong></p>
                    <p>Listed Price: <strong id="deleteCard_val"></strong></p>
                    <p>Current Status Label: <strong id="deleteCard_state"></strong></p>
                </div>
                
                <form action="CarManagementServlet" method="POST" onsubmit="return promptConfirmation('CRITICAL ACTION: Are you sure you want to completely scrub this vehicle profile from your inventory records?');">
                    <input type="hidden" name="action" value="delete">
                    <input type="hidden" id="delete_carId" name="carId">
                    <script>
                        // Synchronizes form submission parameter string with current active scrollbar element selection
                        document.getElementById('deleteSelect').addEventListener('change', function() {
                            document.getElementById('delete_carId').value = this.value;
                        });
                    </script>
                    <button type="submit" class="action-btn delete-btn">Scrub Stock Permanently</button>
                </form>
            </div>
        </div>

    </div>

</body>
</html>