<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>
<%@ page import="com.library.bean.Reader" %>
<%
    String ctx = request.getContextPath();
    request.setAttribute("activePage", "reader");

    String mode = (String) request.getAttribute("mode");
    boolean edit = "edit".equals(mode);

    Reader reader = (Reader) request.getAttribute("reader");
    if (reader == null) {
        reader = new Reader();
        reader.setGender("男");
        reader.setRegisterDate(new SimpleDateFormat("yyyy-MM-dd").format(new Date()));
    }

    String error = (String) request.getAttribute("error");
    String action = edit ? (ctx + "/reader/edit") : (ctx + "/reader/add");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title><%= edit ? "编辑读者" : "添加读者" %> - 图书信息管理系统</title>
<link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body>

<div class="app">

    <jsp:include page="/common/sidebar.jsp" />

    <div class="main">

        <div class="main-head">
            <div>
                <h1><%= edit ? "编辑读者信息" : "添加读者" %></h1>
                <p><%= edit ? "修改后点击保存即可生效" : "带 * 的为必填项" %></p>
            </div>
            <a class="btn btn-ghost btn-sm" href="<%= ctx %>/reader/list">返回列表</a>
        </div>

        <% if (error != null) { %>
            <div class="flash err"><%= error %></div>
        <% } %>

        <div class="form-card">
            <form action="<%= action %>" method="post">
                <input type="hidden" name="readerId" value="<%= reader.getReaderId() %>">

                <div class="field">
                    <label>读者姓名 <span class="req">*</span></label>
                    <input type="text" name="readerName" maxlength="30" placeholder="请输入读者姓名"
                           value="<%= reader.getReaderName() == null ? "" : reader.getReaderName() %>">
                </div>

                <div class="field-row">
                    <div class="field">
                        <label>性别</label>
                        <select name="gender">
                            <option value="男" <%= "男".equals(reader.getGender()) ? "selected" : "" %>>男</option>
                            <option value="女" <%= "女".equals(reader.getGender()) ? "selected" : "" %>>女</option>
                        </select>
                    </div>
                    <div class="field">
                        <label>注册日期 <span class="req">*</span></label>
                        <input type="date" name="registerDate"
                               value="<%= reader.getRegisterDate() == null ? "" : reader.getRegisterDate() %>">
                    </div>
                </div>

                <div class="field">
                    <label>联系电话</label>
                    <input type="text" name="phone" maxlength="11" placeholder="11 位手机号"
                           value="<%= reader.getPhone() == null ? "" : reader.getPhone() %>">
                </div>

                <div class="field">
                    <label>邮箱</label>
                    <input type="text" name="email" maxlength="50" placeholder="例如 abc@qq.com"
                           value="<%= reader.getEmail() == null ? "" : reader.getEmail() %>">
                </div>

                <div class="form-actions">
                    <button class="btn" type="submit">保 存</button>
                    <a class="btn btn-ghost" href="<%= ctx %>/reader/list">取消</a>
                </div>
            </form>
        </div>

        <div class="footer">© 2026-2027 图书管理系统@CWJ构建开发 代码已上传Github</div>

    </div>

</div>

</body>
</html>
