package com.library.dao;

import java.util.List;

import com.library.bean.Book;

/**
 * 图书 DAO 接口：分页查询 + 增删改。
 */
public interface BookDao {

    /** 统计记录数，keyword 同时匹配书名和作者 */
    int count(String keyword);

    /** 分页查询 */
    List<Book> findByPage(String keyword, int start, int pageSize);

    /** 按主键查询 */
    Book findById(int bookId);

    /** 是否已存在同书名+同作者的记录（excludeId 用于编辑时排除自己） */
    boolean exists(String bookName, String author, int excludeId);

    /** 新增 */
    int insert(Book book);

    /** 修改 */
    int update(Book book);

    /** 删除 */
    int delete(int bookId);
}
