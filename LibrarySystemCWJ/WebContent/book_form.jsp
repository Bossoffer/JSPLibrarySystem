<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.library.bean.Book" %>
<%
    String ctx = request.getContextPath();
    request.setAttribute("activePage", "book");

    String mode = (String) request.getAttribute("mode");
    boolean edit = "edit".equals(mode);

    Book book = (Book) request.getAttribute("book");
    if (book == null) {
        book = new Book();
    }

    String error = (String) request.getAttribute("error");
    String action = edit ? (ctx + "/book/edit") : (ctx + "/book/add");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title><%= edit ? "编辑图书" : "添加图书" %> - 图书信息管理系统</title>
<link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body>

<div class="app">

    <jsp:include page="/common/sidebar.jsp" />

    <div class="main">

        <div class="main-head">
            <div>
                <h1><%= edit ? "编辑图书信息" : "添加图书" %></h1>
                <p><%= edit ? "修改后点击保存即可生效" : "带 * 的为必填项" %></p>
            </div>
            <a class="btn btn-ghost btn-sm" href="<%= ctx %>/book/list">返回列表</a>
        </div>

        <% if (error != null) { %>
            <div class="flash err"><%= error %></div>
        <% } %>

        <div class="form-card">
            <form action="<%= action %>" method="post">
                <input type="hidden" name="bookId" value="<%= book.getBookId() %>">

                <div class="field">
                    <label>书名 <span class="req">*</span></label>
                    <input type="text" name="bookName" maxlength="80" placeholder="请输入书名"
                           value="<%= book.getBookName() == null ? "" : book.getBookName() %>">
                </div>

                <div class="field-row">
                    <div class="field">
                        <label>作者</label>
                        <input type="text" name="author" maxlength="40" placeholder="作者"
                               value="<%= book.getAuthor() == null ? "" : book.getAuthor() %>">
                    </div>
                    <div class="field">
                        <label>分类</label>
                        <input type="text" name="category" maxlength="30" placeholder="如：计算机"
                               value="<%= book.getCategory() == null ? "" : book.getCategory() %>">
                    </div>
                </div>

                <div class="field">
                    <label>出版社</label>
                    <input type="text" name="publisher" maxlength="60" placeholder="出版社名称"
                           value="<%= book.getPublisher() == null ? "" : book.getPublisher() %>">
                </div>

                <div class="field-row">
                    <div class="field">
                        <label>价格（元）</label>
                        <input type="text" name="price" placeholder="例如 45.00"
                               value="<%= book.getPrice() == 0 ? "" : String.format("%.2f", book.getPrice()) %>">
                    </div>
                    <div class="field">
                        <label>库存（本）</label>
                        <input type="text" name="stock" placeholder="例如 10"
                               value="<%= book.getStock() == 0 ? "" : String.valueOf(book.getStock()) %>">
                    </div>
                </div>

                <div class="field">
                    <label>出版日期</label>
                    <input type="date" name="publishDate"
                           value="<%= book.getPublishDate() == null ? "" : book.getPublishDate() %>">
                </div>

                <div class="form-actions">
                    <button class="btn" type="submit">保 存</button>
                    <a class="btn btn-ghost" href="<%= ctx %>/book/list">取消</a>
                </div>
            </form>
        </div>

        <div class="footer">© 2026-2027 图书管理系统@CWJ构建开发 代码已上传Github</div>

    </div>

</div>

</body>
</html>
