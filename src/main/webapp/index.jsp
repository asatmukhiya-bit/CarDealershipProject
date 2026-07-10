<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Portal Entry | Car Dealership</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        body {
            /* Clean automotive background image from Unsplash */
            background: linear-gradient(rgba(0, 0, 0, 0.65), rgba(0, 0, 0, 0.75)), 
                        url('https://images.unsplash.com/photo-1617788138017-80ad40651399?q=80&w=1920') no-repeat center center fixed;
            background-size: cover;
            height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
        }

        .portal-container {
            background: rgba(255, 255, 255, 0.08);
            backdrop-filter: blur(12px);
            -webkit-backdrop-filter: blur(12px);
            border: 1px solid rgba(255, 255, 255, 0.15);
            padding: 50px 40px;
            border-radius: 16px;
            text-align: center;
            box-shadow: 0 8px 32px 0 rgba(0, 0, 0, 0.37);
            max-width: 450px;
            width: 100%;
        }

        h2 {
            color: #ffffff;
            font-size: 2rem;
            margin-bottom: 10px;
            font-weight: 600;
            letter-spacing: 0.5px;
        }

        h3 {
            color: #cccccc;
            font-size: 1rem;
            margin-bottom: 35px;
            font-weight: 400;
        }

        .btn-group {
            display: flex;
            flex-direction: column;
            gap: 20px;
        }

        .btn-group a {
            text-decoration: none;
        }

        .portal-btn {
            width: 100%;
            padding: 14px 24px;
            font-size: 1rem;
            font-weight: 600;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s ease;
            text-transform: uppercase;
            letter-spacing: 1px;
        }

        /* Distinct styling for Admin and Employee paths */
        .admin-btn {
            background-color: #e50914; /* Deep Premium Red */
            color: #ffffff;
            box-shadow: 0 4px 15px rgba(229, 9, 20, 0.3);
        }

        .admin-btn:hover {
            background-color: #ff1523;
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(229, 9, 20, 0.5);
        }

        .employee-btn {
            background-color: transparent;
            color: #ffffff;
            border: 2px solid #ffffff;
        }

        .employee-btn:hover {
            background-color: #ffffff;
            color: #111111;
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(255, 255, 255, 0.3);
        }
    </style>
</head>
<body>

    <div class="portal-container">
        <h2>DriveWithUs </h2>
        <h3>Select your access tier to continue</h3>
        
        <div class="btn-group">
            <a href="adminLogin.jsp">
                <button class="portal-btn admin-btn">I am an Admin</button>
            </a>
            <a href="employeeLogin.jsp">
                <button class="portal-btn employee-btn">I am an Employee</button>
            </a>
        </div>
    </div>

</body>
</html>