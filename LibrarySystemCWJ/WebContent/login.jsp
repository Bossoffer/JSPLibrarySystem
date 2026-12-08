<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String ctx = request.getContextPath();
    String error = (String) request.getAttribute("error");
    String msg = (String) request.getAttribute("msg");
    if (msg == null) {
        msg = request.getParameter("msg");   /* 过滤器拦截后带过来的提示 */
    }
    String username = (String) request.getAttribute("username");
    if (username == null) {
        username = "";
    }
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>用户登录 - 图书信息管理系统</title>
<link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body class="auth">

<div class="auth-card">

    <h1>图书信息管理系统</h1>
    <p class="auth-sub">登录后可管理读者与图书信息</p>

    <% if (error != null) { %>
        <div class="flash err"><%= error %></div>
    <% } %>
    <% if (msg != null) { %>
        <div class="flash ok"><%= msg %></div>
    <% } %>

    <form action="<%= ctx %>/user/login" method="post">
        <div class="field">
            <label>用户名</label>
            <input type="text" name="username" value="<%= username %>" placeholder="请输入用户名" autofocus>
        </div>
        <div class="field">
            <label>密码</label>
            <input type="password" name="password" placeholder="请输入密码">
        </div>
        <button class="btn" type="submit">登 录</button>
    </form>

    <p class="auth-tip">还没有账号？<a href="<%= ctx %>/register.jsp">立即注册</a></p>
    <p class="auth-tip">
        示例：管理员：<b>admin</b><br>
       示例：普通用户：<b>Student</b>
    </p>

</div>

</body>
</html>
