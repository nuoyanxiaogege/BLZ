<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>JSP 转换测试</title>
</head>
<body>
    <h1>JSP 元素转换测试</h1>
    <%-- 脚本表达式 --%>
    <p>当前时间：<%= new java.util.Date() %></p>
    <%-- 脚本片段 --%>
    <%
        String msg = "VS Code + Tomcat 测试";
        out.println("<p>" + msg + "</p>");
    %>
    <%-- 声明元素 --%>
    <%!
        private int count = 0;
    %>
    <p>访问次数：<%= ++count %></p>
</body>
</html>