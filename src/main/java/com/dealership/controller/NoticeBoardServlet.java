package com.dealership.controller;

import com.dealership.dao.UserDAO;
import java.io.IOException;
import java.util.*;
import java.util.stream.Collectors;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/NoticeBoardServlet")
public class NoticeBoardServlet extends HttpServlet {

    // Handles fetching, streaming, and loading notices onto dashboards
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        UserDAO userDAO = new UserDAO();
        
        // Step 1: Extract the raw data list from the database
        ArrayList<Map<String, String>> rawList = userDAO.getAllRawNotices();
        
        // Step 2: Stream API Engine processing pipeline
        List<Map<String, String>> cleanStreamedNotices = rawList.stream()
            // Filter: Strip out any blank messages or corrupted inputs
            .filter(n -> n.get("message") != null && !n.get("message").trim().isEmpty())
            
            // Sort: Chronological arrangement based on timestamp strings (Latest First)
            .sorted((n1, n2) -> n2.get("posted_at").compareTo(n1.get("posted_at")))
            
            // Limit: Cap the memory boundary to the top 15 rows to prevent interface layout lag
            .limit(15)
            
            // Collect: Pack the stream pipeline elements back into a clean list collection
            .collect(Collectors.toList());
            
        // Step 3: Pass the clean streamed list into request context memory attribute
        request.setAttribute("noticeFeed", cleanStreamedNotices);
        
     // Inside NoticeBoardServlet.java -> doGet()
        HttpSession session = request.getSession();
        if ("ADMIN".equals(session.getAttribute("role"))) {
            // Reroutes the filtered stream data straight to your new notification panel
            request.getRequestDispatcher("manageNotifications.jsp").forward(request, response);
        } else {
            request.getRequestDispatcher("employeeDashboard.jsp").forward(request, response);
        }
    }

    // Handles incoming new message form submissions
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        
        // Session validation fallback check
        if (session.getAttribute("role") == null) {
            response.sendRedirect("index.jsp");
            return;
        }
        
        // Identify sender name using the active HTTP session variable
        String senderName = (String) session.getAttribute("empName");
        if (senderName == null || "ADMIN".equals(session.getAttribute("role"))) {
            senderName = "Admin Office";
        }
        
        String textMessage = request.getParameter("noticeMsg");
        UserDAO userDAO = new UserDAO();
        
        boolean success = userDAO.postNotice(senderName, textMessage);
        
        // Trigger a fresh doGet reload execution track to repopulate the stream attributes
        response.sendRedirect("NoticeBoardServlet");
    }
}