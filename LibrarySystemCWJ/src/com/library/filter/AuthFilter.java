package com.library.filter;

import java.io.IOException;
import java.net.URLEncoder;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.library.bean.User;

/**
 * 权限过滤器：解决“任何账号都能改数据”的问题。
 *
 * 规则分两层：
 *  1. 登录校验 —— 除登录、注册、样式表外，所有请求必须已登录，否则跳登录页；
 *  2. 角色校验 —— 读者/图书的增删改、账号管理（/admin/*）只允许 admin 角色，
 *     即只有 administrator 账号能操作；普通用户只能查看。
 *
 * 在 web.xml 里映射到 /*，并排在 EncodingFilter 之后。
 */
public class AuthFilter implements Filter {

    /** 不需要登录就能访问的路径前缀 */
    private static final String[] WHITE_LIST = {
            "/login.jsp",
            "/register.jsp",
            "/user/login",
            "/user/register",
            "/noauth.jsp",
            "/css/",
            "/favicon.ico"
    };

    /** 需要 admin 角色才能访问的路径（增删改 + 账号管理 + 相关表单页） */
    private static final String[] ADMIN_ONLY = {
            "/admin/",
            "/reader/add",
            "/reader/edit",
            "/reader/delete",
            "/reader_form.jsp",
            "/book/add",
            "/book/edit",
            "/book/delete",
            "/book_form.jsp",
            "/user_list.jsp",
            "/user_form.jsp"
    };

    public void init(FilterConfig config) throws ServletException {
        // 无需初始化参数
    }

    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;

        String ctx = req.getContextPath();
        String uri = req.getRequestURI();
        String path = uri.length() >= ctx.length() ? uri.substring(ctx.length()) : uri;
        if (path.length() == 0) {
            path = "/";
        }

        // 1. 白名单直接放行
        if (matchAny(path, WHITE_LIST)) {
            chain.doFilter(request, response);
            return;
        }

        // 2. 是否已登录
        HttpSession session = req.getSession(false);
        User loginUser = (session == null) ? null : (User) session.getAttribute("loginUser");

        if (loginUser == null) {
            String msg = URLEncoder.encode("请先登录后再访问", "UTF-8");
            resp.sendRedirect(ctx + "/login.jsp?msg=" + msg);
            return;
        }

        // 3. 角色校验：非管理员不能做增删改，也不能进账号管理
        if (matchAny(path, ADMIN_ONLY) && !loginUser.isAdmin()) {
            req.setAttribute("deniedPath", path);
            req.getRequestDispatcher("/noauth.jsp").forward(request, response);
            return;
        }

        chain.doFilter(request, response);
    }

    public void destroy() {
        // 无需释放资源
    }

    /** 路径是否命中前缀列表 */
    private boolean matchAny(String path, String[] prefixes) {
        for (int i = 0; i < prefixes.length; i++) {
            if (path.startsWith(prefixes[i])) {
                return true;
            }
        }
        return false;
    }
}
