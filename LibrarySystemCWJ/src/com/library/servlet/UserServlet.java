package com.library.servlet;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.library.bean.User;
import com.library.dao.UserDao;
import com.library.dao.impl.UserDaoImpl;

/**
 * 用户业务 Servlet：注册、登录、退出。
 *
 * 三个功能共用一个 Servlet，在 web.xml 里给同一个 servlet-name 配了三个
 * url-pattern（/user/login、/user/register、/user/logout），
 * 用 getServletPath() 判断当前请求的是哪一个业务。
 *
 * 约定：
 *   GET  /user/login      → 直接打开登录页
 *   GET  /user/register   → 直接打开注册页
 *   GET  /user/logout     → 退出
 *   POST /user/login      → 提交登录
 *   POST /user/register   → 提交注册
 */
public class UserServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    /** 面向接口编程：只声明接口类型，具体实现可替换 */
    private UserDao userDao = new UserDaoImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String path = request.getServletPath();
        if ("/user/logout".equals(path)) {
            logout(request, response);
        } else if ("/user/login".equals(path)) {
            request.getRequestDispatcher("/login.jsp").forward(request, response);
        } else if ("/user/register".equals(path)) {
            request.getRequestDispatcher("/register.jsp").forward(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String path = request.getServletPath();

        if ("/user/login".equals(path)) {
            login(request, response);
        } else if ("/user/register".equals(path)) {
            register(request, response);
        } else if ("/user/logout".equals(path)) {
            logout(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
        }
    }

    /** 登录：校验账号密码，成功写入 Session 并回到首页 */
    private void login(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = trim(request.getParameter("username"));
        String password = trim(request.getParameter("password"));

        if (username.length() == 0 || password.length() == 0) {
            request.setAttribute("error", "用户名和密码都不能为空");
            request.setAttribute("username", username);
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        }

        User user = userDao.checkLogin(username, password);
        if (user == null) {
            request.setAttribute("error", "用户名或密码不正确，请重新输入");
            request.setAttribute("username", username);
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        }

        HttpSession session = request.getSession();
        session.setAttribute("loginUser", user);
        response.sendRedirect(request.getContextPath() + "/index.jsp");
    }

    /** 注册：空值、长度、两次密码一致、用户名重复都要校验 */
    private void register(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = trim(request.getParameter("username"));
        String password = trim(request.getParameter("password"));
        String confirm = trim(request.getParameter("confirm"));

        String error = null;
        if (username.length() == 0) {
            error = "用户名不能为空";
        } else if (username.length() < 3 || username.length() > 20) {
            error = "用户名长度应为 3 ~ 20 个字符";
        } else if (password.length() < 6) {
            error = "密码长度不能少于 6 位";
        } else if (!password.equals(confirm)) {
            error = "两次输入的密码不一致";
        } else if (userDao.findByUsername(username) != null) {
            error = "用户名\"" + username + "\"已被注册，请换一个";
        }

        if (error != null) {
            request.setAttribute("error", error);
            request.setAttribute("username", username);
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }

        User user = new User(username, password);
        int rows = userDao.insert(user);
        if (rows > 0) {
            request.setAttribute("msg", "注册成功，请使用新账号登录");
            request.setAttribute("username", username);
            request.getRequestDispatcher("/login.jsp").forward(request, response);
        } else {
            request.setAttribute("error", "注册失败，请稍后再试");
            request.setAttribute("username", username);
            request.getRequestDispatcher("/register.jsp").forward(request, response);
        }
    }

    /** 退出：销毁 Session 后回到首页 */
    private void logout(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        response.sendRedirect(request.getContextPath() + "/index.jsp");
    }

    /** 统一处理 null 与首尾空格 */
    private String trim(String value) {
        return value == null ? "" : value.trim();
    }
}
