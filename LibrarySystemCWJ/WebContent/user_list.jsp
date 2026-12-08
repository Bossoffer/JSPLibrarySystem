<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.net.URLEncoder" %>
<%@ page import="java.util.List" %>
<%@ page import="com.library.bean.PageBean" %>
<%@ page import="com.library.bean.User" %>
<%
    String ctx = request.getContextPath();
    request.setAttribute("activePage", "admin");

    User currentUser = (User) session.getAttribute("loginUser");

    PageBean<User> pageBean = (PageBean<User>) request.getAttribute("page");
    if (pageBean == null) {
        response.sendRedirect(ctx + "/admin/user/list");
        return;
    }
    List<User> list = pageBean.getList();

    String keyword = (String) request.getAttribute("keyword");
    if (keyword == null) {
        keyword = "";
    }
    String kw = URLEncoder.encode(keyword, "UTF-8");
    String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>账号管理 - 图书信息管理系统</title>
<link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body>

<div class="app">

    <jsp:include page="/common/sidebar.jsp" />

    <div class="main">

        <div class="main-head">
            <div>
                <h1>账号管理</h1>
                <p>共 <%= pageBean.getTotalCount() %> 个账号，仅 administrator 可进入本页</p>
            </div>
            <a class="btn btn-sm" href="<%= ctx %>/admin/user/add">＋ 添加账号</a>
        </div>

        <% if (msg != null && msg.length() > 0) { %>
            <div class="flash ok"><%= msg %></div>
        <% } %>

        <div class="card">

            <div class="toolbar">
                <form class="search-form" action="<%= ctx %>/admin/user/list" method="get">
                    <input type="text" name="keyword" value="<%= keyword %>" placeholder="按用户名搜索">
                    <button class="btn btn-sm" type="submit">搜索</button>
                    <% if (keyword.length() > 0) { %>
                        <a class="btn btn-ghost btn-sm" href="<%= ctx %>/admin/user/list">清除</a>
                    <% } %>
                </form>
                <div class="muted">每页 <%= pageBean.getPageSize() %> 条</div>
            </div>

            <div class="table-wrap">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th style="width:70px;">编号</th>
                            <th>用户名</th>
                            <th style="width:110px;">角色</th>
                            <th style="width:170px;">注册时间</th>
                            <th style="width:150px;">操作</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (list.isEmpty()) { %>
                        <tr>
                            <td colspan="5" class="empty">没有查询到账号</td>
                        </tr>
                        <% } else {
                               for (int i = 0; i < list.size(); i++) {
                                   User u = list.get(i);
                                   boolean isRoot = "administrator".equals(u.getUsername());
                        %>
                        <tr>
                            <td><%= u.getId() %></td>
                            <td>
                                <%= u.getUsername() %>
                                <% if (currentUser != null && currentUser.getId() == u.getId()) { %>
                                    <span class="muted">（当前登录）</span>
                                <% } %>
                            </td>
                            <td>
                                <span class="tag <%= u.isAdmin() ? "tag-admin" : "" %>"><%= u.getRoleName() %></span>
                            </td>
                            <td><%= u.getCreateTime() == null ? "" : u.getCreateTime() %></td>
                            <td class="ops">
                                <a href="<%= ctx %>/admin/user/edit?id=<%= u.getId() %>">重置密码</a>
                                <% if (isRoot) { %>
                                    <span class="muted">受保护</span>
                                <% } else { %>
                                    <a class="danger" href="<%= ctx %>/admin/user/delete?id=<%= u.getId() %>"
                                       onclick="return confirm('确定要删除账号【<%= u.getUsername() %>】吗？');">删除</a>
                                <% } %>
                            </td>
                        </tr>
                        <%     }
                           } %>
                    </tbody>
                </table>
            </div>

            <div class="pager">
                <span>共 <b><%= pageBean.getTotalCount() %></b> 条，第 <b><%= pageBean.getPageNo() %></b> / <%= pageBean.getTotalPage() %> 页</span>
                <span class="pager-links">
                    <a href="<%= ctx %>/admin/user/list?pageNo=1&keyword=<%= kw %>">首页</a>
                    <a href="<%= ctx %>/admin/user/list?pageNo=<%= pageBean.getPrevPage() %>&keyword=<%= kw %>">上一页</a>
                    <% for (int p = 1; p <= pageBean.getTotalPage(); p++) {
                           if (p == pageBean.getPageNo()) { %>
                        <span class="cur"><%= p %></span>
                    <%     } else { %>
                        <a href="<%= ctx %>/admin/user/list?pageNo=<%= p %>&keyword=<%= kw %>"><%= p %></a>
                    <%     }
                       } %>
                    <a href="<%= ctx %>/admin/user/list?pageNo=<%= pageBean.getNextPage() %>&keyword=<%= kw %>">下一页</a>
                    <a href="<%= ctx %>/admin/user/list?pageNo=<%= pageBean.getTotalPage() %>&keyword=<%= kw %>">末页</a>
                </span>
            </div>

        </div>

        <p class="muted">说明：这里新建的账号都是普通用户，只能查看读者和图书信息，不能增删改；系统内只有 administrator 一个管理员。</p>

        <div class="footer">© 2026-2027 图书管理系统@CWJ构建开发 代码已上传Github</div>

    </div>

</div>

</body>
</html>
