package com.dealership.dao;

import com.dealership.util.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Map;

public class CarDAO{

    // Get overall car list (Shared page view logic)
    public ArrayList<Map<String, String>> getAllCars() {
        ArrayList<Map<String, String>> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT * FROM cars");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, String> car = new HashMap<>();
                car.put("id", String.valueOf(rs.getInt("car_id")));
                car.put("model", rs.getString("model_name"));
                car.put("brand", rs.getString("brand"));
                car.put("price", String.valueOf(rs.getDouble("price")));
                car.put("status", rs.getString("status"));
                list.add(car);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    // Record a sale transaction (Employee function)
    public boolean postSale(int carId, int empId, String customerName) {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // Transaction management
            
            // 1. Insert into sales logs
            PreparedStatement psSale = conn.prepareStatement("INSERT INTO sales (car_id, emp_id, customer_name) VALUES (?, ?, ?)");
            psSale.setInt(1, carId);
            psSale.setInt(2, empId);
            psSale.setString(3, customerName);
            psSale.executeUpdate();

            // 2. Flip car availability status flag 
            PreparedStatement psCar = conn.prepareStatement("UPDATE cars SET status='SOLD' WHERE car_id=?");
            psCar.setInt(1, carId);
            psCar.executeUpdate();

            conn.commit();
            return true;
        } catch (Exception e) {
            try { if(conn != null) conn.rollback(); } catch(Exception ex) {}
            e.printStackTrace();
            return false;
        }
    }

    // Get Comprehensive Sales Data (Admin tracking requirement)
    public ArrayList<Map<String, String>> getSalesReport() {
        ArrayList<Map<String, String>> report = new ArrayList<>();
        String query = "SELECT s.sale_id, c.model_name, c.brand, e.name AS seller, s.customer_name, s.sale_date " +
                       "FROM sales s JOIN cars c ON s.car_id = c.car_id JOIN employees e ON s.emp_id = e.emp_id";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, String> row = new HashMap<>();
                row.put("sale_id", rs.getString("sale_id"));
                row.put("car", rs.getString("brand") + " " + rs.getString("model_name"));
                row.put("seller", rs.getString("seller"));
                row.put("buyer", rs.getString("customer_name"));
                row.put("date", rs.getString("sale_date"));
                report.add(row);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return report;
    }
 // . ADD NEW VEHICLE (Stock Inward)
    public boolean addCar(String brand, String modelName, double price) {
        // Note: status automatically defaults to 'AVAILABLE' via our database schema
        String query = "INSERT INTO cars (brand, model_name, price, status) VALUES (?, ?, ?, 'AVAILABLE')";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query)) {
            
            ps.setString(1, brand);
            ps.setString(2, modelName);
            ps.setDouble(3, price);
            
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // . EDIT CAR DETAILS & PRICE VALUATION
    public boolean updateCar(int carId, String brand, String modelName, double price, String status) {
        String query = "UPDATE cars SET brand=?, model_name=?, price=?, status=? WHERE car_id=?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query)) {
            
            ps.setString(1, brand);
            ps.setString(2, modelName);
            ps.setDouble(3, price);
            ps.setString(4, status);
            ps.setInt(5, carId);
            
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // . DELETE/REMOVE CAR FROM INVENTORY
    public boolean deleteCar(int carId) {
        String query = "DELETE FROM cars WHERE car_id=?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query)) {
            
            ps.setInt(1, carId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
    // generate report for the admin
 // Replace the previous method in CarDAO.java with this clean version
    public ArrayList<Map<String, String>> getDetailedFinancialReport() {
        ArrayList<Map<String, String>> reportList = new ArrayList<>();
        
        // Selects records directly from your sales table
        String query = "SELECT sale_id, car_model, seller_name, buyer_name, sale_date, price FROM sales";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                Map<String, String> row = new HashMap<>();
                row.put("sale_id", rs.getString("sale_id"));
                row.put("car", rs.getString("car_model"));
                row.put("seller", rs.getString("seller_name"));
                row.put("buyer", rs.getString("buyer_name"));
                row.put("date", rs.getString("sale_date"));
                
                // Capture the transaction rate safely
                double sellingPrice = rs.getDouble("price");
                row.put("price", String.valueOf(sellingPrice));
                
                // Simulating a standard 15% dealership procurement margin 
                // Cost Price = Selling Price / 1.15
                double estimatedCost = sellingPrice / 1.15;
                row.put("cost", String.valueOf(estimatedCost));
                
                reportList.add(row);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return reportList;
    }
}