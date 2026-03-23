<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
    import="java.util.*,java.nio.file.*,java.nio.charset.StandardCharsets,java.io.IOException,java.io.File" %>
<%@ include file="WEB-INF/jspf/user-store.jspf" %>
<%
request.setCharacterEncoding("UTF-8");

if (Boolean.TRUE.equals(session.getAttribute("loggedIn"))) {
    response.sendRedirect("dashboard.jsp");
    return;
}

String errorMessage = null;
String successMessage = request.getParameter("registered") != null ? "注册成功，请使用新账号登录。" : null;
String usernameValue = "";

if ("POST".equalsIgnoreCase(request.getMethod())) {
    usernameValue = request.getParameter("username") == null ? "" : request.getParameter("username").trim();
    String passwordValue = request.getParameter("password") == null ? "" : request.getParameter("password").trim();

    if (usernameValue.isEmpty() || passwordValue.isEmpty()) {
        errorMessage = "请输入用户名和密码。";
    } else {
        synchronized (application) {
            try {
                Map<String, String> users = loadUsers(application);
                String storedPassword = users.get(usernameValue);

                if (storedPassword != null && storedPassword.equals(passwordValue)) {
                    session.setAttribute("loggedIn", Boolean.TRUE);
                    session.setAttribute("username", usernameValue);
                    response.sendRedirect("dashboard.jsp");
                    return;
                }

                errorMessage = "用户名或密码不正确，请重试。";
            } catch (IOException ex) {
                errorMessage = "用户数据读取失败，请检查服务器目录权限。";
            }
        }
    }
}
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>心晴疗愈 | 登录</title>
    <link rel="stylesheet" href="assets/css/site.css">
</head>
<body class="auth-page">
    <div class="auth-shell">
        <div class="auth-grid">
            <section class="auth-panel">
                <div class="auth-topbar">
                    <div class="brand">
                        <span class="brand-mark">心</span>
                        <span class="brand-copy">
                            <span>心晴疗愈</span>
                            <small>会员疗愈工作台入口</small>
                        </span>
                    </div>
                    <a class="link-btn link-ghost" href="index.jsp">返回官网</a>
                </div>

                <div class="eyebrow">Member Access</div>
                <h1>登录后，进入你的个人疗愈工作台。</h1>
                <p>
                    登录成功后，你可以进行情绪签到、呼吸练习、疗愈记录和支持计划管理。
                    这一步对应市面心理平台常见的“会员入口”模块。
                </p>

                <ul class="support-list">
                    <li>支持真实注册与登录</li>
                    <li>未登录无法直接进入工作台</li>
                    <li>预置体验账号便于演示和测试</li>
                </ul>
            </section>

            <section class="auth-card">
                <div class="section-label">Secure Login</div>
                <h1>欢迎回来</h1>
                <p>输入账号密码，继续你的个人支持计划。</p>

                <div class="auth-note">
                    预置账号：<strong>demo</strong> / <strong>demo123</strong><br>
                    备用账号：<strong>admin</strong> / <strong>123456</strong>
                </div>

                <% if (successMessage != null) { %>
                <div class="message-box success"><%= successMessage %></div>
                <% } %>

                <% if (errorMessage != null) { %>
                <div class="message-box error"><%= errorMessage %></div>
                <% } %>

                <form method="post" action="login.jsp" class="form-stack">
                    <label class="field">
                        <span>用户名</span>
                        <input type="text" name="username" value="<%= usernameValue %>" placeholder="请输入用户名" required>
                    </label>

                    <label class="field">
                        <span>密码</span>
                        <input type="password" name="password" placeholder="请输入密码" required>
                    </label>

                    <button class="btn btn-primary" type="submit">登录进入</button>
                    <a class="link-btn link-ghost" href="register.jsp">还没有账号？去注册</a>
                </form>
            </section>
        </div>
    </div>
</body>
</html>
