<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Employee Login | DriveWithUs</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        body {
            /* Shared background with index and admin for design consistency */
            background: linear-gradient(rgba(0, 0, 0, 0.75), rgba(0, 0, 0, 0.85)), 
                        url('https://images.unsplash.com/photo-1617788138017-80ad40651399?q=80&w=1920') no-repeat center center fixed;
            background-size: cover;
            height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
        }

        .login-container {
            background: rgba(255, 255, 255, 0.06);
            backdrop-filter: blur(16px);
            -webkit-backdrop-filter: blur(16px);
            border: 1px solid rgba(255, 255, 255, 0.1);
            padding: 40px;
            border-radius: 12px;
            width: 100%;
            max-width: 400px;
            box-shadow: 0 15px 35px rgba(0, 0, 0, 0.5);
        }

        h2 {
            color: #ffffff;
            font-size: 1.75rem;
            margin-bottom: 8px;
            font-weight: 600;
            text-align: center;
        }

        .subtitle {
            color: #00d2ff; /* Cyan accent indicating Employee Workspace level */
            font-size: 0.85rem;
            text-transform: uppercase;
            letter-spacing: 2px;
            text-align: center;
            margin-bottom: 30px;
            font-weight: 700;
        }

        .input-group {
            position: relative;
            margin-bottom: 22px;
        }

        .input-group label {
            display: block;
            color: #aaaaaa;
            font-size: 0.85rem;
            margin-bottom: 8px;
            font-weight: 500;
            letter-spacing: 0.5px;
        }

        .input-group input {
            width: 100%;
            padding: 12px 16px;
            background: rgba(255, 255, 255, 0.08);
            border: 1px solid rgba(255, 255, 255, 0.2);
            border-radius: 6px;
            color: #ffffff;
            font-size: 1rem;
            outline: none;
            transition: all 0.3s ease;
        }

        .input-group input:focus {
            border-color: #00d2ff; /* Cyan border glow */
            background: rgba(255, 255, 255, 0.12);
            box-shadow: 0 0 8px rgba(0, 210, 255, 0.3);
        }

        .submit-btn {
            width: 100%;
            padding: 14px;
            background-color: #00d2ff;
            color: #111111; /* Dark text for clean contrast on bright cyan */
            border: none;
            border-radius: 6px;
            font-size: 1rem;
            font-weight: 600;
            cursor: pointer;
            text-transform: uppercase;
            letter-spacing: 1px;
            transition: all 0.3s ease;
            margin-top: 10px;
        }

        .submit-btn:hover {
            background-color: #80e8ff;
            transform: translateY(-1px);
            box-shadow: 0 5px 15px rgba(0, 210, 255, 0.4);
        }

        .back-link {
            display: block;
            text-align: center;
            margin-top: 25px;
            color: #888888;
            text-decoration: none;
            font-size: 0.9rem;
            transition: color 0.2s ease;
        }

        .back-link:hover {
            color: #ffffff;
        }
    </style>
</head>
<body>

    <div class="login-container">
        <h2>DriveWithUs</h2>
        <div class="subtitle">Employee Workspace</div>
        
        <form action="LoginServlet" method="POST">
            <input type="hidden" name="role" value="EMPLOYEE">
            
            <div class="input-group">
                <label for="email">Work Email</label>
                <input type="email" id="email" name="email" placeholder="john@dealership.com" required>
            </div>
            
            <div class="input-group">
                <label for="password">Password</label>
                <input type="password" id="password" name="password" placeholder="••••••••" required>
            </div>
            
            <button type="submit" class="submit-btn">Verify & Enter</button>
        </form>
        
        <a href="index.jsp" class="back-link">← Back to Role Selection</a>
    </div>

</body>
</html>