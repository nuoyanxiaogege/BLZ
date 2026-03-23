<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
request.setCharacterEncoding("UTF-8");
String currentPage = "contact";
String pageTitle = "心晴疗愈 | 联系我们";
String contactSuccess = null;
String nameValue = "";
String emailValue = "";
String messageValue = "";

if ("POST".equalsIgnoreCase(request.getMethod())) {
    nameValue = request.getParameter("name") == null ? "" : request.getParameter("name").trim();
    emailValue = request.getParameter("email") == null ? "" : request.getParameter("email").trim();
    messageValue = request.getParameter("message") == null ? "" : request.getParameter("message").trim();

    if (!nameValue.isEmpty() && !emailValue.isEmpty() && !messageValue.isEmpty()) {
        contactSuccess = "演示留言已收到。后续你可以把这里接到真实邮箱、工单系统或后台数据库。";
        messageValue = "";
    }
}
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= pageTitle %></title>
    <link rel="stylesheet" href="assets/css/site.css">
</head>
<body>
    <div class="page-shell">
        <%@ include file="WEB-INF/jspf/public-nav.jspf" %>

        <main>
            <section class="page-hero">
                <div class="container">
                    <div class="page-hero-card compact">
                        <div class="section-label">Contact Us</div>
                        <h1>把官网最后一块补齐：联系方式、合作场景和演示留言。</h1>
                        <p>成熟官网通常会有联系页，承接咨询、合作、内容共创和机构方案。这里先提供一个演示版入口，后续可再接入真实后端。</p>
                    </div>
                </div>
            </section>

            <section class="section">
                <div class="container contact-grid">
                    <article class="contact-card">
                        <span class="card-tag">服务咨询</span>
                        <h3>面向个人用户</h3>
                        <p>想了解平台定位、适用人群、账号体验方式或后续升级方向，可以先通过演示留言联系。</p>
                    </article>
                    <article class="contact-card">
                        <span class="card-tag">合作方向</span>
                        <h3>面向学校 / 机构 / 企业</h3>
                        <p>如果后续要做员工关怀、校园心理支持或家庭陪伴模块，这一页也可以扩展成机构合作入口。</p>
                    </article>
                </div>
            </section>

            <section class="section">
                <div class="container grid-2">
                    <article class="panel-card">
                        <div class="section-label">联系信息</div>
                        <h2>演示联系卡</h2>
                        <ul class="support-list">
                            <li>演示邮箱：support@xinqing-demo.local</li>
                            <li>演示接待时段：周一至周五 10:00 - 18:00</li>
                            <li>适合后续扩展成：真实客服、商务合作、咨询预约入口</li>
                        </ul>
                    </article>

                    <article class="panel-card">
                        <div class="section-label">演示留言</div>
                        <h2>提交一条站内咨询</h2>
                        <% if (contactSuccess != null) { %>
                        <div class="message-box success"><%= contactSuccess %></div>
                        <% } %>
                        <form method="post" action="contact.jsp" class="form-stack">
                            <label class="field">
                                <span>姓名</span>
                                <input type="text" name="name" value="<%= nameValue %>" placeholder="请输入你的姓名" required>
                            </label>
                            <label class="field">
                                <span>邮箱</span>
                                <input type="email" name="email" value="<%= emailValue %>" placeholder="请输入邮箱" required>
                            </label>
                            <label class="field">
                                <span>内容</span>
                                <textarea name="message" placeholder="你希望了解哪些功能？" required><%= messageValue %></textarea>
                            </label>
                            <button class="btn btn-primary" type="submit">提交演示留言</button>
                        </form>
                    </article>
                </div>
            </section>
        </main>

        <%@ include file="WEB-INF/jspf/public-footer.jspf" %>
    </div>
    <script src="assets/js/site.js"></script>
</body>
</html>
