<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.Connection, java.sql.ResultSet, java.sql.Statement" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
<%@ page import="com.library.bean.User" %>
<%@ page import="com.library.util.DBUtil" %>
<%
    String ctx = request.getContextPath();
    User loginUser = (User) session.getAttribute("loginUser");
    request.setAttribute("activePage", "home");

    /* ---------- 统计：读者数、图书数、借阅状态、图书分类分布 ---------- */
    int readerCount = -1;
    int bookCount = -1;
    int borrowOut = 0;      // 借出中
    int borrowBack = 0;     // 已还
    String dbState = "未连接";
    String dbError = "";
    long cost = 0L;
    List<String> catNames = new ArrayList<String>();
    List<Integer> catCounts = new ArrayList<Integer>();
    int catMax = 1;

    try {
        long begin = System.currentTimeMillis();
        Connection conn = DBUtil.getConnection();
        Statement st = conn.createStatement();

        ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM readers");
        if (rs.next()) {
            readerCount = rs.getInt(1);
        }
        rs.close();

        rs = st.executeQuery("SELECT COUNT(*) FROM books");
        if (rs.next()) {
            bookCount = rs.getInt(1);
        }
        rs.close();

        rs = st.executeQuery("SELECT status, COUNT(*) FROM borrow GROUP BY status");
        while (rs.next()) {
            if ("已还".equals(rs.getString(1))) {
                borrowBack = rs.getInt(2);
            } else {
                borrowOut = rs.getInt(2);
            }
        }
        rs.close();

        rs = st.executeQuery("SELECT category, COUNT(*) c FROM books GROUP BY category ORDER BY c DESC LIMIT 5");
        while (rs.next()) {
            catNames.add(rs.getString(1));
            catCounts.add(Integer.valueOf(rs.getInt(2)));
            if (rs.getInt(2) > catMax) {
                catMax = rs.getInt(2);
            }
        }
        rs.close();

        st.close();
        conn.close();
        cost = System.currentTimeMillis() - begin;
        dbState = "运行正常";
    } catch (Throwable e) {
        dbState = "连接失败";
        dbError = e.toString();
    }

    int borrowTotal = borrowOut + borrowBack;
    int outPercent = borrowTotal == 0 ? 0 : (int) Math.round(borrowOut * 100.0 / borrowTotal);
    String donutBg = "conic-gradient(#6f86f0 0 " + outPercent + "%, #e9ecf8 " + outPercent + "% 100%)";
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>数据总览 - 图书信息管理系统</title>
<link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body>

<div class="app">

    <jsp:include page="/common/sidebar.jsp" />

    <div class="main">

        <div class="main-head">
            <div>
                <h1>数据总览</h1>
                <p>读者、图书与借阅情况一览</p>
            </div>
            <div class="main-user">
                <% if (loginUser != null) { %>
                    <%= loginUser.getUsername() %>
                    <span class="tag <%= loginUser.isAdmin() ? "tag-admin" : "" %>"><%= loginUser.getRoleName() %> 
                    </span>
                <% } else { %>
                    未登录
                <% } %>
            </div>
        </div>

        <div class="stats">
            <div class="stat">
                <div class="label">读者总数</div>
                <div class="num"><%= readerCount < 0 ? "--" : String.valueOf(readerCount) %></div>
                <div class="hint">readers 表记录数</div>
            </div>
            <div class="stat">
                <div class="label">图书总数</div>
                <div class="num"><%= bookCount < 0 ? "--" : String.valueOf(bookCount) %></div>
                <div class="hint">books 表记录数</div>
            </div>
            <div class="stat">
                <div class="label">借出中的图书</div>
                <div class="num"><%= borrowOut %></div>
                <div class="hint">borrow 表 status = 借出</div>
            </div>
        </div>

        <div class="grid-2">

            <div class="card">
                <div class="card-head">
                    <div>
                        <h2>借阅状态分布</h2>
                        <div class="sub">借出 / 已还 占比</div>
                    </div>
                </div>
                <div class="donut-box">
                    <div class="donut" style="background: <%= donutBg %>;">
                        <div class="donut-center">
                            <b><%= outPercent %>%</b>
                            <span>借出中</span>
                        </div>
                    </div>
                    <div class="legend">
                        <div><i style="background:#6f86f0;"></i> 借出中 <b><%= borrowOut %></b></div>
                        <div><i style="background:#e0e4f4;"></i> 已归还 <b><%= borrowBack %></b></div>
                        <div><i style="background:transparent;"></i> 合计 <b><%= borrowTotal %></b></div>
                    </div>
                </div>
            </div>

            <div class="card">
                <div class="card-head">
                    <div>
                        <h2>图书分类 Top 5</h2>
                        <div class="sub">按分类统计藏书种类</div>
                    </div>
                </div>
                <div class="bars">
                    <% for (int i = 0; i < catNames.size(); i++) {
                           int c = catCounts.get(i).intValue();
                           int h = (int) Math.round(c * 100.0 / catMax);
                           if (h < 6) {
                               h = 6;
                           }
                    %>
                    <div class="bar-col" title="<%= catNames.get(i) %>：<%= c %> 种">
                        <div class="bar-value"><%= c %></div>
                        <div class="bar" style="height: <%= h %>%;"></div>
                        <div class="bar-label"><%= catNames.get(i) %></div>
                    </div>
                    <% } %>
                </div>
            </div>

        </div>

        <div class="card">
            <div class="card-head">
                <div>
                    <h2>系统状态</h2>
                    <div class="sub">数据库连接与运行环境</div>
                </div>
                <a class="btn btn-ghost btn-sm" href="<%= ctx %>/db_test.jsp">连接自检</a>
            </div>
            <div class="status-line">
                <span class="dot <%= "运行正常".equals(dbState) ? "ok" : "bad" %>"></span>
                <span>数据库：<b><%= dbState %></b></span>
                <% if (cost > 0) { %>
                    <span class="muted">（耗时 <%= cost %> ms）</span>
                <% } %>
            </div>
            <% if (!"".equals(dbError)) { %>
                <p class="err-text"><%= dbError %></p>
                <p class="muted">请检查 MySQL 是否启动、library.sql 是否导入、DBUtil 中的账号密码是否正确。</p>
            <% } %>
        </div>

        <div class="footer">© 2026-2027 图书管理系统@CWJ单独构建开发 代码已上传至Github</div>

    </div>

</div>

</body>
</html>
