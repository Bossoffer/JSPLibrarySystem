package com.library.servlet;

import java.io.IOException;
import java.net.URLEncoder;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.library.bean.Book;
import com.library.bean.PageBean;
import com.library.dao.BookDao;
import com.library.dao.impl.BookDaoImpl;

/**
 * 图书业务 Servlet：分页查询、添加、编辑、删除。
 *
 * 多级映射（web.xml 里一个 servlet-name 配四个 url-pattern）：
 *   GET  /book/list?pageNo=1&keyword=Java  → 分页列表
 *   GET  /book/add                         → 新增表单
 *   GET  /book/edit?id=1                   → 编辑表单
 *   GET  /book/delete?id=1                 → 删除
 *   POST /book/add、/book/edit             → 保存
 */
public class BookServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private static final int PAGE_SIZE = 10;

    private BookDao bookDao = new BookDaoImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String path = request.getServletPath();
        if ("/book/list".equals(path)) {
            list(request, response);
        } else if ("/book/add".equals(path)) {
            showForm(request, response, false);
        } else if ("/book/edit".equals(path)) {
            showForm(request, response, true);
        } else if ("/book/delete".equals(path)) {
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
        if ("/book/add".equals(path)) {
            save(request, response, false);
        } else if ("/book/edit".equals(path)) {
            save(request, response, true);
        } else {
            response.sendRedirect(request.getContextPath() + "/book/list");
        }
    }

    /** 分页列表，关键词同时匹配书名和作者 */
    private void list(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = trim(request.getParameter("keyword"));
        int pageNo = toInt(request.getParameter("pageNo"), 1);

        PageBean<Book> page = new PageBean<Book>(pageNo, PAGE_SIZE);
        page.setTotalCount(bookDao.count(keyword));

        if (page.getPageNo() < 1) {
            page.setPageNo(1);
        }
        if (page.getPageNo() > page.getTotalPage()) {
            page.setPageNo(page.getTotalPage());
        }
        page.setList(bookDao.findByPage(keyword, page.getStart(), page.getPageSize()));

        request.setAttribute("page", page);
        request.setAttribute("keyword", keyword);
        request.getRequestDispatcher("/book_list.jsp").forward(request, response);
    }

    /** 打开新增 / 编辑表单 */
    private void showForm(HttpServletRequest request, HttpServletResponse response, boolean edit)
            throws ServletException, IOException {

        if (edit) {
            int id = toInt(request.getParameter("id"), 0);
            Book book = bookDao.findById(id);
            if (book == null) {
                redirectList(request, response, "要编辑的图书不存在");
                return;
            }
            request.setAttribute("book", book);
        }
        request.setAttribute("mode", edit ? "edit" : "add");
        request.getRequestDispatcher("/book_form.jsp").forward(request, response);
    }

    /** 保存新增或修改 */
    private void save(HttpServletRequest request, HttpServletResponse response, boolean edit)
            throws ServletException, IOException {

        Book book = new Book();
        book.setBookId(toInt(request.getParameter("bookId"), 0));
        book.setBookName(trim(request.getParameter("bookName")));
        book.setAuthor(trim(request.getParameter("author")));
        book.setPublisher(trim(request.getParameter("publisher")));
        book.setCategory(trim(request.getParameter("category")));
        book.setPublishDate(trim(request.getParameter("publishDate")));

        String error = null;
        double price = 0;
        int stock = 0;

        try {
            String p = trim(request.getParameter("price"));
            price = p.length() == 0 ? 0 : Double.parseDouble(p);
            if (price < 0) {
                error = "价格不能为负数";
            }
        } catch (NumberFormatException e) {
            error = "价格请填写数字，例如 45.00";
        }

        if (error == null) {
            try {
                String s = trim(request.getParameter("stock"));
                stock = s.length() == 0 ? 0 : Integer.parseInt(s);
                if (stock < 0) {
                    error = "库存不能为负数";
                }
            } catch (NumberFormatException e) {
                error = "库存请填写整数";
            }
        }

        if (error == null && book.getBookName().length() == 0) {
            error = "书名不能为空";
        } else if (error == null && book.getBookName().length() > 80) {
            error = "书名不能超过 80 个字符";
        } else if (error == null && bookDao.exists(book.getBookName(), book.getAuthor(),
                edit ? book.getBookId() : 0)) {
            error = "《" + book.getBookName() + "》已经在库中（书名和作者相同），不能重复添加";
        }

        book.setPrice(price);
        book.setStock(stock);

        if (error != null) {
            request.setAttribute("error", error);
            request.setAttribute("book", book);
            request.setAttribute("mode", edit ? "edit" : "add");
            request.getRequestDispatcher("/book_form.jsp").forward(request, response);
            return;
        }

        int rows = edit ? bookDao.update(book) : bookDao.insert(book);
        if (rows > 0) {
            if (edit) {
                redirectList(request, response, "图书信息已更新");
            } else {
                /* 列表按编号正序，新增记录落在最后一页，直接跳过去看 */
                redirectList(request, response, "图书添加成功", Integer.MAX_VALUE);
            }
        } else {
            request.setAttribute("error", "保存失败，请稍后重试");
            request.setAttribute("book", book);
            request.setAttribute("mode", edit ? "edit" : "add");
            request.getRequestDispatcher("/book_form.jsp").forward(request, response);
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
        int rows = bookDao.delete(id);
        redirectList(request, response, rows > 0 ? "图书已删除" : "删除失败，该图书可能已被借阅记录引用");
    }

    /** 回列表并带上提示 */
    private void redirectList(HttpServletRequest request, HttpServletResponse response, String msg)
            throws IOException {
        redirectList(request, response, msg, 1);
    }

    /** 回列表指定页并带上提示（页码越界会被列表 Action 夹到合法范围） */
    private void redirectList(HttpServletRequest request, HttpServletResponse response, String msg, int pageNo)
            throws IOException {
        response.sendRedirect(request.getContextPath() + "/book/list?pageNo=" + pageNo + "&msg="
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
