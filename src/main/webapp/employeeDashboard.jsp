<%@ page import="com.dealership.dao.CarDAO, java.util.*" %>
<%
//Session Security Guard
if(session.getAttribute("role") == null || !"EMPLOYEE".equals(session.getAttribute("role"))) {
    response.sendRedirect("index.jsp");
    return;
}

// Redirect to servlet if the Stream API has not processed the feed yet
if(request.getAttribute("noticeFeed") == null) {
    response.sendRedirect("NoticeBoardServlet");
    return;
}

String empId = (String) session.getAttribute("empId");
String empName = (String) session.getAttribute("empName");
String empEmail = (String) session.getAttribute("userEmail");

// Catch the clean, filtered Stream list from the request attribute
List<Map<String, String>> notices = (List<Map<String, String>>) request.getAttribute("noticeFeed");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Employee Workspace | DriveWithUs</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        body {
            background-color: #0f111a; 
            color: #e1e1e6;
            display: flex;
            min-height: 100vh;
        }

        /* --- SIDEBAR DESIGN (Cyan Workspace Theme) --- */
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
        }

        .brand-logo span {
            color: #00d2ff; /* Cyan mark to represent employee panel */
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
        }

        .nav-item.active a {
            background: rgba(0, 210, 255, 0.1);
            color: #ffffff;
            border-left: 4px solid #00d2ff;
        }

        .logout-btn {
            background-color: #ff3344;
            color: white;
            text-decoration: none;
            text-align: center;
            padding: 12px;
            border-radius: 8px;
            font-weight: 600;
            font-size: 0.95rem;
        }

        /* --- MAIN CONTENT FRAME --- */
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
            color: #ffffff;
        }

        .emp-badge {
            background: rgba(0, 210, 255, 0.15);
            border: 1px solid #00d2ff;
            color: #00d2ff;
            padding: 6px 14px;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 700;
        }

        /* --- TWO-COLUMN ACTION FORMS GRID --- */
        .forms-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(320px, 1fr));
            gap: 30px;
            margin-bottom: 35px;
        }

        .section-container {
            background-color: #161925;
            border-radius: 12px;
            padding: 30px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.2);
        }

        .section-container h3 {
            font-size: 1.2rem;
            margin-bottom: 20px;
            color: #ffffff;
            border-left: 4px solid #00d2ff;
            padding-left: 12px;
        }

        /* --- STYLING FORM CONTROLS --- */
        .form-group {
            margin-bottom: 18px;
        }

        .form-group label {
            display: block;
            color: #aaaaaa;
            font-size: 0.85rem;
            margin-bottom: 8px;
        }

        .form-group input {
            width: 100%;
            padding: 12px;
            background: rgba(255, 255, 255, 0.05);
            border: 1px solid rgba(255, 255, 255, 0.1);
            border-radius: 6px;
            color: #ffffff;
            font-size: 0.95rem;
            outline: none;
        }

        .form-group input:focus {
            border-color: #00d2ff;
        }

        .action-submit-btn {
            width: 100%;
            padding: 12px;
            background-color: #00d2ff;
            color: #111111;
            border: none;
            border-radius: 6px;
            font-weight: 600;
            cursor: pointer;
            text-transform: uppercase;
            font-size: 0.85rem;
            letter-spacing: 0.5px;
            transition: all 0.2s ease;
        }

        .action-submit-btn:hover {
            background-color: #80e8ff;
            box-shadow: 0 4px 12px rgba(0, 210, 255, 0.3);
        }
    </style>
</head>
<body>

    <div class="sidebar">
        <div>
            <div class="brand-logo">DriveWithUs<span>.</span></div>
            <ul class="nav-links">
                <li class="nav-item active"><a href="#">Employee Desk</a></li>
            </ul>
        </div>
        <a href="LogoutServlet" class="logout-btn">Log Out Desk</a>
    </div>

    <div class="main-content">
        <div class="header-panel">
            <h2>Welcome Back, <%= empName %></h2>
            <div class="emp-badge">ID: #00<%= empId %> (Consultant)</div>
        </div>

        <div class="forms-grid">
            
            <div class="section-container">
                <h3>Manage Profile & Password</h3>
                <form action="EmployeeActionServlet" method="POST">
                    <input type="hidden" name="actionType" value="UPDATE_PROFILE">
                    <input type="hidden" name="empId" value="<%= empId %>">
                    
                    <div class="form-group">
                        <label>Your Registered Name</label>
                        <input type="text" name="empName" value="<%= empName %>" required>
                    </div>
                    <div class="form-group">
                        <label>Work Email Address (Read-only)</label>
                        <input type="email" value="<%= empEmail %>" style="color: #777; background: rgba(0,0,0,0.2);" readonly>
                    </div>
                    <div class="form-group">
                        <label>Update/Reset Password</label>
                        <input type="password" name="empPassword" placeholder="Enter new password" required>
                    </div>
                    <button type="submit" class="action-submit-btn">Save profile changes</button>
                </form>
            </div>

            <div class="section-container" style="display: flex; flex-direction: column; gap: 20px;">
    <h3>Workspace Notice Board</h3>
    
    <form action="NoticeBoardServlet" method="POST" style="display: flex; gap: 10px;">
        <input type="text" name="noticeMsg" placeholder="Share a deal update or broadcast a message to the group..." 
               style="flex: 1; padding: 12px; background: rgba(255,255,255,0.05); border: 1px solid rgba(255,255,255,0.1); border-radius: 6px; color: white; outline: none;" required>
        <button type="submit" class="action-submit-btn" style="width: auto; padding: 0 25px; background-color: #00d2ff; color: #111;">Broadcast</button>
    </form>

    <div style="max-height: 250px; overflow-y: auto; background: rgba(0,0,0,0.2); padding: 15px; border-radius: 8px; display: flex; flex-direction: column; gap: 12px; border: 1px solid rgba(255,255,255,0.02);">
        <% if(notices == null || notices.isEmpty()) { %>
            <p style="color: #777; text-align: center; font-size: 0.9rem;">No notice feeds broadcasted yet.</p>
        <% } else {
            for(Map<String, String> post : notices) { %>
                <div style="background: rgba(255,255,255,0.03); padding: 12px; border-radius: 6px; border-left: 3px solid #00d2ff;">
                    <div style="display: flex; justify-content: space-between; margin-bottom: 5px; font-size: 0.8rem;">
                        <strong style="color: #00d2ff;"><%= post.get("sender") %></strong>
                        <span style="color: #555;"><%= post.get("posted_at").substring(11, 16) %></span>
                    </div>
                    <p style="color: #e1e1e6; font-size: 0.9rem; word-break: break-word;"><%= post.get("message") %></p>
                </div>
        <%   }
           } %>
    </div>
</div>
            
        </div>

        <div class="section-container">
            <h3>Live Showroom Inventory Matrix</h3>
            <jsp:include page="viewCars.jsp" />
        </div>
    </div>

</body>
</html>