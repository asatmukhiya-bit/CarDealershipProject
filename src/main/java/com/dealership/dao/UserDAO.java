package com.dealership.dao;

import com.dealership.util.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Map;

public class UserDAO {
    
    // .Validate login based on email, password, and expected role
    public boolean validateUser(String email, String password, String role) {
        boolean status = false;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT * FROM employees WHERE email=? AND password=? AND role=?")) {
            ps.setString(1, email);
            ps.setString(2, password);
            ps.setString(3, role);
            ResultSet rs = ps.executeQuery();
            status = rs.next();
            System.out.println("connection created succesfully");
        } catch (Exception e) { 
        	System.out.println("not connected");
        	e.printStackTrace(); }
        return status;
    }

    //. Get specific employee dynamic data
    public Map<String, String> getEmployeeByEmail(String email) {
        Map<String, String> emp = new HashMap<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT * FROM employees WHERE email=?")) {
            ps.setString(1, email);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                emp.put("id", String.valueOf(rs.getInt("emp_id")));
                emp.put("name", rs.getString("name"));
                emp.put("email", rs.getString("email"));
            }
        } catch (Exception e) { e.printStackTrace(); }
        return emp;
    }
 // . FETCH ALL EMPLOYEES (Excludes Admins so they don't delete themselves)
    public ArrayList<Map<String, String>> getAllEmployees() {
        ArrayList<Map<String, String>> list = new ArrayList<>();
        String query = "SELECT emp_id, name, email, role FROM employees WHERE role = 'EMPLOYEE'";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                Map<String, String> emp = new HashMap<>();
                emp.put("id", String.valueOf(rs.getInt("emp_id")));
                emp.put("name", rs.getString("name"));
                emp.put("email", rs.getString("email"));
                emp.put("role", rs.getString("role"));
                list.add(emp);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }
 // . SEARCH EMPLOYEES BY NAME OR EMAIL
    public ArrayList<Map<String, String>> searchEmployees(String keyword) {
        ArrayList<Map<String, String>> list = new ArrayList<>();
        String query = "SELECT emp_id, name, email, role FROM employees WHERE role = 'EMPLOYEE' AND (name LIKE ? OR email LIKE ?)";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query)) {
            
            ps.setString(1, "%" + keyword + "%");
            ps.setString(2, "%" + keyword + "%");
            ResultSet rs = ps.executeQuery();
            
            while (rs.next()) {
                Map<String, String> emp = new HashMap<>();
                emp.put("id", String.valueOf(rs.getInt("emp_id")));
                emp.put("name", rs.getString("name"));
                emp.put("email", rs.getString("email"));
                emp.put("role", rs.getString("role"));
                list.add(emp);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }
 // . DELETE AN EMPLOYEE PERMANENTLY
    public boolean deleteEmployee(int id) {
        String query = "DELETE FROM employees WHERE emp_id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query)) {
            
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }
 // . ADMIN UPDATE EMPLOYEE DETAILS (INCLUDING PASSWORD)
    public boolean adminUpdateEmployee(int id, String name, String email, String password) {
        String query = "UPDATE employees SET name=?, email=?, password=? WHERE emp_id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query)) {
            
            ps.setString(1, name);
            ps.setString(2, email);
            ps.setString(3, password);
            ps.setInt(4, id);
            
            return ps.executeUpdate() > 0;
        } catch (Exception e) { 
            e.printStackTrace(); 
            return false; 
        }
    }
 // . Method to handle employee self-profile updates
    public boolean employeeSelfUpdate(int empId, String name, String password) {
        String query = "UPDATE employees SET name=?, password=? WHERE emp_id=?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query)) {
            
            ps.setString(1, name);
            ps.setString(2, password);
            ps.setInt(3, empId);
            
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
 // . INSERT A NEW NOTICE BROADCAST
    public boolean postNotice(String senderName, String messageText) {
        String query = "INSERT INTO notices (sender_name, message_text) VALUES (?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query)) {
            
            ps.setString(1, senderName);
            ps.setString(2, messageText);
            
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // . FETCH ALL RAW NOTICES FROM THE DATABASE
    public ArrayList<Map<String, String>> getAllRawNotices() {
        ArrayList<Map<String, String>> list = new ArrayList<>();
        String query = "SELECT sender_name, message_text, posted_at FROM notices";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                Map<String, String> notice = new HashMap<>();
                notice.put("sender", rs.getString("sender_name"));
                notice.put("message", rs.getString("message_text"));
                notice.put("posted_at", rs.getString("posted_at")); // Stored for Stream comparison
                list.add(notice);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }  
}