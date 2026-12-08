package com.library.dao;

import java.util.List;

import com.library.bean.Reader;

/**
 * 读者 DAO 接口：分页查询 + 增删改。
 */
public interface ReaderDao {

    /** 统计记录数，keyword 为空表示查全部 */
    int count(String keyword);

    /** 分页查询：start 为起始下标（从 0 开始），pageSize 为每页条数 */
    List<Reader> findByPage(String keyword, int start, int pageSize);

    /** 按主键查询 */
    Reader findById(int readerId);

    /** 新增 */
    int insert(Reader reader);

    /** 修改 */
    int update(Reader reader);

    /** 删除 */
    int delete(int readerId);
}
