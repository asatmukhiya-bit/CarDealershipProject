package com.dealership.controller;

import com.dealership.dao.UserDAO;
import java.io.IOException;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String role = request.getParameter("role");

        UserDAO userDAO = new UserDAO();
        boolean isValid = userDAO.validateUser(email, password, role);

        if (isValid) {
            HttpSession session = request.getSession();
            session.setAttribute("userEmail", email);
            session.setAttribute("role", role);
            
            if ("ADMIN".equals(role)) {
                response.sendRedirect("adminDashboard.jsp");
            } else {
                Map<String, String> empData = userDAO.getEmployeeByEmail(email);
                session.setAttribute("empId", empData.get("id"));
                session.setAttribute("empName", empData.get("name"));
                response.sendRedirect("employeeDashboard.jsp");
            }
        } else {
            response.sendRedirect("index.jsp?error=Invalid Credentials");
        }
    }
}