package com.dealership.controller;

import com.dealership.dao.UserDAO;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/EmployeeActionServlet")
public class EmployeeActionServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String actionType = request.getParameter("actionType");
        UserDAO userDAO = new UserDAO();
        HttpSession session = request.getSession();

        // Action block to process profile modification requests
        if ("UPDATE_PROFILE".equals(actionType)) {
            try {
                int empId = Integer.parseInt(request.getParameter("empId"));
                String name = request.getParameter("empName");
                String password = request.getParameter("empPassword");

                boolean success = userDAO.employeeSelfUpdate(empId, name, password);
                
                if (success) {
                    // Refresh session storage values so changes show up instantly on screen
                    session.setAttribute("empName", name);
                    response.sendRedirect("employeeDashboard.jsp?msg=Profile updated successfully.");
                } else {
                    response.sendRedirect("employeeDashboard.jsp?error=Failed to update profile changes.");
                }
                
            } catch (NumberFormatException e) {
                response.sendRedirect("employeeDashboard.jsp?error=Invalid reference formatting identifier.");
            } catch (Exception e) {
                e.printStackTrace();
                response.sendRedirect("employeeDashboard.jsp?error=A runtime system fault occurred.");
            }
        }
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        doPost(request, response);
    }
}