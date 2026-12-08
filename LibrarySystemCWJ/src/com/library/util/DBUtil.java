package com.library.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

/**
 * 数据库工具类：负责加载驱动、获取连接、关闭资源。
 *
 * 使用前先改下面三个常量：URL 里的库名、USER、PASSWORD。
 * 本项目按 mysql-connector-java-5.1.48 配置；
 * 如果换成 8.x 的驱动包，把 DRIVER 改成 com.mysql.cj.jdbc.Driver，
 * 并在 URL 末尾加上 &serverTimezone=Asia/Shanghai
 */
public final class DBUtil {

    /** 驱动类名（5.1.x 用 com.mysql.jdbc.Driver） */
    private static final String DRIVER = "com.mysql.jdbc.Driver";

    /** 连接地址：库名 library */
    private static final String URL =
            "jdbc:mysql://localhost:3306/library"
            + "?useUnicode=true&characterEncoding=utf8&useSSL=false";

    /** 数据库用户名 */
    private static final String USER = "root";

    /** 数据库密码：改成你自己 MySQL 的密码 */
    private static final String PASSWORD = "root1234";

    static {
        try {
            Class.forName(DRIVER);
        } catch (ClassNotFoundException e) {
            throw new ExceptionInInitializerError(
                    "找不到 MySQL 驱动类 " + DRIVER + "，请确认 WEB-INF/lib 下有驱动 jar");
        }
    }

    private DBUtil() {
        // 工具类不允许实例化
    }

    /** 获取数据库连接 */
    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }

    /** 关闭结果集、语句、连接 */
    public static void close(ResultSet rs, Statement st, Connection conn) {
        if (rs != null) {
            try {
                rs.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        close(st, conn);
    }

    /** 关闭语句、连接 */
    public static void close(Statement st, Connection conn) {
        if (st != null) {
            try {
                st.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        if (conn != null) {
            try {
                conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    /** 页面自检用：返回当前使用的连接地址 */
    public static String getUrl() {
        return URL;
    }
}
