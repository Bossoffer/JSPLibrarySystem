<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String ctx = request.getContextPath();
    String error = (String) request.getAttribute("error");
    String username = (String) request.getAttribute("username");
    if (username == null) {
        username = "";
    }
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>用户注册 - 图书信息管理系统</title>
<link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body class="auth">

<div class="auth-card">

    <h1>创建新账号</h1>
    <p class="auth-sub">注册后即可登录系统</p>

    <% if (error != null) { %>
        <div class="flash err"><%= error %></div>
    <% } %>

    <form action="<%= ctx %>/user/register" method="post">
        <div class="field">
            <label>用户名（3 ~ 20 个字符）</label>
            <input type="text" name="username" value="<%= username %>" placeholder="请输入用户名" autofocus>
        </div>
        <div class="field">
            <label>密码（不少于 6 位）</label>
            <input type="password" name="password" placeholder="请输入密码">
        </div>
        <div class="field">
            <label>确认密码</label>
            <input type="password" name="confirm" placeholder="请再次输入密码">
        </div>
        <button class="btn" type="submit">注 册</button>
    </form>

    <p class="auth-tip">已有账号？<a href="<%= ctx %>/login.jsp">返回登录</a></p>

</div>

</body>
</html>
