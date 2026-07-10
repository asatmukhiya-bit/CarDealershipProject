<%@ page import="com.dealership.dao.CarDAO, java.util.*" %>
<%
    // Session Security Guard
    if(session.getAttribute("role") == null || !"ADMIN".equals(session.getAttribute("role"))) {
        response.sendRedirect("index.jsp");
        return;
    }

    // Fetch operational logs for metric calculations
    CarDAO carDao = new CarDAO();
    ArrayList<Map<String, String>> sales = carDao.getSalesReport();
    ArrayList<Map<String, String>> fleet = carDao.getAllCars();

    // Calculate quick metrics for the dashboard cards
    int totalCars = fleet.size();
    int carsSold = sales.size();
    int carsAvailable = totalCars - carsSold;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Executive Dashboard | DriveWithUs</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        body {
            background-color: #0f111a; /* Sleek Dark Slate */
            color: #e1e1e6;
            display: flex;
            min-height: 100vh;
        }

        /* --- SIDEBAR DESIGN --- */
        .sidebar {
            width: 260px;
            background-color: #161925;
            border-right: 1px solid rgba(255, 255, 255, 0.05);
            padding: 30px 20px;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }

        .brand-logo {
            color: #ffffff;
            font-size: 1.5rem;
            font-weight: 700;
            letter-spacing: 1px;
            margin-bottom: 40px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .brand-logo span {
            color: #e50914; /* Red Admin Brand Mark */
        }

        .nav-links {
            list-style: none;
            display: flex;
            flex-direction: column;
            gap: 12px;
        }

        .nav-item a {
            color: #aaaaaa;
            text-decoration: none;
            padding: 12px 16px;
            display: block;
            border-radius: 8px;
            font-size: 0.95rem;
            font-weight: 500;
            transition: all 0.2s ease;
        }

        .nav-item.active a, .nav-item a:hover {
            background: rgba(229, 9, 20, 0.1);
            color: #ffffff;
            border-left: 4px solid #e50914;
        }

        .logout-btn {
            background-color: #e50914;
            color: white;
            text-decoration: none;
            text-align: center;
            padding: 12px;
            border-radius: 8px;
            font-weight: 600;
            font-size: 0.95rem;
            transition: background 0.3s ease;
        }

        .logout-btn:hover {
            background-color: #ff1523;
        }

        /* --- MAIN PANEL CONTENT --- */
        .main-content {
            flex: 1;
            padding: 40px;
            overflow-y: auto;
        }

        .header-panel {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 35px;
            border-bottom: 1px solid rgba(255, 255, 255, 0.05);
            padding-bottom: 20px;
        }

        .header-panel h2 {
            font-size: 1.8rem;
            font-weight: 600;
            color: #ffffff;
        }

        .admin-badge {
            background: rgba(229, 9, 20, 0.15);
            border: 1px solid #e50914;
            color: #e50914;
            padding: 6px 14px;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 700;
            text-transform: uppercase;
        }

        /* --- METRIC CARDS TRACKER --- */
        .metrics-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 24px;
            margin-bottom: 40px;
        }

        .card {
            background-color: #161925;
            border: 1px solid rgba(255, 255, 255, 0.03);
            border-radius: 12px;
            padding: 24px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.2);
        }

        .card-title {
            font-size: 0.85rem;
            text-transform: uppercase;
            color: #888888;
            letter-spacing: 0.5px;
            margin-bottom: 10px;
        }

        .card-value {
            font-size: 2rem;
            font-weight: 700;
            color: #ffffff;
        }

        /* --- DASHBOARD SECTIONS --- */
        .section-container {
            background-color: #161925;
            border-radius: 12px;
            padding: 30px;
            margin-bottom: 35px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.2);
        }

        .section-container h3 {
            font-size: 1.2rem;
            margin-bottom: 20px;
            color: #ffffff;
            font-weight: 600;
            border-left: 4px solid #e50914;
            padding-left: 12px;
        }

        /* --- SALES LOG SELECTOR COMPONENT STYLES --- */
        .sales-select-menu {
            width: 100%;
            max-width: 400px;
            padding: 14px;
            background-color: #1f2335;
            border: 1px solid rgba(255,255,255,0.1);
            border-radius: 6px;
            color: #ffffff;
            font-size: 0.95rem;
            outline: none;
            cursor: pointer;
            margin-bottom: 20px;
            transition: border-color 0.2s;
        }

        .sales-select-menu:focus {
            border-color: #4da6ff;
        }

        .sales-slips-container {
            display: flex;
            flex-direction: column;
            gap: 14px;
            margin-top: 10px;
        }

        .sales-slip-card {
            background: rgba(255,255,255,0.02);
            border-left: 4px solid #4da6ff;
            border-radius: 6px;
            padding: 16px 20px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }

        .slip-details h5 {
            color: #ffffff;
            font-size: 1.05rem;
            font-weight: 600;
            margin-bottom: 4px;
        }

        .slip-details p {
            color: #aaaaaa;
            font-size: 0.9rem;
        }

        .slip-meta {
            text-align: right;
        }

        .slip-id {
            color: #4da6ff;
            font-weight: 700;
            font-size: 0.9rem;
            display: block;
            margin-bottom: 4px;
        }

        .slip-date {
            color: #666666;
            font-size: 0.8rem;
        }

        .empty-slip-msg {
            color: #777777;
            font-style: italic;
            font-size: 0.95rem;
            padding: 10px 0;
        }
    </style>
