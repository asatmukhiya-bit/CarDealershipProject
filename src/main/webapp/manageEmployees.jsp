<%@ page import="com.dealership.dao.UserDAO, java.util.*" %>
<%
    // Session Guard - Protect page from unauthorized access
    if(session.getAttribute("role") == null || !"ADMIN".equals(session.getAttribute("role"))) {
        response.sendRedirect("index.jsp");
        return;
    }

    UserDAO userDAO = new UserDAO();
    ArrayList<Map<String, String>> employees = userDAO.getAllEmployees();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Manage Employees Workspace | DriveWithUs</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Segoe UI', sans-serif; }
        body { background-color: #0f111a; color: #e1e1e6; display: flex; min-height: 100vh; }
        
        /* Sidebar Styling */
        .sidebar { width: 260px; background-color: #161925; border-right: 1px solid rgba(255,255,255,0.05); padding: 30px 20px; display: flex; flex-direction: column; justify-content: space-between; }
        .brand-logo { color: #ffffff; font-size: 1.5rem; font-weight: 700; }
        .brand-logo span { color: #e50914; }
        .nav-links { list-style: none; margin-top: 40px; }
        .nav-item a { color: #aaaaaa; text-decoration: none; padding: 12px 16px; display: block; border-radius: 8px; }
        .nav-item a:hover { background: rgba(229, 9, 20, 0.1); color: #ffffff; }
        .logout-btn { background-color: #e50914; color: white; text-decoration: none; text-align: center; padding: 12px; border-radius: 8px; font-weight: 600; }
        
        /* Main Layout */
        .main-content { flex: 1; padding: 40px; overflow-y: auto; }
        .welcome-header { margin-bottom: 30px; border-bottom: 1px solid rgba(255,255,255,0.05); padding-bottom: 20px; }
        .welcome-header h2 { font-size: 1.8rem; color: #ffffff; }
        .welcome-header p { color: #e50914; font-weight: 600; margin-top: 5px; letter-spacing: 0.5px; }
        
        /* Tab Menu Grid */
        .options-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 15px; margin-bottom: 35px; }
        .opt-card { background-color: #161925; border: 1px solid rgba(255,255,255,0.05); padding: 20px; border-radius: 8px; text-align: center; color: white; font-weight: 600; cursor: pointer; transition: all 0.3s ease; }
        .opt-card:hover, .opt-card.active-tab { background-color: rgba(229, 9, 20, 0.15); border-color: #e50914; box-shadow: 0 4px 15px rgba(229,9,20,0.2); }
        
        /* Content Panel Containers */
        .panel { background-color: #161925; border-radius: 12px; padding: 30px; box-shadow: 0 4px 20px rgba(0,0,0,0.2); display: none; }
        .panel.show-panel { display: block; }
        .panel h3 { font-size: 1.2rem; margin-bottom: 20px; color: #ffffff; border-left: 4px solid #e50914; padding-left: 12px; }
        
        /* NEW FIXED HEIGHT & SCROLLBAR FOR OPTION 1 TABLE */
        .table-scroll-container {
            width: 100%;
            max-height: 530px; /* Constrains display height to roughly 10 data rows */
            overflow-y: auto;
            border-radius: 8px;
            border: 1px solid rgba(255, 255, 255, 0.05);
        }

        /* Scrollbar aesthetics matching custom theme */
        .table-scroll-container::-webkit-scrollbar, .select-scroll::-webkit-scrollbar {
            width: 8px;
        }
        .table-scroll-container::-webkit-scrollbar-track, .select-scroll::-webkit-scrollbar-track {
            background: #161925;
        }
        .table-scroll-container::-webkit-scrollbar-thumb, .select-scroll::-webkit-scrollbar-thumb {
            background: #2a2f45;
            border-radius: 4px;
        }
        .table-scroll-container::-webkit-scrollbar-thumb:hover, .select-scroll::-webkit-scrollbar-thumb:hover {
            background: #e50914;
        }

        /* Dropdowns & Forms Controls */
        .select-scroll { width: 100%; max-width: 400px; padding: 12px; background: #1f2335; border: 1px solid rgba(255,255,255,0.1); border-radius: 6px; color: white; font-size: 1rem; outline: none; margin-bottom: 20px; }
        .form-group { margin-bottom: 18px; max-width: 400px; }
        .form-group label { display: block; color: #aaaaaa; font-size: 0.85rem; margin-bottom: 8px; }
        .form-group input { width: 100%; padding: 12px; background: rgba(255, 255, 255, 0.05); border: 1px solid rgba(255,255,255,0.1); border-radius: 6px; color: #ffffff; font-size: 0.95rem; outline: none; }
        .form-group input:focus { border-color: #e50914; }
        
        /* Action Buttons */
        .action-btn { padding: 12px 24px; background-color: #e50914; border: none; border-radius: 6px; color: white; cursor: pointer; font-weight: 600; text-transform: uppercase; font-size: 0.85rem; transition: background 0.2s; }
        .action-btn:hover { background-color: #ff1523; }
        .delete-btn { background-color: #ff3344; }
        .delete-btn:hover { background-color: #ff5566; }
        
        /* Output Cards display profile grids */
        .detail-display-card { background: #1f2335; border-radius: 8px; padding: 20px; margin-top: 15px; border: 1px dashed rgba(255,255,255,0.1); display: none; max-width: 500px; }
        .detail-display-card p { margin-bottom: 10px; font-size: 1rem; }
        .detail-display-card strong { color: #4da6ff; }

        /* Modern Table Styling */
        .data-table { width: 100%; border-collapse: separate; border-spacing: 0; text-align: left; }
        .data-table th { background-color: #1f2335; color: #ffffff; padding: 16px 18px; font-size: 0.85rem; text-transform: uppercase; border-bottom: 2px solid rgba(255,255,255,0.05); position: sticky; top: 0; z-index: 5; }
        .data-table td { padding: 16px 18px; border-bottom: 1px solid rgba(255,255,255,0.05); color: #ffffff; }
        .data-table tr:hover td { background-color: rgba(255, 255, 255, 0.02); }
        
        /* Alerts */
        .alert-msg { color: #00ff87; margin-bottom: 15px; font-weight: 600; }
    </style>
    
    <script>
        // FIXED JavaScript method declarations (Removed 'public' to prevent compilation freezing)
        function switchTab(tabId, element) {
            var panels = document.getElementsByClassName('panel');
            for (var i = 0; i < panels.length; i++) {
                panels[i].classList.remove('show-panel');
            }
            document.getElementById(tabId).classList.add('show-panel');
            
            var cards = document.getElementsByClassName('opt-card');
            for (var i = 0; i < cards.length; i++) {
                cards[i].classList.remove('active-tab');
            }
            element.classList.add('active-tab');
        }

        // Live JavaScript Lookup arrays holding dataset mapped directly from Java list
        var staffData = {
            <% for(Map<String, String> emp : employees) { %>
                "<%= emp.get("id") %>": { "name": "<%= emp.get("name") %>", "email": "<%= emp.get("email") %>" },
            <% } %>
        };

        // Populate search/view module details block
        function displayDetails(selectId, targetDisplayCardId) {
            var selectedId = document.getElementById(selectId).value;
            var card = document.getElementById(targetDisplayCardId);
            
            if(selectedId && staffData[selectedId]) {
                document.getElementById(targetDisplayCardId + '_id').innerText = '#00' + selectedId;
                document.getElementById(targetDisplayCardId + '_name').innerText = staffData[selectedId].name;
                document.getElementById(targetDisplayCardId + '_email').innerText = staffData[selectedId].email;
                card.style.display = 'block';
            } else {
                card.style.display = 'none';
            }
        }

        // Populate the input fields inside update block form dynamically
        function populateEditForm() {
            var selectedId = document.getElementById('editSelect').value;
            if(selectedId && staffData[selectedId]) {
                document.getElementById('edit_empId').value = selectedId;
                document.getElementById('edit_empName').value = staffData[selectedId].name;
                document.getElementById('edit_empEmail').value = staffData[selectedId].email;
                document.getElementById('editFormWrapper').style.display = 'block';
            } else {
                document.getElementById('editFormWrapper').style.display = 'none';
            }
        }

        // Double confirmation prompt intercept logic
        function confirmChanges(msg) {
            return confirm(msg);
        }
    </script>
</head>
<body>
    <div class="sidebar">
        <div>
            <div class="brand-logo">DriveWithUs<span>.</span></div>
            <ul class="nav-links">
                <li class="nav-item"><a href="adminDashboard.jsp">Back to Overview</a></li>
            </ul>
        </div>
        <a href="LogoutServlet" class="logout-btn">Log Out</a>
    </div>

    <div class="main-content">
        <div class="welcome-header">
            <h2>Welcome Admin!</h2>
            <p>What would you like to check on today?</p>
        </div>
        
        <% if(request.getParameter("msg") != null) { %>
            <div class="alert-msg"><%= request.getParameter("msg") %></div>
        <% } %>

        <div class="options-grid">
            <div class="opt-card active-tab" onclick="switchTab('viewAllPanel', this)">1. See All Employees</div>
            <div class="opt-card" onclick="switchTab('searchPanel', this)">2. Find Details By Name/ID</div>
            <div class="opt-card" onclick="switchTab('editPanel', this)">3. Edit Employee Records</div>
            <div class="opt-card" onclick="switchTab('deletePanel', this)">4. Delete Employees</div>
        </div>

        <div id="viewAllPanel" class="panel show-panel">
            <h3>Registered Sales Consultants Directory</h3>
            <div class="table-scroll-container">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Employee ID</th>
                            <th>Name</th>
                            <th>Email Address</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if(employees.isEmpty()) { %>
                            <tr><td colspan="3" style="text-align:center; color:#888;">No employee logs present in database.</td></tr>
                        <% } else {
                            for(Map<String, String> emp : employees) { %>
                            <tr>
                                <td style="color: #a1a1aa; font-weight:600;">#00<%= emp.get("id") %></td>
                                <td><strong><%= emp.get("name") %></strong></td>
                                <td style="color: #4da6ff;"><%= emp.get("email") %></td>
                            </tr>
                        <%   } 
                           } %>
                    </tbody>
                </table>
            </div>
        </div>

        <div id="searchPanel" class="panel">
            <h3>Look Up Consultant Records</h3>
            <label style="display:block; margin-bottom:8px; color:#aaa;">Select Target Employee Profile:</label>
            <select id="searchSelect" class="select-scroll" size="5" onchange="displayDetails('searchSelect', 'searchCard')">
                <% for(Map<String, String> emp : employees) { %>
                    <option value="<%= emp.get("id") %>">ID: <%= emp.get("id") %> | Name: <%= emp.get("name") %></option>
                <% } %>
            </select>
            
            <div id="searchCard" class="detail-display-card">
                <p>Employee ID: <strong id="searchCard_id"></strong></p>
                <p>Full Name: <strong id="searchCard_name"></strong></p>
                <p>Work Email: <strong id="searchCard_email"></strong></p>
            </div>
        </div>

        <div id="editPanel" class="panel">
            <h3>Modify Employee Records</h3>
            <label style="display:block; margin-bottom:8px; color:#aaa;">Select Target Employee to Edit:</label>
            <select id="editSelect" class="select-scroll" size="5" onchange="populateEditForm()">
                <% for(Map<String, String> emp : employees) { %>
                    <option value="<%= emp.get("id") %>">ID: <%= emp.get("id") %> | Name: <%= emp.get("name") %></option>
                <% } %>
            </select>

            <div id="editFormWrapper" style="display:none; margin-top:15px;">
                <form action="EmployeeManagementServlet" method="POST" onsubmit="return confirmChanges('Are you completely sure you want to save these modifications? Please re-verify.');">
                    <input type="hidden" name="action" value="update">
                    <input type="hidden" id="edit_empId" name="empId">
                    
                    <div class="form-group">
                        <label>Consultant Full Name</label>
                        <input type="text" id="edit_empName" name="empName" required>
                    </div>
                    <div class="form-group">
                        <label>Email Address</label>
                        <input type="email" id="edit_empEmail" name="empEmail" required>
                    </div>
                    <div class="form-group">
                        <label>Override Account Password</label>
                        <input type="password" name="empPassword" placeholder="Fill to assign new password">
                    </div>
                    
                    <button type="submit" class="action-btn">Save System Changes</button>
                </form>
            </div>
        </div>

        <div id="deletePanel" class="panel">
            <h3>Remove Staff Member</h3>
            <label style="display:block; margin-bottom:8px; color:#aaa;">Select Employee Profile to Delete:</label>
            <select id="deleteSelect" class="select-scroll" size="5" onchange="displayDetails('deleteSelect', 'deleteCard')">
                <% for(Map<String, String> emp : employees) { %>
                    <option value="<%= emp.get("id") %>">ID: <%= emp.get("id") %> | Name: <%= emp.get("name") %></option>
                <% } %>
            </select>

            <div id="deleteCard" style="display:none;">
                <div class="detail-display-card" id="deleteCardBox" style="display:block; margin-bottom:20px; border-color:#ff3344;">
                    <p>Employee ID: <strong id="deleteCard_id"></strong></p>
                    <p>Full Name: <strong id="deleteCard_name"></strong></p>
                    <p>Work Email: <strong id="deleteCard_email"></strong></p>
                </div>
                
                <form action="EmployeeManagementServlet" method="POST" onsubmit="return confirmChanges('CRITICAL WARNING: Are you sure you want to permanently delete this employee? This action cannot be undone.');">
                    <input type="hidden" name="action" value="delete">
                    <input type="hidden" id="delete_empId" name="empId">
                    <script>
                        document.getElementById('deleteSelect').addEventListener('change', function() {
                            document.getElementById('delete_empId').value = this.value;
                        });
                    </script>
                    <button type="submit" class="action-btn delete-btn">Terminate Contract Permanently</button>
                </form>
            </div>
        </div>

    </div>

</body>
</html>