package com.dealership.controller;

import com.dealership.dao.CarDAO;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/CarManagementServlet")
public class CarManagementServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        CarDAO carDAO = new CarDAO();

        try {
            // Action to handle adding fresh stock
            if ("add".equals(action)) {
                String brand = request.getParameter("carBrand");
                String modelName = request.getParameter("carModel");
                double price = Double.parseDouble(request.getParameter("carPrice"));

                boolean success = carDAO.addCar(brand, modelName, price);
                if (success) {
                    response.sendRedirect("manageCars.jsp?msg=New vehicle added to inventory successfully.");
                } else {
                    response.sendRedirect("manageCars.jsp?error=Failed to insert new stock record.");
                }
            }
            
            // Action to handle modifying vehicle profiles
            else if ("update".equals(action)) {
                int carId = Integer.parseInt(request.getParameter("carId"));
                String brand = request.getParameter("carBrand");
                String modelName = request.getParameter("carModel");
                double price = Double.parseDouble(request.getParameter("carPrice"));
                String status = request.getParameter("carStatus");

                boolean success = carDAO.updateCar(carId, brand, modelName, price, status);
                if (success) {
                    response.sendRedirect("manageCars.jsp?msg=Vehicle details updated successfully.");
                } else {
                    response.sendRedirect("manageCars.jsp?error=Failed to process vehicle updates.");
                }
            }
            
            // Action to handle removing system records permanently
            else if ("delete".equals(action)) {
                int carId = Integer.parseInt(request.getParameter("carId"));

                boolean success = carDAO.deleteCar(carId);
                if (success) {
                    response.sendRedirect("manageCars.jsp?msg=Vehicle removed from system permanently.");
                } else {
                    response.sendRedirect("manageCars.jsp?error=Failed to remove vehicle record.");
                }
            }
            
        } catch (NumberFormatException e) {
            response.sendRedirect("manageCars.jsp?error=Invalid entry format detected for numerical values.");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("manageCars.jsp?error=A critical system error occurred.");
        }
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        doPost(request, response);
    }
}