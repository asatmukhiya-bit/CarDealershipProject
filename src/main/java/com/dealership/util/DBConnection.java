package com.dealership.util;

import java.sql.Connection;
import java.sql.DriverManager;

public class DBConnection {
    public static Connection getConnection() {
        Connection conn = null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/CarDealershipDB", "root", "12345678");
        } catch (Exception e) {
            e.printStackTrace();
        }
        return conn;
    }
}