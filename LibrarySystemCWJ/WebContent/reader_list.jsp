<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.net.URLEncoder" %>
<%@ page import="java.util.List" %>
<%@ page import="com.library.bean.PageBean" %>
<%@ page import="com.library.bean.Reader" %>
<%@ page import="com.library.bean.User" %>
<%
    String ctx = request.getContextPath();
    request.setAttribute("activePage", "reader");

    /* 权限：只有 administrator 能增删改，其他人只读 */
    User currentUser = (User) session.getAttribute("loginUser");
    boolean canManage = currentUser != null && currentUser.isAdmin();

    PageBean<Reader> pageBean = (PageBean<Reader>) request.getAttribute("page");
    if (pageBean == null) {
        response.sendRedirect(ctx + "/reader/list");
        return;
    }
    List<Reader> list = pageBean.getList();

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
<title>读者信息管理 - 图书信息管理系统</title>
<link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body>

<div class="app">

    <jsp:include page="/common/sidebar.jsp" />

    <div class="main">

        <div class="main-head">
            <div>
                <h1>读者信息管理</h1>
                <p>共 <%= pageBean.getTotalCount() %> 位读者<% if (keyword.length() > 0) { %>，当前筛选“<%= keyword %>”<% } %>
                    <% if (!canManage) { %><span class="muted">（当前账号为只读权限）</span><% } %></p>
            </div>
            <% if (canManage) { %>
            <a class="btn btn-sm" href="<%= ctx %>/reader/add">＋ 添加读者</a>
            <% } %>
        </div>

        <% if (msg != null && msg.length() > 0) { %>
            <div class="flash ok"><%= msg %></div>
        <% } %>

        <div class="card">

            <div class="toolbar">
                <form class="search-form" action="<%= ctx %>/reader/list" method="get">
                    <input type="text" name="keyword" value="<%= keyword %>" placeholder="按姓名搜索">
                    <button class="btn btn-sm" type="submit">搜索</button>
                    <% if (keyword.length() > 0) { %>
                        <a class="btn btn-ghost btn-sm" href="<%= ctx %>/reader/list">清除</a>
                    <% } %>
                </form>
                <div class="muted">每页 <%= pageBean.getPageSize() %> 条</div>
            </div>

            <div class="table-wrap">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th style="width:70px;">序号</th>
                            <th>姓名</th>
                            <th style="width:60px;">性别</th>
                            <th style="width:130px;">联系电话</th>
                            <th>邮箱</th>
                            <th style="width:120px;">注册日期</th>
                            <th style="width:120px;">操作</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (list.isEmpty()) { %>
                        <tr>
                            <td colspan="7" class="empty">没有查询到读者数据</td>
                        </tr>
                        <% } else {
                               for (int i = 0; i < list.size(); i++) {
                                   Reader r = list.get(i);
                                   /* 序号 = 前面所有页的记录数 + 当前行号，跨页连续 */
                                   int rowNo = pageBean.getStart() + i + 1;
                        %>
                        <tr>
                            <td><%= rowNo %></td>
                            <td><%= r.getReaderName() %></td>
                            <td><%= r.getGender() %></td>
                            <td><%= r.getPhone() == null ? "" : r.getPhone() %></td>
                            <td><%= r.getEmail() == null ? "" : r.getEmail() %></td>
                            <td><%= r.getRegisterDate() %></td>
                            <td class="ops">
                                <% if (canManage) { %>
                                <a href="<%= ctx %>/reader/edit?id=<%= r.getReaderId() %>">编辑</a>
                                <a class="danger" href="<%= ctx %>/reader/delete?id=<%= r.getReaderId() %>"
                                   onclick="return confirm('确定要删除读者【<%= r.getReaderName() %>】吗？');">删除</a>
                                <% } else { %>
                                <span class="muted">只读</span>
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
                    <a href="<%= ctx %>/reader/list?pageNo=1&keyword=<%= kw %>">首页</a>
                    <a href="<%= ctx %>/reader/list?pageNo=<%= pageBean.getPrevPage() %>&keyword=<%= kw %>">上一页</a>
                    <% for (int p = 1; p <= pageBean.getTotalPage(); p++) {
                           if (p == pageBean.getPageNo()) { %>
                        <span class="cur"><%= p %></span>
                    <%     } else { %>
                        <a href="<%= ctx %>/reader/list?pageNo=<%= p %>&keyword=<%= kw %>"><%= p %></a>
                    <%     }
                       } %>
                    <a href="<%= ctx %>/reader/list?pageNo=<%= pageBean.getNextPage() %>&keyword=<%= kw %>">下一页</a>
                    <a href="<%= ctx %>/reader/list?pageNo=<%= pageBean.getTotalPage() %>&keyword=<%= kw %>">末页</a>
                </span>
            </div>

        </div>

        <div class="footer">© 2026-2027 图书管理系统@CWJ构建开发 代码已上传Github</div>

    </div>

</div>

</body>
</html>
