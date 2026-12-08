<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.library.bean.User" %>
<%--
    侧边栏公共片段。
    用法：在各页面里写 <jsp:include page="/common/sidebar.jsp" />（动态包含），
    这样它本身是一份完整的 JSP，编码和变量都不依赖调用页面。
    高亮哪一项：调用页面用 request.setAttribute("activePage", "home|reader|book|admin|user") 指定。
--%>
<%
    String sideCtx = request.getContextPath();

    User sideUser = (User) session.getAttribute("loginUser");
    boolean sideIsAdmin = sideUser != null && sideUser.isAdmin();

    String activePage = (String) request.getAttribute("activePage");
    if (activePage == null) {
        activePage = "home";
    }
%>
<div class="sidebar">

    <div class="brand-avatar">书</div>
    <div class="brand-name">图书信息管理系统</div>
    <div class="brand-sub">Library Management System<br>JSP · Servlet · JDBC · MySQL</div>

    <div class="side-actions">
        <% if (sideUser == null) { %>
            <a class="pill pink" href="<%= sideCtx %>/login.jsp">登录</a>
            <a class="pill" href="<%= sideCtx %>/register.jsp">注册</a>
        <% } else { %>
            <a class="pill pink" href="<%= sideCtx %>/user/logout">退出登录</a>
            <span class="pill" title="当前登录账号"><%= sideUser.getUsername() %></span>
        <% } %>
    </div>

    <% if (sideUser != null) { %>
    <div class="side-role">
        当前身份：
        <span class="tag <%= sideIsAdmin ? "tag-admin" : "" %>"><%= sideUser.getRoleName() %></span>
    </div>
    <% } %>

    <ul class="side-nav">
        <li>
            <a class="<%= "home".equals(activePage) ? "active" : "" %>"
               href="<%= sideCtx %>/index.jsp">数据总览</a>
        </li>
        <li>
            <a class="<%= "reader".equals(activePage) ? "active" : "" %>"
               href="<%= sideCtx %>/reader/list">读者信息管理</a>
        </li>
        <li>
            <a class="<%= "book".equals(activePage) ? "active" : "" %>"
               href="<%= sideCtx %>/book/list">图书信息管理</a>
        </li>
        <% if (sideIsAdmin) { %>
        <li>
            <a class="<%= "admin".equals(activePage) ? "active" : "" %>"
               href="<%= sideCtx %>/admin/user/list">账号管理</a>
        </li>
        <% } %>
        <li>
            <a class="<%= "user".equals(activePage) ? "active" : "" %>"
               href="<%= sideCtx %>/login.jsp">切换账号</a>
        </li>
    </ul>

    <div class="side-foot">
        © 2026-2027 JSP图书管理系统<br>
        @CWJ单独构建开发 如需二次开发请联系本项目开发人员CWJ
    </div>

</div>