</head>
<body>
    <div class="sidebar">
        <div>
            <div class="brand-logo">DriveWithUs<span>.</span></div>
            <ul class="nav-links">
                <li class="nav-item active"><a href="#">Overview Control</a></li>
                <li class="nav-item"><a href="manageEmployees.jsp">Manage Employees</a></li>
                <li class="nav-item"><a href="manageCars.jsp">Car Inventory</a></li>
                <li class="nav-item"><a href="NoticeBoardServlet">Notifications Stream</a></li>
               <li class="nav-item"><a href="viewReports.jsp">Performance Reports</a></li>
            </ul>
        </div>
        <a href="LogoutServlet" class="logout-btn">Log Out Session</a>
    </div>

    <div class="main-content">
        <div class="header-panel">
            <h2>Operations Control Center</h2>
            <div class="admin-badge">System Administrator</div>
        </div>

        <div class="metrics-grid">
            <div class="card">
                <div class="card-title">Fleet Size</div>
                <div class="card-value"><%= totalCars %></div>
            </div>
            <div class="card">
                <div class="card-title">Total Units Sold</div>
                <div class="card-value" style="color: #4dff88;"><%= carsSold %></div>
            </div>
            <div class="card">
                <div class="card-title">Available Inventory</div>
                <div class="card-value" style="color: #ffcc00;"><%= carsAvailable %></div>
            </div>
        </div>

        <div class="section-container">
            <h3>1. Showroom Floor Status</h3>
            <jsp:include page="viewCars.jsp" />
        </div>

        <!-- NEW: INTERACTIVE SALES LOG TERMINAL -->
        <div class="section-container">
            <h3>2. Dealership Real-Time Sales Log</h3>
            
            <label style="display: block; color: #aaaaaa; font-size: 0.85rem; margin-bottom: 8px; font-weight: 600; text-transform: uppercase;">Select Closing Consultant</label>
            <select id="salesEmployeeSelect" class="sales-select-menu" onchange="renderEmployeeSales()">
                <option value="">-- Choose Employee --</option>
            </select>

            <div id="salesSlipsOutput" class="sales-slips-container">
                <p class="empty-slip-msg">Select a consultant above to trace their transaction records.</p>
            </div>
        </div>
    </div>

    <script>
        // Memory Mapping Object for Sales Records
        var masterSalesLogMap = {};

        <% 
            if (sales != null && !sales.isEmpty()) {
                for(Map<String, String> row : sales) {
                    String sellerName = row.get("seller").replace("\"", "\\\"");
                    String carModel = row.get("car").replace("\"", "\\\"");
                    String buyerName = row.get("buyer").replace("\"", "\\\"");
                    String saleId = row.get("sale_id");
                    String dateStr = row.get("date");
        %>
                    if (!masterSalesLogMap["<%= sellerName %>"]) {
                        masterSalesLogMap["<%= sellerName %>"] = [];
                    }
                    masterSalesLogMap["<%= sellerName %>"].push({
                        id: "<%= saleId %>",
                        car: "<%= carModel %>",
                        buyer: "<%= buyerName %>",
                        date: "<%= dateStr %>"
                    });
        <% 
                }
            } 
        %>

        // Initialize the Consultant Dropdown menu dynamically on load
        window.addEventListener('DOMContentLoaded', function() {
            var selectMenu = document.getElementById('salesEmployeeSelect');
            var uniqueSellers = Object.keys(masterSalesLogMap);

            if (uniqueSellers.length === 0) {
                selectMenu.innerHTML = '<option value="">-- No Transactions Available --</option>';
                return;
            }

            uniqueSellers.forEach(function(seller) {
                var option = document.createElement('option');
                option.value = seller;
                option.innerText = seller;
                selectMenu.appendChild(option);
            });
        });

        // Loop through and display individual sales records
        function renderEmployeeSales() {
            var selectedSeller = document.getElementById('salesEmployeeSelect').value;
            var outputContainer = document.getElementById('salesSlipsOutput');

            // Clear previous outputs
            outputContainer.innerHTML = '';

            if (!selectedSeller) {
                outputContainer.innerHTML = '<p class="empty-slip-msg">Select a consultant above to see sales.</p>';
                return;
            }

            var logs = masterSalesLogMap[selectedSeller];

            if (!logs || logs.length === 0) {
                outputContainer.innerHTML = '<p class="empty-slip-msg">No transactions recorded for this employee.</p>';
                return;
            }

            // Loop through logs and build dynamic UI panels
            logs.forEach(function(deal) {
                var slipCard = document.createElement('div');
                slipCard.className = 'sales-slip-card';

                slipCard.innerHTML = 
                    '<div class="slip-details">' +
                        '<h5>' + deal.car + '</h5>' +
                        '<p>Sold To: <strong style="color: #ffffff;">' + deal.buyer + '</strong></p>' +
                    '</div>' +
                    '<div class="slip-meta">' +
                        '<span class="slip-id">#00' + deal.id + '</span>' +
                        '<span class="slip-date">' + deal.date + '</span>' +
                    '</div>';

                outputContainer.appendChild(slipCard);
            });
        }
    </script>
</body>
</html>