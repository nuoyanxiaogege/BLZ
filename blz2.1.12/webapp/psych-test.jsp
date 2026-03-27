<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
request.setCharacterEncoding("UTF-8");

if (!Boolean.TRUE.equals(session.getAttribute("loggedIn"))) {
    response.sendRedirect("login.jsp");
    return;
}

String username = String.valueOf(session.getAttribute("username"));
String safeUsername = username.replace("\"", "&quot;");
request.setAttribute("workspaceUsername", username);
request.setAttribute("pageTitle", "\u5fc3\u6674\u7597\u6108 | \u5fc3\u7406\u6d4b\u8bd5");
request.setAttribute("pageContent", "/WEB-INF/views/workspace/psych-test.jsp");
request.setAttribute("pageBodyAttributes", "data-page=\"psych-test\" data-username=\"" + safeUsername + "\"");
%>
<%@ include file="WEB-INF/jspf/layout/workspace-page.jspf" %>
