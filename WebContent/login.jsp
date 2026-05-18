<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Login</title>
    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        body {
            font-family: 'Segoe UI', Arial, sans-serif;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            padding: 20px;

            /* Background image */
            background-image: url('https://i.pinimg.com/736x/b5/3b/f1/b53bf1fd71eeadcf0ac907ec47a933cf.jpg');
            background-size: cover;
            background-position: center;
            background-repeat: no-repeat;
            background-attachment: fixed;
        }

        /* Dark overlay on top of background image */
        body::before {
            content: '';
            position: fixed;
            top: 0; left: 0;
            width: 100%; height: 100%;
            background: rgba(0, 0, 0, 0.5);
            z-index: 0;
        }

        .box {
            position: relative;
            z-index: 1; /* sits above the overlay */
            background: rgba(255, 255, 255, 0.95);
            padding: 40px;
            border-radius: 12px;
            box-shadow: 0 8px 32px rgba(0,0,0,0.3);
            width: 100%;
            max-width: 400px;
            backdrop-filter: blur(4px);
        }

        .box-logo {
            display: flex;
            justify-content: center;
            margin-bottom: 16px;
        }

        .box-logo img {
            width: 64px;
            height: 64px;
            object-fit: contain;
            border-radius: 12px;
        }

        h2 {
            text-align: center;
            margin-bottom: 6px;
            color: #1a1a1a;
            font-size: 22px;
        }

        .subtitle {
            text-align: center;
            color: #888;
            font-size: 13px;
            margin-bottom: 26px;
        }

        label {
            display: block;
            margin-bottom: 6px;
            color: #555;
            font-size: 13px;
            font-weight: 600;
        }

        input {
            width: 100%;
            padding: 11px 14px;
            margin-bottom: 18px;
            border: 1px solid #ddd;
            border-radius: 7px;
            font-size: 14px;
            color: #222;
            transition: border-color 0.2s, box-shadow 0.2s;
        }

        input:focus {
            outline: none;
            border-color: #4CAF50;
            box-shadow: 0 0 0 3px rgba(76, 175, 80, 0.15);
        }

        button {
            width: 100%;
            padding: 12px;
            background: #0000fd;
            color: white;
            border: none;
            border-radius: 7px;
            cursor: pointer;
            font-size: 15px;
            font-weight: bold;
            transition: background 0.2s ease;
            margin-top: 4px;
        }

        button:hover {
            background: #4fc3f7;
            color: #1a1a2e;
        }

        button:active {
            background: #0288d1;
            color: white;
        }

        .error {
            color: #d32f2f;
            background: #ffebee;
            padding: 10px 14px;
            border-radius: 6px;
            border-left: 4px solid #d32f2f;
            margin-bottom: 18px;
            font-size: 13px;
        }

        @media (max-width: 480px) {
            .box {
                padding: 30px 20px;
            }
            h2 {
                font-size: 20px;
            }
        }
    </style>
</head>
<body>
    <div class="box">

        <!-- Logo inside the card -->
        <div class="box-logo">
            <img src="https://cdn-icons-png.flaticon.com/512/891/891462.png" alt="logo"/>
        </div>

        <h2>Ecommerce Admin</h2>
        <p class="subtitle">Sign in to your account</p>

        <% String error = (String) request.getAttribute("error");
           if (error != null) { %>
            <div class="error"><%= error %></div>
        <% } %>

        <form action="login" method="post">
            <label for="username">Username</label>
            <input type="text" id="username" name="username"
                   autocomplete="username" placeholder="Enter username" required/>

            <label for="password">Password</label>
            <input type="password" id="password" name="password"
                   autocomplete="current-password" placeholder="Enter password" required/>

            <button type="submit">Login</button>
        </form>
    </div>
</body>
</html>
