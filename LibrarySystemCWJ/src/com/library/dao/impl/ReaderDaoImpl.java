package com.library.dao.impl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import com.library.bean.Reader;
import com.library.dao.ReaderDao;
import com.library.util.DBUtil;

/**
 * 读者 DAO 实现：分页用 LIMIT ?, ?，查询条件用 LIKE。
 */
public class ReaderDaoImpl implements ReaderDao {

    /** 统计记录数：关键词为空时统计全部 */
    public int count(String keyword) {
        String sql = "SELECT COUNT(*) FROM readers WHERE reader_name LIKE ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, "%" + (keyword == null ? "" : keyword.trim()) + "%");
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

    /** 分页查询 */
    public List<Reader> findByPage(String keyword, int start, int pageSize) {
        List<Reader> list = new ArrayList<Reader>();
        String sql = "SELECT reader_id, reader_name, gender, phone, email, register_date "
                + "FROM readers WHERE reader_name LIKE ? ORDER BY reader_id ASC LIMIT ?, ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, "%" + (keyword == null ? "" : keyword.trim()) + "%");
            ps.setInt(2, start);
            ps.setInt(3, pageSize);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(toReader(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }
        return list;
    }

    public Reader findById(int readerId) {
        String sql = "SELECT reader_id, reader_name, gender, phone, email, register_date "
                + "FROM readers WHERE reader_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, readerId);
            rs = ps.executeQuery();
            if (rs.next()) {
                return toReader(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }
        return null;
    }

    public int insert(Reader reader) {
        String sql = "INSERT INTO readers (reader_name, gender, phone, email, register_date) "
                + "VALUES (?, ?, ?, ?, ?)";
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, reader.getReaderName());
            ps.setString(2, reader.getGender());
            ps.setString(3, reader.getPhone());
            ps.setString(4, reader.getEmail());
            ps.setString(5, reader.getRegisterDate());
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
            return 0;
        } finally {
            DBUtil.close(ps, conn);
        }
    }

    public int update(Reader reader) {
        String sql = "UPDATE readers SET reader_name = ?, gender = ?, phone = ?, email = ?, "
                + "register_date = ? WHERE reader_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, reader.getReaderName());
            ps.setString(2, reader.getGender());
            ps.setString(3, reader.getPhone());
            ps.setString(4, reader.getEmail());
            ps.setString(5, reader.getRegisterDate());
            ps.setInt(6, reader.getReaderId());
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
            return 0;
        } finally {
            DBUtil.close(ps, conn);
        }
    }

    public int delete(int readerId) {
        String sql = "DELETE FROM readers WHERE reader_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, readerId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
            return 0;
        } finally {
            DBUtil.close(ps, conn);
        }
    }

    /** 把结果集当前行转成 Reader 对象 */
    private Reader toReader(ResultSet rs) throws SQLException {
        Reader reader = new Reader();
        reader.setReaderId(rs.getInt("reader_id"));
        reader.setReaderName(rs.getString("reader_name"));
        reader.setGender(rs.getString("gender"));
        reader.setPhone(rs.getString("phone"));
        reader.setEmail(rs.getString("email"));
        reader.setRegisterDate(rs.getString("register_date"));
        return reader;
    }
}
