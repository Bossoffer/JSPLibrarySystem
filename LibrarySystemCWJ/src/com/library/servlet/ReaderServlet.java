package com.library.servlet;

import java.io.IOException;
import java.net.URLEncoder;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.library.bean.PageBean;
import com.library.bean.Reader;
import com.library.dao.ReaderDao;
import com.library.dao.impl.ReaderDaoImpl;

/**
 * 读者业务 Servlet：分页查询、添加、编辑、删除。
 *
 * 同样是一个 Servlet 配多个 url-pattern（多级映射）：
 *   GET  /reader/list?pageNo=1&keyword=张   → 分页列表
 *   GET  /reader/add                        → 打开新增表单
 *   GET  /reader/edit?id=1                  → 打开编辑表单
 *   GET  /reader/delete?id=1                → 删除后回列表
 *   POST /reader/add                        → 保存新增
 *   POST /reader/edit                       → 保存修改
 */
public class ReaderServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    /** 每页显示几条 */
    private static final int PAGE_SIZE = 10;

    private ReaderDao readerDao = new ReaderDaoImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String path = request.getServletPath();
        if ("/reader/list".equals(path)) {
            list(request, response);
        } else if ("/reader/add".equals(path)) {
            showForm(request, response, false);
        } else if ("/reader/edit".equals(path)) {
            showForm(request, response, true);
        } else if ("/reader/delete".equals(path)) {
            delete(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String path = request.getServletPath();
        if ("/reader/add".equals(path)) {
            save(request, response, false);
        } else if ("/reader/edit".equals(path)) {
            save(request, response, true);
        } else {
            response.sendRedirect(request.getContextPath() + "/reader/list");
        }
    }

    /** 分页列表：count → 夹紧页码 → 取当页数据 */
    private void list(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = trim(request.getParameter("keyword"));
        int pageNo = toInt(request.getParameter("pageNo"), 1);

        PageBean<Reader> page = new PageBean<Reader>(pageNo, PAGE_SIZE);
        page.setTotalCount(readerDao.count(keyword));

        if (page.getPageNo() < 1) {
            page.setPageNo(1);
        }
        if (page.getPageNo() > page.getTotalPage()) {
            page.setPageNo(page.getTotalPage());
        }
        page.setList(readerDao.findByPage(keyword, page.getStart(), page.getPageSize()));

        request.setAttribute("page", page);
        request.setAttribute("keyword", keyword);
        request.getRequestDispatcher("/reader_list.jsp").forward(request, response);
    }

    /** 打开新增 / 编辑表单 */
    private void showForm(HttpServletRequest request, HttpServletResponse response, boolean edit)
            throws ServletException, IOException {

        if (edit) {
            int id = toInt(request.getParameter("id"), 0);
            Reader reader = readerDao.findById(id);
            if (reader == null) {
                redirectList(request, response, "要编辑的读者不存在");
                return;
            }
            request.setAttribute("reader", reader);
        }
        request.setAttribute("mode", edit ? "edit" : "add");
        request.getRequestDispatcher("/reader_form.jsp").forward(request, response);
    }

    /** 保存新增或修改 */
    private void save(HttpServletRequest request, HttpServletResponse response, boolean edit)
            throws ServletException, IOException {

        Reader reader = new Reader();
        reader.setReaderId(toInt(request.getParameter("readerId"), 0));
        reader.setReaderName(trim(request.getParameter("readerName")));
        reader.setGender(trim(request.getParameter("gender")));
        reader.setPhone(trim(request.getParameter("phone")));
        reader.setEmail(trim(request.getParameter("email")));
        reader.setRegisterDate(trim(request.getParameter("registerDate")));

        String error = null;
        if (reader.getReaderName().length() == 0) {
            error = "读者姓名不能为空";
        } else if (reader.getReaderName().length() > 30) {
            error = "读者姓名不能超过 30 个字符";
        } else if (reader.getPhone().length() > 0 && !reader.getPhone().matches("1\\d{10}")) {
            error = "联系电话请填写 11 位手机号";
        } else if (reader.getEmail().length() > 0 && reader.getEmail().indexOf('@') < 0) {
            error = "邮箱格式不正确";
        } else if (reader.getRegisterDate().length() == 0) {
            error = "请选择注册日期";
        }

        if (error != null) {
            request.setAttribute("error", error);
            request.setAttribute("reader", reader);
            request.setAttribute("mode", edit ? "edit" : "add");
            request.getRequestDispatcher("/reader_form.jsp").forward(request, response);
            return;
        }

        int rows = edit ? readerDao.update(reader) : readerDao.insert(reader);
        if (rows > 0) {
            if (edit) {
                redirectList(request, response, "读者信息已更新");
            } else {
                /* 列表按编号正序，新增记录落在最后一页，直接跳过去看 */
                redirectList(request, response, "读者添加成功", Integer.MAX_VALUE);
            }
        } else {
            request.setAttribute("error", "保存失败，请稍后重试");
            request.setAttribute("reader", reader);
            request.setAttribute("mode", edit ? "edit" : "add");
            request.getRequestDispatcher("/reader_form.jsp").forward(request, response);
        }
    }

    /** 删除 */
    private void delete(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int id = toInt(request.getParameter("id"), 0);
        if (id <= 0) {
            redirectList(request, response, "参数错误，删除失败");
            return;
        }
        int rows = readerDao.delete(id);
        redirectList(request, response, rows > 0 ? "读者已删除" : "删除失败，该读者可能已被借阅记录引用");
    }

    /** 回列表页并带上提示信息 */
    private void redirectList(HttpServletRequest request, HttpServletResponse response, String msg)
            throws IOException {
        redirectList(request, response, msg, 1);
    }

    /** 回列表页指定页并带上提示信息（页码越界会被列表 Action 夹到合法范围） */
    private void redirectList(HttpServletRequest request, HttpServletResponse response, String msg, int pageNo)
            throws IOException {
        String url = request.getContextPath() + "/reader/list?pageNo=" + pageNo + "&msg="
                + URLEncoder.encode(msg, "UTF-8");
        response.sendRedirect(url);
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
