<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.library.bean.User" %>
<%
    String ctx = request.getContextPath();
    request.setAttribute("activePage", "admin");

    String mode = (String) request.getAttribute("mode");
    boolean edit = "edit".equals(mode);

    User editUser = (User) request.getAttribute("editUser");
    String formUsername = (String) request.getAttribute("formUsername");
    if (formUsername == null) {
        formUsername = "";
    }
    if (editUser == null && edit) {
        response.sendRedirect(ctx + "/admin/user/list");
        return;
    }

    String error = (String) request.getAttribute("error");
    String action = edit ? (ctx + "/admin/user/edit") : (ctx + "/admin/user/add");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title><%= edit ? "重置密码" : "添加账号" %> - 图书信息管理系统</title>
<link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body>

<div class="app">

    <jsp:include page="/common/sidebar.jsp" />

    <div class="main">

        <div class="main-head">
            <div>
                <h1><%= edit ? "重置密码" : "添加账号" %></h1>
                <p>
                    <% if (edit) { %>
                        账号：<b><%= editUser.getUsername() %></b>（<%= editUser.getRoleName() %>）
                    <% } else { %>
                        新建的账号为普通用户，只能查看数据
                    <% } %>
                </p>
            </div>
            <a class="btn btn-ghost btn-sm" href="<%= ctx %>/admin/user/list">返回账号列表</a>
        </div>

        <% if (error != null) { %>
            <div class="flash err"><%= error %></div>
        <% } %>

        <div class="form-card">
            <form action="<%= action %>" method="post">

                <% if (edit) { %>
                    <input type="hidden" name="userId" value="<%= editUser.getId() %>">
                    <div class="field">
                        <label>用户名</label>
                        <input type="text" value="<%= editUser.getUsername() %>" disabled>
                    </div>
                    <div class="field">
                        <label>新密码 <span class="req">*</span></label>
                        <input type="password" name="password" placeholder="不少于 6 位" autofocus>
                    </div>
                    <div class="field">
                        <label>确认新密码 <span class="req">*</span></label>
                        <input type="password" name="confirm" placeholder="再输入一次">
                    </div>
                <% } else { %>
                    <div class="field">
                        <label>用户名 <span class="req">*</span></label>
                        <input type="text" name="username" maxlength="20" value="<%= formUsername %>"
                               placeholder="3 ~ 20 位，字母/数字/下划线" autofocus>
                    </div>
                    <div class="field">
                        <label>密码 <span class="req">*</span></label>
                        <input type="password" name="password" placeholder="不少于 6 位">
                    </div>
                    <div class="field">
                        <label>确认密码 <span class="req">*</span></label>
                        <input type="password" name="confirm" placeholder="再输入一次">
                    </div>
                    <div class="field">
                        <label>角色</label>
                        <input type="text" value="普通用户（固定）" disabled>
                    </div>
                <% } %>

                <div class="form-actions">
                    <button class="btn" type="submit">保 存</button>
                    <a class="btn btn-ghost" href="<%= ctx %>/admin/user/list">取消</a>
                </div>
            </form>
        </div>

        <div class="footer">© 2026-2027 图书管理系统@CWJ构建开发 代码已上传Github</div>

    </div>

</div>

</body>
</html>
