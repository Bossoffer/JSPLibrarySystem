package com.library.dao.impl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import com.library.bean.Book;
import com.library.dao.BookDao;
import com.library.util.DBUtil;

/**
 * 图书 DAO 实现：分页查询、增删改。
 */
public class BookDaoImpl implements BookDao {

    public int count(String keyword) {
        String sql = "SELECT COUNT(*) FROM books WHERE book_name LIKE ? OR author LIKE ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            String like = "%" + (keyword == null ? "" : keyword.trim()) + "%";
            ps.setString(1, like);
            ps.setString(2, like);
            rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }
        return 0;
    }

    public List<Book> findByPage(String keyword, int start, int pageSize) {
        List<Book> list = new ArrayList<Book>();
        String sql = "SELECT book_id, book_name, author, publisher, price, stock, category, publish_date "
                + "FROM books WHERE book_name LIKE ? OR author LIKE ? "
                + "ORDER BY book_id ASC LIMIT ?, ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            String like = "%" + (keyword == null ? "" : keyword.trim()) + "%";
            ps.setString(1, like);
            ps.setString(2, like);
            ps.setInt(3, start);
            ps.setInt(4, pageSize);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(toBook(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }
        return list;
    }

    public Book findById(int bookId) {
        String sql = "SELECT book_id, book_name, author, publisher, price, stock, category, publish_date "
                + "FROM books WHERE book_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, bookId);
            rs = ps.executeQuery();
            if (rs.next()) {
                return toBook(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }
        return null;
    }

    /**
     * 是否已存在同书名 + 同作者的记录。
     * 用于在插入/修改前拦住重复数据，和 books 表上的唯一索引 uk_book_name_author 保持一致。
     * excludeId：编辑时把自己排除在外，避免“和自己重复”。
     */
    public boolean exists(String bookName, String author, int excludeId) {
        String sql = "SELECT COUNT(*) FROM books "
                + "WHERE book_name = ? AND IFNULL(author, '') = ? AND book_id <> ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, bookName);
            ps.setString(2, author == null ? "" : author);
            ps.setInt(3, excludeId);
            rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }
        return false;
    }

    public int insert(Book book) {
        String sql = "INSERT INTO books (book_name, author, publisher, price, stock, category, publish_date) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)";
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, book.getBookName());
            ps.setString(2, book.getAuthor());
            ps.setString(3, book.getPublisher());
            ps.setDouble(4, book.getPrice());
            ps.setInt(5, book.getStock());
            ps.setString(6, book.getCategory());
            ps.setString(7, book.getPublishDate());
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
            return 0;
        } finally {
            DBUtil.close(ps, conn);
        }
    }

    public int update(Book book) {
        String sql = "UPDATE books SET book_name = ?, author = ?, publisher = ?, price = ?, "
                + "stock = ?, category = ?, publish_date = ? WHERE book_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, book.getBookName());
            ps.setString(2, book.getAuthor());
            ps.setString(3, book.getPublisher());
            ps.setDouble(4, book.getPrice());
            ps.setInt(5, book.getStock());
            ps.setString(6, book.getCategory());
            ps.setString(7, book.getPublishDate());
            ps.setInt(8, book.getBookId());
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
            return 0;
        } finally {
            DBUtil.close(ps, conn);
        }
    }

    public int delete(int bookId) {
        String sql = "DELETE FROM books WHERE book_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, bookId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
            return 0;
        } finally {
            DBUtil.close(ps, conn);
        }
    }

    private Book toBook(ResultSet rs) throws SQLException {
        Book book = new Book();
        book.setBookId(rs.getInt("book_id"));
        book.setBookName(rs.getString("book_name"));
        book.setAuthor(rs.getString("author"));
        book.setPublisher(rs.getString("publisher"));
        book.setPrice(rs.getDouble("price"));
        book.setStock(rs.getInt("stock"));
        book.setCategory(rs.getString("category"));
        book.setPublishDate(rs.getString("publish_date"));
        return book;
    }
}
