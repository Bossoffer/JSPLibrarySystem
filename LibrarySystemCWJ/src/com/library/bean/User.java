package com.library.bean;

/**
 * 用户实体：对应 users 表，用于注册、登录和权限判断。
 *
 * role 取值：
 *   admin —— 管理员（只有 administrator 账号是管理员），可管理读者、图书和账号；
 *   user  —— 普通用户，只能查看和搜索。
 */
public class User {

    /** 角色常量：管理员 */
    public static final String ROLE_ADMIN = "admin";

    /** 角色常量：普通用户 */
    public static final String ROLE_USER = "user";

    private int id;
    private String username;
    private String password;
    private String role = ROLE_USER;
    private String createTime;

    public User() {
    }

    public User(String username, String password) {
        this.username = username;
        this.password = password;
    }

    /** 是否管理员 */
    public boolean isAdmin() {
        return ROLE_ADMIN.equals(role);
    }

    /** 角色中文名，页面直接显示 */
    public String getRoleName() {
        return isAdmin() ? "管理员" : "普通用户";
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public String getRole() {
        return role;
    }

    public void setRole(String role) {
        this.role = role == null || role.trim().length() == 0 ? ROLE_USER : role;
    }

    public String getCreateTime() {
        return createTime;
    }

    public void setCreateTime(String createTime) {
        this.createTime = createTime;
    }
}
