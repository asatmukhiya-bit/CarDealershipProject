<%@ page import="com.dealership.dao.CarDAO, java.util.*" %>
<%
    // Session Guard
    if(session.getAttribute("role") == null || !"ADMIN".equals(session.getAttribute("role"))) {
        response.sendRedirect("index.jsp");
        return;
    }

    CarDAO reportDao = new CarDAO();
    ArrayList<Map<String, String>> financials = reportDao.getDetailedFinancialReport();
    ArrayList<Map<String, String>> totalInventory = reportDao.getAllCars(); // To track cars added
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Performance & Profit Reports | DriveWithUs</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Segoe UI', sans-serif; }
        body { background-color: #0f111a; color: #e1e1e6; display: flex; min-height: 100vh; }
        
        .sidebar { width: 260px; background-color: #161925; border-right: 1px solid rgba(255,255,255,0.05); padding: 30px 20px; display: flex; flex-direction: column; justify-content: space-between; }
        .brand-logo { color: #ffffff; font-size: 1.5rem; font-weight: 700; }
        .brand-logo span { color: #e50914; }
        .nav-links { list-style: none; margin-top: 40px; }
        .nav-item a { color: #aaaaaa; text-decoration: none; padding: 12px 16px; display: block; border-radius: 8px; font-weight: 500; }
        .nav-item a:hover { background: rgba(229, 9, 20, 0.1); color: #ffffff; }
        
        .main-content { flex: 1; padding: 40px; overflow-y: auto; }
        .header-panel { padding-bottom: 20px; border-bottom: 1px solid rgba(255,255,255,0.05); margin-bottom: 30px; }
        
        /* Filters */
        .filter-container { background: #161925; padding: 20px; border-radius: 10px; margin-bottom: 25px; display: flex; gap: 20px; align-items: center; }
        .filter-select { padding: 10px; background: #1f2335; border: 1px solid rgba(255,255,255,0.1); border-radius: 6px; color: white; outline: none; cursor: pointer; }
        
        /* Analytics Cards */
        .analytics-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 20px; margin-bottom: 30px; }
        .report-card { background: #161925; padding: 20px; border-radius: 10px; border-left: 4px solid #e50914; }
        .report-card.profit-card { border-left-color: #00ff87; }
        .card-lbl { font-size: 0.8rem; text-transform: uppercase; color: #888; margin-bottom: 5px; }
        .card-val { font-size: 1.6rem; font-weight: 700; color: #fff; }

        /* Report Table */
        .report-table { width: 100%; border-collapse: collapse; margin-top: 15px; }
        .report-table th { background-color: #1f2335; color: #aaa; padding: 12px 15px; font-size: 0.85rem; text-transform: uppercase; text-align: left; }
        .report-table td { padding: 14px 15px; border-bottom: 1px solid rgba(255,255,255,0.05); font-size: 0.95rem; }
        .margin-tag { color: #00ff87; font-weight: 700; }
    </style>
</head>
<body>

    <div class="sidebar">
        <div>
            <div class="brand-logo">DriveWithUs<span>.</span></div>
            <ul class="nav-links">
                <li class="nav-item"><a href="adminDashboard.jsp">← Back to Overview</a></li>
            </ul>
        </div>
        <a href="LogoutServlet" style="background-color: #e50914; color: white; text-decoration: none; text-align: center; padding: 12px; border-radius: 8px; font-weight: 600;">Log Out</a>
    </div>

    <div class="main-content">
        <div class="header-panel">
            <h2>Financial Performance Analytics</h2>
            <p style="color: #888; font-size: 0.9rem; margin-top: 4px;">Track dealership sales volumes, employee performance, and profit margins.</p>
        </div>

        <!-- Filter Controls -->
        <div class="filter-container">
            <div>
                <label style="font-size: 0.85rem; color: #aaa; margin-right: 10px;">Select Time Frame:</label>
                <select id="timeFrame" class="filter-select" onchange="filterData()">
                    <option value="all">All-Time Data</option>
                    <option value="lastMonth">Last Month</option>
                </select>
            </div>
        </div>

        <!-- Dynamic Summary Scorecards -->
        <div class="analytics-grid">
            <div class="report-card">
                <div class="card-lbl">Total Stock Added</div>
                <div class="card-val" id="totalAdded"><%= totalInventory.size() %> Units</div>
            </div>
            <div class="report-card">
                <div class="card-lbl">Total Units Sold</div>
                <div class="card-val" id="totalSold" style="color: #4da6ff;"><%= financials.size() %> Units</div>
            </div>
            <div class="report-card profit-card">
                <div class="card-lbl">Gross Profit Margin</div>
                <div class="card-val" id="grossMargin" style="color: #00ff87;">Calculated...</div>
            </div>
        </div>

        <!-- Detailed Audit Sheet -->
        <div style="background: #161925; padding: 25px; border-radius: 12px;">
            <h3 style="font-size: 1.1rem; margin-bottom: 15px;">Transaction Itemization Breakdown</h3>
            <table class="report-table">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Vehicle Model</th>
                        <th>Closing Consultant</th>
                        <th>Customer</th>
                        <th>Rate (Sold Price)</th>
                        <th>Net Margin Gained</th>
                    </tr>
                </thead>
                <tbody id="reportTableBody">
                    <!-- Loaded dynamically via JavaScript loop below -->
                </tbody>
            </table>
        </div>
    </div>

    <script>
        // Inject clean data objects into memory via server-side collection
        var transactionData = [
        <% for(Map<String, String> row : financials) { 
            double cost = Double.parseDouble(row.get("cost"));
            double price = Double.parseDouble(row.get("price"));
            double profit = price - cost;
            double marginPercent = (profit / price) * 100;
        %>
            {
                id: "<%= row.get("sale_id") %>",
                car: "<%= row.get("car").replace("\"", "\\\"") %>",
                seller: "<%= row.get("seller").replace("\"", "\\\"") %>",
                buyer: "<%= row.get("buyer").replace("\"", "\\\"") %>",
                date: "<%= row.get("date") %>",
                cost: <%= cost %>,
                price: <%= price %>,
                profit: <%= profit %>,
                margin: <%= Math.round(marginPercent * 10) / 10.0 %>
            },
        <% } %>
        ];

        function filterData() {
            var selectedFilter = document.getElementById('timeFrame').value;
            var tbody = document.getElementById('reportTableBody');
            tbody.innerHTML = '';

            var totalRevenue = 0;
            var totalProfit = 0;
            var soldCount = 0;

            // Date filtering logic rules
            var now = new Date();
            var oneMonthAgo = new Date();
            oneMonthAgo.setMonth(now.getMonth() - 1);

            transactionData.forEach(function(item) {
                var itemDate = new Date(item.date);
                var includeItem = true;

                if (selectedFilter === "lastMonth") {
                    includeItem = (itemDate >= oneMonthAgo && itemDate <= now);
                }

                if (includeItem) {
                    soldCount++;
                    totalRevenue += item.price;
                    totalProfit += item.profit;

                    var tr = document.createElement('tr');
                    tr.innerHTML = 
                        '<td>#00' + item.id + '</td>' +
                        '<td><strong>' + item.car + '</strong></td>' +
                        '<td>' + item.seller + '</td>' +
                        '<td>' + item.buyer + '</td>' +
                        '<td style="color:#ffcc00; font-weight:600;">Rs. ' + item.price.toLocaleString('en-IN') + '</td>' +
                        '<td class="margin-tag">+' + item.margin + '% (Rs. ' + item.profit.toLocaleString('en-IN') + ')</td>';
                    tbody.appendChild(tr);
                }
            });

            // Update card metrics
            document.getElementById('totalSold').innerText = soldCount + " Units";
            
            var overallMarginPercent = totalRevenue > 0 ? ((totalProfit / totalRevenue) * 100).toFixed(1) : 0;
            document.getElementById('grossMargin').innerText = overallMarginPercent + "%";
        }

        // Initialize table values instantly on screen show
        window.addEventListener('DOMContentLoaded', filterData);
    </script>
</body>
</html>