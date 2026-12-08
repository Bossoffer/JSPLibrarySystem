<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.library.bean.User" %>
<%
    String ctx = request.getContextPath();
    User current = (User) session.getAttribute("loginUser");
    String deniedPath = (String) request.getAttribute("deniedPath");
    String name = current == null ? "" : current.getUsername();
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>没有权限 - 图书信息管理系统</title>
<link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body class="auth">

<div class="auth-card">

    <div class="lock-icon">🔒</div>
    <h1>没有操作权限</h1>
    <p class="auth-sub">
        当前账号 <b><%= name %></b> 是
        <span class="tag"><%= current == null ? "未登录" : current.getRoleName() %></span>，
        只能查看数据，不能执行增删改操作。
    </p>

    <p class="auth-tip">
        读者 / 图书的增删改、以及账号管理，只有 <b>administrator</b> 管理员账号才能使用。
    </p>

    <div class="auth-actions">
        <a class="btn" href="<%= ctx %>/index.jsp">返回数据总览</a>
        <a class="btn btn-ghost" href="<%= ctx %>/reader/list">去看读者列表</a>
    </div>

    <% if (deniedPath != null) { %>
        <p class="auth-tip muted">被拦截的地址：<%= deniedPath %></p>
    <% } %>

</div>

</body>
</html>
