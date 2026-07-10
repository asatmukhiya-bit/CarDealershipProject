package com.dealership.controller;

import com.dealership.dao.UserDAO;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/EmployeeManagementServlet")
public class EmployeeManagementServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        UserDAO userDAO = new UserDAO();

        if ("update".equals(action)) {
            int id = Integer.parseInt(request.getParameter("empId"));
            String name = request.getParameter("empName");
            String email = request.getParameter("empEmail");
            String password = request.getParameter("empPassword");

            boolean success = userDAO.adminUpdateEmployee(id, name, email, password);
            if (success) {
            	System.out.println("succesfully edited the details in the databse");
                response.sendRedirect("manageEmployees.jsp?msg=Employee Updated Successfully");
            } else {
            	System.out.println("failed to edit the details ");
                response.sendRedirect("manageEmployees.jsp?error=Update Failed");
            }
            
        } else if ("delete".equals(action)) {
            int id = Integer.parseInt(request.getParameter("empId"));
            
            boolean success = userDAO.deleteEmployee(id);
            if (success) {
            	System.out.println("successfully removed the employee");
                response.sendRedirect("manageEmployees.jsp?msg=Employee Deleted Permanently");
            } else {
            	System.out.println("failed to delete the employee record from databse");
                response.sendRedirect("manageEmployees.jsp?error=Deletion Failed");
            }
        }
    }
}