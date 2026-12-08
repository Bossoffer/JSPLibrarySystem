package com.library.servlet;

import java.io.IOException;
import java.net.URLEncoder;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.library.bean.PageBean;
import com.library.bean.User;
import com.library.dao.UserDao;
import com.library.dao.impl.UserDaoImpl;

/**
 * 账号管理 Servlet（仅管理员可用，AuthFilter 已做拦截）：
 *   GET  /admin/user/list            账号列表（分页 + 搜索）
 *   GET  /admin/user/add             打开新增账号表单
 *   GET  /admin/user/edit?id=1       打开重置密码表单
 *   GET  /admin/user/delete?id=1     删除账号
 *   POST /admin/user/add             保存新增账号
 *   POST /admin/user/edit            保存新密码
 *
 * 说明：本模块新建的账号一律是普通用户（user 角色），
 * 系统里只有 administrator 一个管理员，避免越权。
 */
public class AdminUserServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private static final int PAGE_SIZE = 10;

    /** 最高权限账号，不允许删除 */
    private static final String ROOT_USER = "administrator";

    private UserDao userDao = new UserDaoImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String path = request.getServletPath();
        if ("/admin/user/list".equals(path)) {
            list(request, response);
        } else if ("/admin/user/add".equals(path)) {
            showForm(request, response, false);
        } else if ("/admin/user/edit".equals(path)) {
            showForm(request, response, true);
        } else if ("/admin/user/delete".equals(path)) {
            delete(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/user/list");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String path = request.getServletPath();
        if ("/admin/user/add".equals(path)) {
            save(request, response, false);
        } else if ("/admin/user/edit".equals(path)) {
            save(request, response, true);
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/user/list");
        }
    }

    /** 账号列表 */
    private void list(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = trim(request.getParameter("keyword"));
        int pageNo = toInt(request.getParameter("pageNo"), 1);

        PageBean<User> pageBean = new PageBean<User>(pageNo, PAGE_SIZE);
        pageBean.setTotalCount(userDao.count(keyword));

        if (pageBean.getPageNo() < 1) {
            pageBean.setPageNo(1);
        }
        if (pageBean.getPageNo() > pageBean.getTotalPage()) {
            pageBean.setPageNo(pageBean.getTotalPage());
        }
        pageBean.setList(userDao.findByPage(keyword, pageBean.getStart(), pageBean.getPageSize()));

        request.setAttribute("page", pageBean);
        request.setAttribute("keyword", keyword);
        request.getRequestDispatcher("/user_list.jsp").forward(request, response);
    }

    /** 新增 / 重置密码 表单 */
    private void showForm(HttpServletRequest request, HttpServletResponse response, boolean edit)
            throws ServletException, IOException {

        if (edit) {
            int id = toInt(request.getParameter("id"), 0);
            User user = userDao.findById(id);
            if (user == null) {
                redirectList(request, response, "要修改的账号不存在");
                return;
            }
            request.setAttribute("editUser", user);
        }
        request.setAttribute("mode", edit ? "edit" : "add");
        request.getRequestDispatcher("/user_form.jsp").forward(request, response);
    }

    /** 保存：新增账号 或 重置密码 */
    private void save(HttpServletRequest request, HttpServletResponse response, boolean edit)
            throws ServletException, IOException {

        String password = trim(request.getParameter("password"));
        String confirm = trim(request.getParameter("confirm"));
        String error = null;

        if (edit) {
            int id = toInt(request.getParameter("userId"), 0);
            User user = userDao.findById(id);
            if (user == null) {
                redirectList(request, response, "要修改的账号不存在");
                return;
            }
            if (password.length() < 6) {
                error = "新密码长度不能少于 6 位";
            } else if (!password.equals(confirm)) {
                error = "两次输入的密码不一致";
            }
            if (error != null) {
                request.setAttribute("error", error);
                request.setAttribute("editUser", user);
                request.setAttribute("mode", "edit");
                request.getRequestDispatcher("/user_form.jsp").forward(request, response);
                return;
            }
            int rows = userDao.updatePassword(id, password);
            redirectList(request, response, rows > 0
                    ? "账号 " + user.getUsername() + " 的密码已重置"
                    : "重置失败，请稍后重试");
            return;
        }

        // 新增账号
        String username = trim(request.getParameter("username"));
        if (username.length() < 3 || username.length() > 20) {
            error = "用户名长度应为 3 ~ 20 个字符";
        } else if (!username.matches("[A-Za-z0-9_]+")) {
            error = "用户名只能由字母、数字和下划线组成";
        } else if (password.length() < 6) {
            error = "密码长度不能少于 6 位";
        } else if (!password.equals(confirm)) {
            error = "两次输入的密码不一致";
        } else if (userDao.findByUsername(username) != null) {
            error = "用户名\"" + username + "\"已存在，请换一个";
        }

        if (error != null) {
            request.setAttribute("error", error);
            request.setAttribute("formUsername", username);
            request.setAttribute("mode", "add");
            request.getRequestDispatcher("/user_form.jsp").forward(request, response);
            return;
        }

        User user = new User(username, password);
        user.setRole(User.ROLE_USER);   // 新建账号一律是普通用户
        int rows = userDao.insert(user);
        redirectList(request, response, rows > 0
                ? "账号 " + username + " 创建成功（普通用户）"
                : "创建失败，请稍后重试");
    }

    /** 删除账号 */
    private void delete(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int id = toInt(request.getParameter("id"), 0);
        User target = userDao.findById(id);

        if (target == null) {
            redirectList(request, response, "账号不存在");
            return;
        }
        if (ROOT_USER.equals(target.getUsername())) {
            redirectList(request, response, "administrator 是最高权限账号，不允许删除");
            return;
        }

        HttpSession session = request.getSession(false);
        User loginUser = (session == null) ? null : (User) session.getAttribute("loginUser");
        if (loginUser != null && loginUser.getId() == target.getId()) {
            redirectList(request, response, "不能删除当前登录的账号");
            return;
        }

        int rows = userDao.delete(id);
        redirectList(request, response, rows > 0 ? "账号已删除" : "删除失败，请稍后重试");
    }

    private void redirectList(HttpServletRequest request, HttpServletResponse response, String msg)
            throws IOException {
        response.sendRedirect(request.getContextPath() + "/admin/user/list?msg="
                + URLEncoder.encode(msg, "UTF-8"));
    }

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }

    private int toInt(String value, int defaultValue) {
        if (value == null || value.trim().length() == 0) {
            return defaultValue;
        }
        try {
            return Integer.parseInt(value.trim());
        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }
}
