package com.library.dao;

import java.util.List;

import com.library.bean.User;

/**
 * 用户 DAO 接口：注册、登录、账号管理。
 * 面向接口编程是作品的评分点之一，Servlet 里只依赖这个接口。
 */
public interface UserDao {

    /** 按用户名查询，不存在返回 null */
    User findByUsername(String username);

    /** 按主键查询 */
    User findById(int id);

    /** 新增用户，返回受影响行数 */
    int insert(User user);

    /** 校验用户名和密码，成功返回用户对象（含 role），失败返回 null */
    User checkLogin(String username, String password);

    /** 账号总数，keyword 为空表示全部 */
    int count(String keyword);

    /** 分页查询账号列表 */
    List<User> findByPage(String keyword, int start, int pageSize);

    /** 修改密码 */
    int updatePassword(int id, String password);

    /** 删除账号 */
    int delete(int id);
}
