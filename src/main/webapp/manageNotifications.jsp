<%@ page import="java.util.*" %>
<%
    // Session Security Guard
    if(session.getAttribute("role") == null || !"ADMIN".equals(session.getAttribute("role"))) {
        response.sendRedirect("index.jsp");
        return;
    }

    // Fallback reroute check if data stream isn't pre-loaded
    if(request.getAttribute("noticeFeed") == null) {
        response.sendRedirect("NoticeBoardServlet");
        return;
    }
    // Extract the clean chronological stream list sent by the servlet
    List<Map<String, String>> notices = (List<Map<String, String>>) request.getAttribute("noticeFeed");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Notifications Hub | DriveWithUs</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Segoe UI', sans-serif; }
        body { background-color: #0f111a; color: #e1e1e6; display: flex; h: 100vh; overflow: hidden; }
        
        /* Sidebar Navigation Layout */
        .sidebar { width: 260px; background-color: #161925; border-right: 1px solid rgba(255,255,255,0.05); padding: 30px 20px; display: flex; flex-direction: column; justify-content: space-between; }
        .brand-logo { color: #ffffff; font-size: 1.5rem; font-weight: 700; }
        .brand-logo span { color: #e50914; }
        .nav-links { list-style: none; margin-top: 40px; }
        .nav-item a { color: #aaaaaa; text-decoration: none; padding: 12px 16px; display: block; border-radius: 8px; font-weight: 500; }
        .nav-item a:hover { background: rgba(229, 9, 20, 0.1); color: #ffffff; }
        .logout-btn { background-color: #e50914; color: white; text-decoration: none; text-align: center; padding: 12px; border-radius: 8px; font-weight: 600; }
        
        /* Main Panel Layout */
        .main-content { flex: 1; display: flex; flex-direction: column; background-color: #0f111a; }
        .header-panel { padding: 30px 40px; border-bottom: 1px solid rgba(255,255,255,0.05); background-color: #161925; }
        .header-panel h2 { font-size: 1.5rem; color: #ffffff; }
        .header-panel p { color: #8a8f9d; font-size: 0.9rem; margin-top: 4px; }
        
        /* Message Stream Feed Area */
        .stream-container { flex: 1; padding: 30px 40px; overflow-y: auto; display: flex; flex-direction: column; gap: 16px; }
        
        /* Custom Scrollbar for Stream Container */
        .stream-container::-webkit-scrollbar { width: 6px; }
        .stream-container::-webkit-scrollbar-track { background: #0f111a; }
        .stream-container::-webkit-scrollbar-thumb { background: #2a2f45; border-radius: 3px; }
        .stream-container::-webkit-scrollbar-thumb:hover { background: #e50914; }

        /* Individual Text Message Bubbles */
        .msg-bubble { background: #161925; padding: 18px; border-radius: 8px; border-left: 4px solid #00d2ff; max-width: 85%; box-shadow: 0 4px 10px rgba(0,0,0,0.15); transition: transform 0.2s; }
        .msg-bubble:hover { transform: translateX(2px); }
        .msg-bubble.admin-post { border-left-color: #e50914; }
        
        .msg-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 8px; font-size: 0.85rem; }
        .sender-name { font-weight: 700; color: #00d2ff; }
        .admin-post .sender-name { color: #e50914; }
        .timestamp { color: #5c6270; font-size: 0.8rem; }
        .message-body { color: #e1e1e6; font-size: 0.95rem; line-height: 1.5; word-break: break-word; }
        
        /* Floating Bottom Text Bar Controls */
        .input-bar-panel { padding: 25px 40px; background-color: #161925; border-top: 1px solid rgba(255,255,255,0.05); }
        .input-form { display: flex; gap: 15px; width: 100%; }
        .text-input { flex: 1; padding: 15px 20px; background: #1f2335; border: 1px solid rgba(255,255,255,0.1); border-radius: 8px; color: white; font-size: 1rem; outline: none; transition: border-color 0.2s; }
        .text-input:focus { border-color: #e50914; }
        
        .broadcast-btn { padding: 0 30px; background-color: #e50914; color: white; border: none; border-radius: 8px; font-weight: 600; cursor: pointer; text-transform: uppercase; font-size: 0.85rem; letter-spacing: 0.5px; transition: background 0.2s; }
        .broadcast-btn:hover { background-color: #ff1523; }
        
        .empty-notice { text-align: center; color: #5c6270; margin-top: 50px; font-style: italic; }
    </style>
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
        
        <div class="header-panel">
            <h2>Notifications Stream</h2>
            <p>Live announcements and collaborative team updates across the showroom floor.</p>
        </div>

        <div class="stream-container">
            <% if(notices == null || notices.isEmpty()) { %>
                <p class="empty-notice">The board is currently clear. No entries have been submitted yet.</p>
            <% } else {
                for(Map<String, String> post : notices) { 
                    boolean isAdmin = "Admin Office".equals(post.get("sender"));
            %>
                <div class="msg-bubble <%= isAdmin ? "admin-post" : "" %>">
                    <div class="msg-header">
                        <span class="sender-name"><%= post.get("sender") %></span>
                        <span class="timestamp"><%= post.get("posted_at").substring(0, 16) %></span>
                    </div>
                    <p class="message-body"><%= post.get("message") %></p>
                </div>
            <%   }
               } %>
        </div>

        <div class="input-bar-panel">
            <form action="NoticeBoardServlet" method="POST" class="input-form">
                <input type="text" name="noticeMsg" class="text-input" placeholder="Type an update or desk announcement to broadcast..." required autocomplete="off">
                <button type="submit" class="broadcast-btn">Broadcast</button>
            </form>
        </div>

    </div>

</body>
</html>