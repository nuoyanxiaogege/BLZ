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
String usernameValue = "";

if ("POST".equalsIgnoreCase(request.getMethod())) {
    usernameValue = request.getParameter("username") == null ? "" : request.getParameter("username").trim();
    String passwordValue = request.getParameter("password") == null ? "" : request.getParameter("password").trim();
    String confirmPassword = request.getParameter("confirmPassword") == null ? "" : request.getParameter("confirmPassword").trim();

    if (usernameValue.length() < 3) {
        errorMessage = "用户名至少需要 3 位字符。";
    } else if (!usernameValue.matches("[A-Za-z0-9_]+")) {
        errorMessage = "用户名只能包含字母、数字和下划线。";
    } else if (passwordValue.length() < 6) {
        errorMessage = "密码至少需要 6 位字符。";
    } else if (!passwordValue.equals(confirmPassword)) {
        errorMessage = "两次输入的密码不一致。";
    } else {
        synchronized (application) {
            try {
                Map<String, String> users = loadUsers(application);
                if (users.containsKey(usernameValue)) {
                    errorMessage = "该用户名已存在，请换一个。";
                } else {
                    users.put(usernameValue, passwordValue);
                    saveUsers(application, users);
                    response.sendRedirect("login.jsp?registered=1");
                    return;
                }
            } catch (IOException ex) {
                errorMessage = "注册失败，用户数据写入失败，请检查服务器目录权限。";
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
    <title>心晴疗愈 | 注册</title>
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
                            <small>创建你的疗愈空间</small>
                        </span>
                    </div>
                    <a class="link-btn link-ghost" href="index.jsp">返回官网</a>
                </div>

                <div class="eyebrow">Create Account</div>
                <h1>从注册开始，给自己留一个可持续回来的地方。</h1>
                <p>
                    注册成功后，你就可以进入个人疗愈工作台，开始每日签到、呼吸练习、记录与计划管理。
                    这一步让官网真正连到产品体验，而不是停留在展示层。
                </p>

                <ul class="support-list">
                    <li>用户名仅支持字母、数字和下划线</li>
                    <li>密码至少 6 位字符</li>
                    <li>注册完成后立即可登录体验</li>
                </ul>
            </section>

            <section class="auth-card">
                <div class="section-label">Register</div>
                <h1>创建账号</h1>
                <p>填写基础信息，生成你的专属疗愈入口。</p>

                <% if (errorMessage != null) { %>
                <div class="message-box error"><%= errorMessage %></div>
                <% } %>

                <form method="post" action="register.jsp" class="form-stack">
                    <label class="field">
                        <span>用户名</span>
                        <input type="text" name="username" value="<%= usernameValue %>" placeholder="例如：mood_user" required>
                    </label>

                    <label class="field">
                        <span>密码</span>
                        <input type="password" name="password" placeholder="至少 6 位字符" required>
                    </label>

                    <label class="field">
                        <span>确认密码</span>
                        <input type="password" name="confirmPassword" placeholder="再次输入密码" required>
                    </label>

                    <button class="btn btn-primary" type="submit">完成注册</button>
                    <a class="link-btn link-ghost" href="login.jsp">已有账号？返回登录</a>
                </form>
            </section>
        </div>
    </div>
</body>
</html>
