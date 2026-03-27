<%
String errorMessageView = (String) request.getAttribute("errorMessage");
String successMessageView = (String) request.getAttribute("successMessage");
String usernameValueView = (String) request.getAttribute("usernameValue");
%>
<div class="auth-shell login-shell">
    <section class="auth-card login-card">
        <div class="login-card-topbar">
            <a class="brand" href="index.jsp">
                <span class="brand-mark">心</span>
                <span class="brand-copy">
                    <span>心晴疗愈</span>
                    <small>会员工作台入口</small>
                </span>
            </a>
            <a class="login-back-link" href="index.jsp">返回官网</a>
        </div>

        <div class="login-card-head">
            <div class="section-label">Secure Login</div>
            <h1>欢迎回来</h1>
            <p>输入账号和密码，继续你的疗愈计划。</p>
        </div>

        <div class="login-hint">
            <span><strong>默认账号</strong> demo / demo123</span>
            <span><strong>管理账号</strong> admin / 123456</span>
        </div>

        <% if (successMessageView != null) { %>
        <div class="message-box success"><%= successMessageView %></div>
        <% } %>

        <% if (errorMessageView != null) { %>
        <div class="message-box error"><%= errorMessageView %></div>
        <% } %>

        <form method="post" action="login.jsp" class="form-stack login-form">
            <label class="field">
                <span>用户名</span>
                <input type="text" name="username" value="<%= usernameValueView == null ? "" : usernameValueView %>" placeholder="请输入用户名" autocomplete="username" required>
            </label>

            <label class="field">
                <span>密码</span>
                <input type="password" name="password" placeholder="请输入密码" autocomplete="current-password" required>
            </label>

            <button class="btn btn-primary login-submit-btn" type="submit">登录</button>
        </form>

        <div class="login-card-footer">
            <a class="link-btn link-ghost" href="register.jsp">还没有账号？去注册</a>
        </div>
    </section>
</div>
