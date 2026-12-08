<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.Connection, java.sql.ResultSet, java.sql.Statement, java.util.ArrayList" %>
<%@ page import="com.library.util.DBUtil" %>
<%
    /* ---------- 数据库自检页：把连接过程、表清单、异常都摊开 ---------- */
    StringBuilder log = new StringBuilder();
    String state = "失败";
    try {
        log.append("1) 加载驱动、获取连接 ……\n");
        Connection conn = DBUtil.getConnection();
        log.append("   连接成功：").append(DBUtil.getUrl()).append("\n");

        log.append("2) 数据库中的表 ……\n");
        Statement st = conn.createStatement();
        ResultSet rs = st.executeQuery("SHOW TABLES");
        while (rs.next()) {
            log.append("   - ").append(rs.getString(1)).append("\n");
        }
        rs.close();

        log.append("3) 各表记录数 ……\n");
        String[] tables = {"users", "readers", "books", "borrow"};
        for (int i = 0; i < tables.length; i++) {
            ResultSet r2 = st.executeQuery("SELECT COUNT(*) FROM " + tables[i]);
            if (r2.next()) {
                log.append("   ").append(tables[i]).append(" = ").append(r2.getInt(1)).append(" 条\n");
            }
            r2.close();
        }
        st.close();
        conn.close();
        state = "成功";
    } catch (Throwable e) {
        log.append("\n[异常] ").append(e.toString()).append("\n");
        StackTraceElement[] trace = e.getStackTrace();
        for (int i = 0; i < trace.length && i < 6; i++) {
            log.append("    at ").append(trace[i]).append("\n");
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>数据库连接自检</title>
<link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="topbar">
    <div class="brand">数据库连接自检</div>
    <div class="sub">排查“连不上数据库”时先看这一页</div>
</div>
<div class="wrap">
    <div class="panel">
        <h2>检测结果：<span class="<%= "成功".equals(state) ? "ok" : "bad" %>"><%= state %></span></h2>
        <pre class="log"><%= log.toString() %></pre>
        <p class="tip">
            常见原因：① MySQL 服务没启动；② 没导入 library.sql；③ DBUtil 里的 root 密码不对；
            ④ WEB-INF/lib 下没有 mysql-connector-java-5.1.48.jar；⑤ 端口不是 3306。
        </p>
        <p><a href="index.jsp">返回首页</a></p>
    </div>
</div>
</body>
</html>
