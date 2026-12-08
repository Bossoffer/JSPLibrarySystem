# 图书信息管理系统 · Library Management System

> 《WEB程序开发》课程期末作品 · 基于 **JSP + Servlet + JavaBean + JDBC + MySQL** 的 MVC 三层实现

![Java](https://img.shields.io/badge/Java-1.8-orange)
![JSP](https://img.shields.io/badge/JSP-2.3-blue)
![Servlet](https://img.shields.io/badge/Servlet-3.1-green)
![MySQL](https://img.shields.io/badge/MySQL-5.7-4479A1)
![Tomcat](https://img.shields.io/badge/Tomcat-9.0.41-F8DC75)
![License](https://img.shields.io/badge/License-MIT-lightgrey)

一个面向小型图书馆 / 资料室 / 班级图书角的图书信息管理系统。支持用户注册登录、读者与图书的分页增删改查、基于角色的权限控制、账号管理与数据总览统计，界面采用渐变侧栏 + 卡片式仪表盘风格。

---

## 目录

- [一、项目简介](#一项目简介)
- [二、功能特性](#二功能特性)
- [三、技术栈](#三技术栈)
- [四、系统预览](#四系统预览)
- [五、项目结构](#五项目结构)
- [六、快速开始](#六快速开始)
- [七、默认账号](#七默认账号)
- [八、数据库设计](#八数据库设计)
- [九、系统设计](#九系统设计)
- [十、路由一览](#十路由一览)
- [十一、核心代码解析](#十一核心代码解析)
- [十二、批量导入图书](#十二批量导入图书)
- [十三、常见问题 FAQ](#十三常见问题-faq)
- [十四、开发记录：踩过的坑](#十四开发记录踩过的坑)
- [十五、后续可改进方向](#十五后续可改进方向)
- [十六、作者与许可](#十六作者与许可)

---

## 一、项目简介

本系统用浏览器访问，管理员在页面上即可完成读者建档、图书入库、信息维护等日常事务；普通账号只能浏览数据，不能做任何修改。

代码严格按 MVC 三层组织：

- **视图层（V）**：12 个 JSP 页面，只负责展示与收集数据，页面中不出现一行 SQL；
- **控制层（C）**：4 个 Servlet，负责接收请求、校验参数、调用 DAO、选择跳转方式；
- **模型层（M）**：5 个 JavaBean + 3 个 DAO 接口与实现，SQL 全部集中在 DAO 实现类里；
- **横切组件**：2 个过滤器（编码、权限），避免在每个 Servlet 里重复写判断。

在课程要求的功能之外，还实现了角色权限控制、账号管理、数据总览统计、图书批量导入等扩展功能。

| 指标                        | 数量            |
| --------------------------- | --------------- |
| Java 源文件                 | 18 个 / 2084 行 |
| JSP 页面                    | 12 个 / 1237 行 |
| CSS                         | 1 个 / 538 行   |
| Servlet 映射（url-pattern） | 15 个           |
| 数据库表                    | 4 张            |

---

## 二、功能特性

### 2.1 功能清单

| 序号 | 模块 | 功能     | 说明                                                     | 权限     |
| :--: | ---- | -------- | -------------------------------------------------------- | -------- |
|  1   | 用户 | 注册     | 用户名 3～20 位、密码 ≥6 位、两次一致、用户名唯一        | 游客     |
|  2   | 用户 | 登录     | 校验账号密码，成功后写入 Session                         | 游客     |
|  3   | 用户 | 退出     | 销毁 Session 并回到登录页                                | 登录用户 |
|  4   | 读者 | 分页列表 | 每页 10 条，按姓名模糊搜索，序号跨页连续                 | 登录用户 |
|  5   | 读者 | 新增     | 姓名必填、手机号 11 位、邮箱含 @、注册日期必填           | 管理员   |
|  6   | 读者 | 编辑     | 表单回填，保存后返回列表并提示                           | 管理员   |
|  7   | 读者 | 删除     | 二次确认，统计与分页同步刷新                             | 管理员   |
|  8   | 图书 | 分页列表 | 每页 10 条，按书名或作者模糊搜索                         | 登录用户 |
|  9   | 图书 | 新增     | 书名必填、价格与库存数字校验、同名同作者去重             | 管理员   |
|  10  | 图书 | 编辑     | 回填原数据，校验时排除自身                               | 管理员   |
|  11  | 图书 | 删除     | 二次确认，受借阅外键保护                                 | 管理员   |
|  12  | 账号 | 账号列表 | 分页展示用户名、角色、注册时间                           | 管理员   |
|  13  | 账号 | 新建账号 | 新建账号固定为普通用户，不能创建第二个管理员             | 管理员   |
|  14  | 账号 | 重置密码 | 输入两次新密码并校验一致性                               | 管理员   |
|  15  | 账号 | 删除账号 | administrator 与当前登录账号受保护                       | 管理员   |
|  16  | 统计 | 数据总览 | 读者数、图书数、借出数、借阅占比环形图、分类 Top5 柱状图 | 登录用户 |

### 2.2 角色权限矩阵

| 功能                  | 游客（未登录） | 普通用户 `user` | 管理员 `admin` |
| --------------------- | :------------: | :-------------: | :------------: |
| 登录 / 注册           |       ✅        |        —        |       —        |
| 数据总览              |   ❌ 跳登录页   |        ✅        |       ✅        |
| 读者 / 图书列表与搜索 |       ❌        |        ✅        |       ✅        |
| 读者 / 图书的增删改   |       ❌        |  ❌ 跳无权限页   |       ✅        |
| 账号管理              |       ❌        |        ❌        |       ✅        |

> 权限判断集中在 `AuthFilter`，页面按钮的显示隐藏只是第二道保险。直接敲地址栏访问 `/reader/add` 同样会被拦截。

---

## 三、技术栈

| 分类       | 技术 / 工具                                        | 版本   |
| ---------- | -------------------------------------------------- | ------ |
| 语言       | Java                                               | 1.8    |
| 视图       | JSP（含静态/动态包含、自定义 CSS）                 | 2.3    |
| 控制器     | Servlet                                            | 3.1    |
| 数据访问   | JDBC（PreparedStatement、批处理）                  | —      |
| 数据库     | MySQL（InnoDB、utf8）                              | 5.7.36 |
| JDBC 驱动  | mysql-connector-java                               | 5.1.8  |
| Web 容器   | Apache Tomcat                                      | 9.0.41 |
| 开发工具   | Eclipse IDE for Java EE Developers（Photon 4.8.0） | —      |
| 数据库工具 | Navicat                                            | —      |

**为什么不用框架？** 课程要求理解 Servlet 与 JDBC 的底层机制，因此没有引入 Spring / MyBatis，而是手写 DAO 接口 + 实现，自己管理连接的获取与释放、事务的提交与回滚。

---

## 四、系统预览

### 数据总览

![数据总览](docs/images/01-dashboard.png)

读者数、图书数、借出数三张统计卡片，中间是按“借出 / 已还”占比着色的环形图，右侧是藏书最多的五个分类柱状图，底部显示数据库连接状态。图表全部由 CSS 绘制，未引入任何图表库。

### 读者信息管理

![读者管理](docs/images/02-reader-list.png)

每页 10 条，支持按姓名搜索；序号由“每页起点 + 当前行”计算，第 2 页从 11 开始，删除记录也不会断号。

### 图书信息管理

| 第 1 页                                   | 第 8 页                                    |
| ----------------------------------------- | ------------------------------------------ |
| ![图书列表](docs/images/03-book-list.png) | ![图书分页](docs/images/04-book-page8.png) |

### 账号管理（仅管理员）

![账号管理](docs/images/05-user-manage.png)

### 登录页

![登录页](docs/images/06-login.png)

---

## 五、项目结构

```text
LibrarySystemCWJ/
├── src/com/library/
│   ├── bean/                 实体类与分页封装
│   │   ├── User.java            用户（含角色）
│   │   ├── Reader.java          读者
│   │   ├── Book.java            图书
│   │   ├── Borrow.java          借阅记录
│   │   └── PageBean.java        分页封装
│   ├── dao/                  数据访问接口
│   │   ├── UserDao.java
│   │   ├── ReaderDao.java
│   │   └── BookDao.java
│   ├── dao/impl/             接口的 JDBC 实现（SQL 都在这里）
│   │   ├── UserDaoImpl.java
│   │   ├── ReaderDaoImpl.java
│   │   └── BookDaoImpl.java
│   ├── filter/               过滤器
│   │   ├── EncodingFilter.java  统一 UTF-8 编码
│   │   └── AuthFilter.java      登录 + 角色校验
│   ├── servlet/              控制器
│   │   ├── UserServlet.java        注册 / 登录 / 退出
│   │   ├── ReaderServlet.java      读者 CRUD
│   │   ├── BookServlet.java        图书 CRUD
│   │   └── AdminUserServlet.java   账号管理
│   └── util/
│       └── DBUtil.java           连接获取与资源关闭
├── WebContent/
│   ├── common/sidebar.jsp    侧边栏公共片段（jsp:include 引入）
│   ├── css/style.css         全站样式（538 行）
│   ├── index.jsp             数据总览
│   ├── reader_list.jsp       读者列表
│   ├── reader_form.jsp       读者新增/编辑
│   ├── book_list.jsp         图书列表
│   ├── book_form.jsp         图书新增/编辑
│   ├── user_list.jsp         账号列表
│   ├── user_form.jsp         账号新增/重置密码
│   ├── login.jsp             登录
│   ├── register.jsp          注册
│   ├── noauth.jsp            无权限提示
│   ├── db_test.jsp           数据库连接自检
│   └── WEB-INF/
│       ├── web.xml           过滤器与 Servlet 多级映射
│       └── lib/              mysql-connector-java-5.1.8-bin.jar
├── tools/                    批量导入工具
│   ├── BatchImportBooks.java
│   └── books.csv
└── 数据库文件/
    └── library.sql           建库建表 + 初始化数据
```

---

## 六、快速开始

### 6.1 环境要求

```text
JDK     1.8
Tomcat  9.0.x（本项目使用 9.0.41，端口 8081）
MySQL   5.7.x（或 5.6+）
IDE     Eclipse IDE for Java EE Developers
```

### 6.2 导入数据库

用 Navicat 打开 `数据库文件/library.sql` 全选执行，或命令行：

```bash
mysql -uroot -p < library.sql
```

执行后会创建 `library` 库，包含 4 张表和初始化数据。

### 6.3 修改数据库配置

打开 `src/com/library/util/DBUtil.java`，按自己的环境修改三个常量：

```java
private static final String DRIVER   = "com.mysql.jdbc.Driver";
private static final String URL      = "jdbc:mysql://localhost:3306/library"
                                     + "?useUnicode=true&characterEncoding=utf8&useSSL=false";
private static final String USER     = "root";
private static final String PASSWORD = "你的密码";
```

> 若使用 8.x 驱动，把 `DRIVER` 改成 `com.mysql.cj.jdbc.Driver`，并在 URL 后追加 `&serverTimezone=Asia/Shanghai`。

### 6.4 导入 Eclipse 并运行

1. **File → New → Dynamic Web Project**
   - Project name：`LibrarySystemCWJ`
   - Target runtime：`Apache Tomcat v9.0`
   - Dynamic web module version：`3.1`
   - 勾选 *Generate web.xml deployment descriptor*
2. 把本仓库的 `src`、`WebContent` 覆盖进项目
3. 确认 `WebContent/WEB-INF/lib` 下有 `mysql-connector-java-5.1.8-bin.jar`
4. **项目编码设为 UTF-8**：右键项目 → Properties → Resource → Text file encoding → Other: `UTF-8`
5. 右键项目 → **Run As → Run on Server**

### 6.5 访问

```text
http://localhost:8081/LibrarySystemCWJ/
```

若端口不是 8081，请以 `conf/server.xml` 中 `<Connector port="...">` 为准。

---

## 七、默认账号

| 账号            | 密码       | 角色     | 说明                                     |
| --------------- | ---------- | -------- | ---------------------------------------- |
| `administrator` | `admin123` | 管理员   | 唯一的管理员账号，可增删改与进入账号管理 |
| `Student`       | `123456`   | 普通用户 | 只能查看数据                             |
| `zhangsan`      | `111111`   | 普通用户 | 同上                                     |

> 系统设计上只允许存在一个管理员：注册或新建的账号一律是普通用户，界面上也不提供角色选择。

---

## 八、数据库设计

### 8.1 表关系

```text
readers (读者) 1 ───< borrow (借阅) >─── 1 books (图书)
users (账号)   独立存在，与业务表无外键关联
```

- `users` 与业务表解耦：登录账号 ≠ 借阅人；
- `borrow` 通过两个外键关联读者与图书，删除被引用的数据时数据库会拒绝（RESTRICT）。

### 8.2 表结构

#### users 用户表

| 字段        | 类型        | 约束              | 说明                                 |
| ----------- | ----------- | ----------------- | ------------------------------------ |
| id          | INT         | 主键、自增        | 用户编号                             |
| username    | VARCHAR(30) | 非空、唯一        | 登录名                               |
| password    | VARCHAR(50) | 非空              | 密码（课程作品明文存储，仅用于演示） |
| role        | VARCHAR(20) | 非空，默认 `user` | `admin` 管理员 / `user` 普通用户     |
| create_time | DATETIME    | 默认当前时间      | 注册时间                             |

#### readers 读者表

| 字段          | 类型        | 约束           | 说明     |
| ------------- | ----------- | -------------- | -------- |
| reader_id     | INT         | 主键、自增     | 读者编号 |
| reader_name   | VARCHAR(30) | 非空           | 姓名     |
| gender        | CHAR(2)     | 非空，默认“男” | 性别     |
| phone         | VARCHAR(20) | 可空           | 联系电话 |
| email         | VARCHAR(50) | 可空           | 邮箱     |
| register_date | DATE        | 非空           | 注册日期 |

#### books 图书表

| 字段         | 类型         | 约束                                     | 说明                        |
| ------------ | ------------ | ---------------------------------------- | --------------------------- |
| book_id      | INT          | 主键、自增                               | 图书编号                    |
| book_name    | VARCHAR(80)  | 非空                                     | 书名                        |
| author       | VARCHAR(40)  | 可空                                     | 作者                        |
| publisher    | VARCHAR(60)  | 可空                                     | 出版社                      |
| price        | DECIMAL(8,2) | 非空，默认 0                             | 价格                        |
| stock        | INT          | 非空，默认 0                             | 库存                        |
| category     | VARCHAR(30)  | 可空                                     | 分类                        |
| publish_date | DATE         | 可空                                     | 出版日期                    |
| —            | UNIQUE       | `uk_book_name_author(book_name, author)` | 书名+作者唯一，用于批量去重 |

#### borrow 借阅表

| 字段        | 类型        | 约束             | 说明                  |
| ----------- | ----------- | ---------------- | --------------------- |
| borrow_id   | INT         | 主键、自增       | 借阅编号              |
| reader_id   | INT         | 外键 → readers   | 读者编号              |
| book_id     | INT         | 外键 → books     | 图书编号              |
| borrow_date | DATE        | 非空             | 借出日期              |
| return_date | DATE        | 可空             | 归还日期，未还为 NULL |
| status      | VARCHAR(10) | 非空，默认“借出” | 借出 / 已还           |

### 8.3 建表语句

```sql
CREATE TABLE `users` (
  `id`          int(11)     NOT NULL AUTO_INCREMENT COMMENT '用户编号',
  `username`    varchar(30) NOT NULL COMMENT '登录名',
  `password`    varchar(50) NOT NULL COMMENT '密码',
  `create_time` datetime    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '注册时间',
  `role`        varchar(20) NOT NULL DEFAULT 'user' COMMENT 'admin / user',
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='用户表';

CREATE TABLE `readers` (
  `reader_id`     int(11)     NOT NULL AUTO_INCREMENT COMMENT '读者编号',
  `reader_name`   varchar(30) NOT NULL COMMENT '姓名',
  `gender`        char(2)     NOT NULL DEFAULT '男' COMMENT '性别',
  `phone`         varchar(20) DEFAULT NULL COMMENT '联系电话',
  `email`         varchar(50) DEFAULT NULL COMMENT '邮箱',
  `register_date` date        NOT NULL COMMENT '注册日期',
  PRIMARY KEY (`reader_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='读者表';

CREATE TABLE `books` (
  `book_id`      int(11)       NOT NULL AUTO_INCREMENT COMMENT '图书编号',
  `book_name`    varchar(80)   NOT NULL COMMENT '书名',
  `author`       varchar(40)   DEFAULT NULL COMMENT '作者',
  `publisher`    varchar(60)   DEFAULT NULL COMMENT '出版社',
  `price`        decimal(8,2)  NOT NULL DEFAULT 0.00 COMMENT '价格',
  `stock`        int(11)       NOT NULL DEFAULT 0 COMMENT '库存',
  `category`     varchar(30)   DEFAULT NULL COMMENT '分类',
  `publish_date` date          DEFAULT NULL COMMENT '出版日期',
  PRIMARY KEY (`book_id`),
  UNIQUE KEY `uk_book_name_author` (`book_name`, `author`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='图书表';

CREATE TABLE `borrow` (
  `borrow_id`   int(11)     NOT NULL AUTO_INCREMENT COMMENT '借阅编号',
  `reader_id`   int(11)     NOT NULL COMMENT '读者编号',
  `book_id`     int(11)     NOT NULL COMMENT '图书编号',
  `borrow_date` date        NOT NULL COMMENT '借出日期',
  `return_date` date        DEFAULT NULL COMMENT '归还日期',
  `status`      varchar(10) NOT NULL DEFAULT '借出' COMMENT '借出 / 已还',
  PRIMARY KEY (`borrow_id`),
  KEY `fk_borrow_reader` (`reader_id`),
  KEY `fk_borrow_book` (`book_id`),
  CONSTRAINT `fk_borrow_book`   FOREIGN KEY (`book_id`)   REFERENCES `books` (`book_id`)     ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_borrow_reader` FOREIGN KEY (`reader_id`) REFERENCES `readers` (`reader_id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='借阅表';
```

### 8.4 索引与外键的设计考虑

- **`uk_book_name_author`**：让批量导入可以使用 `INSERT IGNORE` 自动跳过重复数据；页面新增前也会先查重，避免直接抛异常。
- **两个外键使用 `RESTRICT`**：删除有借阅记录的读者或图书时，数据库直接拒绝，业务层把错误转成“该记录已被借阅引用”的提示，防止产生孤立的借阅数据。

---

## 九、系统设计

### 9.1 分层架构

| 层次     | 组成                                                         | 职责                                           |
| -------- | ------------------------------------------------------------ | ---------------------------------------------- |
| 视图层 V | 12 个 JSP + 1 个 CSS                                         | 展示数据、收集表单；不写 SQL、不写业务判断     |
| 控制层 C | UserServlet / ReaderServlet / BookServlet / AdminUserServlet | 接收请求、校验参数、调用 DAO、选择转发或重定向 |
| 模型层 M | 5 个 JavaBean + 3 组 DAO 接口与实现                          | 封装数据与全部 SQL 访问                        |
| 数据层   | MySQL `library` 库                                           | 持久化，外键与唯一索引保证完整性               |

### 9.2 一次请求的处理流程

以“管理员查看读者列表第 2 页”为例：

```text
浏览器 GET /reader/list?pageNo=2
   ↓
EncodingFilter  设置请求/响应编码为 UTF-8
   ↓
AuthFilter      取 Session 中的 loginUser → 已登录且为管理员 → 放行
   ↓
ReaderServlet   按 getServletPath() 匹配 /reader/list → list()
   ↓
PageBean        COUNT(*) 求总页数 → 页码夹紧到 [1, totalPage]
   ↓
ReaderDao       findByPage(keyword, start, 10) → LIMIT 查询
   ↓
reader_list.jsp 渲染表格，序号 = pageBean.getStart() + i + 1
```

### 9.3 分页设计

分页由 `PageBean` 统一封装，页面只负责取值：

| 属性 / 方法                       | 含义                                                 |
| --------------------------------- | ---------------------------------------------------- |
| `pageNo` / `pageSize`             | 当前页码、每页条数（业务层固定 10）                  |
| `totalCount`                      | 满足条件的总记录数                                   |
| `getTotalPage()`                  | `(totalCount + pageSize - 1) / pageSize`，空表返回 1 |
| `getStart()`                      | `(pageNo - 1) * pageSize`，供 `LIMIT ?, ?` 使用      |
| `getPrevPage()` / `getNextPage()` | 上一页 / 下一页，越界停在边界                        |
| `list`                            | 当前页数据集合                                       |

页码合法性由 Servlet 保证：查询前把 `pageNo` 夹到 `[1, totalPage]`，即使用户把地址栏改成 `pageNo=999`，也只会落在最后一页。

### 9.4 权限设计

`AuthFilter` 用两个数组描述规则，增删都只改数组：

```java
// 免登录即可访问
private static final String[] WHITE_LIST = {
        "/login.jsp", "/register.jsp", "/user/login",
        "/user/register", "/noauth.jsp", "/css/", "/favicon.ico"
};

// 需要 admin 角色
private static final String[] ADMIN_ONLY = {
        "/admin/", "/reader/add", "/reader/edit", "/reader/delete",
        "/reader_form.jsp", "/book/add", "/book/edit", "/book/delete",
        "/book_form.jsp", "/user_list.jsp", "/user_form.jsp"
};
```

---

## 十、路由一览

`web.xml` 共配置 **15 个 `url-pattern`**，覆盖 4 个 Servlet：

| 路径                 |   方法   | 所属 Servlet     | 说明                          | 权限   |
| -------------------- | :------: | ---------------- | ----------------------------- | ------ |
| `/user/login`        | GET/POST | UserServlet      | GET 打开登录页，POST 提交登录 | 公开   |
| `/user/register`     | GET/POST | UserServlet      | GET 打开注册页，POST 提交注册 | 公开   |
| `/user/logout`       |   GET    | UserServlet      | 销毁 Session                  | 登录   |
| `/reader/list`       |   GET    | ReaderServlet    | 分页列表 + 搜索               | 登录   |
| `/reader/add`        | GET/POST | ReaderServlet    | 新增表单 / 保存               | 管理员 |
| `/reader/edit`       | GET/POST | ReaderServlet    | 编辑表单 / 保存               | 管理员 |
| `/reader/delete`     |   GET    | ReaderServlet    | 删除                          | 管理员 |
| `/book/list`         |   GET    | BookServlet      | 分页列表 + 搜索               | 登录   |
| `/book/add`          | GET/POST | BookServlet      | 新增表单 / 保存               | 管理员 |
| `/book/edit`         | GET/POST | BookServlet      | 编辑表单 / 保存               | 管理员 |
| `/book/delete`       |   GET    | BookServlet      | 删除                          | 管理员 |
| `/admin/user/list`   |   GET    | AdminUserServlet | 账号列表                      | 管理员 |
| `/admin/user/add`    | GET/POST | AdminUserServlet | 新建账号                      | 管理员 |
| `/admin/user/edit`   | GET/POST | AdminUserServlet | 重置密码                      | 管理员 |
| `/admin/user/delete` |   GET    | AdminUserServlet | 删除账号                      | 管理员 |

> **多级映射**：同一个 Servlet 配置多个 `url-pattern`，在 `doGet/doPost` 中用 `request.getServletPath()` 分发到不同方法，避免为每个操作写一个 Servlet 类。

---

## 十一、核心代码解析

### 11.1 数据库工具类 DBUtil

```java
public static Connection getConnection() throws SQLException {
    return DriverManager.getConnection(URL, USER, PASSWORD);
}

public static void close(ResultSet rs, Statement st, Connection conn) {
    if (rs != null) {
        try { rs.close(); } catch (SQLException e) { e.printStackTrace(); }
    }
    close(st, conn);
}
```

驱动只在静态代码块里 `Class.forName` 一次，连接与关闭统一由工具类负责，DAO 里不用重复写 try-finally 关闭逻辑。

### 11.2 分页查询（DAO 层）

```java
String sql = "SELECT reader_id, reader_name, gender, phone, email,"
           + " register_date FROM readers WHERE reader_name LIKE ?"
           + " ORDER BY reader_id ASC LIMIT ?, ?";
ps.setString(1, "%" + keyword + "%");
ps.setInt(2, start);
ps.setInt(3, pageSize);
rs = ps.executeQuery();
while (rs.next()) { list.add(toReader(rs)); }
```

### 11.3 页码夹紧（控制层）

```java
PageBean<Reader> pageBean = new PageBean<Reader>(pageNo, PAGE_SIZE);
pageBean.setTotalCount(readerDao.count(keyword));
if (pageBean.getPageNo() < 1) {
    pageBean.setPageNo(1);
}
if (pageBean.getPageNo() > pageBean.getTotalPage()) {
    pageBean.setPageNo(pageBean.getTotalPage());
}
pageBean.setList(readerDao.findByPage(keyword,
        pageBean.getStart(), pageBean.getPageSize()));
```

### 11.4 权限过滤器

```java
HttpSession session = req.getSession(false);
User loginUser = (session == null) ? null
        : (User) session.getAttribute("loginUser");

if (loginUser == null) {
    String msg = URLEncoder.encode("请先登录后再访问", "UTF-8");
    resp.sendRedirect(ctx + "/login.jsp?msg=" + msg);
    return;
}
if (matchAny(path, ADMIN_ONLY) && !loginUser.isAdmin()) {
    req.setAttribute("deniedPath", path);
    req.getRequestDispatcher("/noauth.jsp").forward(req, resp);
    return;
}
chain.doFilter(request, response);
```

### 11.5 图书重复校验

```java
public boolean exists(String bookName, String author, int excludeId) {
    String sql = "SELECT COUNT(*) FROM books "
               + "WHERE book_name = ? AND IFNULL(author, '') = ? "
               + "AND book_id <> ?";              // 编辑时排除自己
    ps.setString(1, bookName);
    ps.setString(2, author == null ? "" : author);
    ps.setInt(3, excludeId);
    rs = ps.executeQuery();
    return rs.next() && rs.getInt(1) > 0;
}
```

### 11.6 序号跨页连续

```jsp
<% for (int i = 0; i < list.size(); i++) {
       Reader r = list.get(i);
       int rowNo = pageBean.getStart() + i + 1; %>
<tr>
    <td><%= rowNo %></td>
    ...
```

不直接显示数据库主键，删除记录后序号依然连续。

---

## 十二、批量导入图书

系统提供两种批量入库方式，避免在页面上一条条添加。

### 方式一：SQL 脚本（最快）

```sql
INSERT IGNORE INTO books (book_name, author, publisher, price, stock, category, publish_date)
VALUES
('Java并发编程实战', 'Brian Goetz', '机械工业出版社', 79.00, 8, '计算机', '2012-03-01'),
('Effective Java',   'Joshua Bloch', '机械工业出版社', 89.00, 6, '计算机', '2019-01-01');
```

配合 `books` 表的唯一索引，重复数据会被自动跳过，脚本可以反复执行。

### 方式二：Java 批处理工具

`tools/BatchImportBooks.java` 读取 `books.csv`，用 `addBatch()` / `executeBatch()` 批量插入：

```bash
cd tools
javac -encoding UTF-8 BatchImportBooks.java
java -cp ".;mysql-connector-java-5.1.8-bin.jar" BatchImportBooks books.csv
```

输出示例：

```text
已处理：20 条新增，0 条重复跳过 …
已处理：40 条新增，0 条重复跳过 …
--------------------------------
导入完成：新增 50 条，重复跳过 0 条，格式错误 0 行
当前图书总数：132 本
```

要点：

- 每 20 条提交一次，整批放在一个事务里，中途出错自动 `rollback()`；
- 使用 `INSERT IGNORE` 让重复记录跳过而不报错；
- 从 `executeBatch()` 的返回值统计“新增 / 跳过”条数。

---

## 十三、常见问题 FAQ

<details>
<summary><b>1. 启动后访问首页 404？</b></summary>


先确认 Tomcat 的实际端口。打开 `conf/server.xml`，找到 `<Connector port="8081" ...>`，端口可能不是默认的 8080。
</details>

<details>
<summary><b>2. 页面中文变成乱码？</b></summary>


三个地方要一致：

1. 项目编码：Properties → Resource → Text file encoding → UTF-8；
2. JSP 顶部：`<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>`；
3. `EncodingFilter` 已统一设置请求/响应编码，确认它没有被注释掉。
   </details>

<details>
<summary><b>3. 提示 <code>Duplicate local variable page</code>？</b></summary>


`page` 是 JSP 九大内置对象之一，不能再用作变量名。改名为 `pageBean` 即可。同理避免使用 `request`、`response`、`session`、`out`、`config`、`application`、`exception`、`pageContext`。
</details>

<details>
<summary><b>4. 登录后提示找不到 role 字段 / 报 SQLException？</b></summary>


数据库还是旧版本，`users` 表没有 `role` 列。执行升级脚本：

```sql
ALTER TABLE users ADD COLUMN role VARCHAR(20) NOT NULL DEFAULT 'user';
UPDATE users SET role = 'admin' WHERE username = 'administrator';
UPDATE users SET role = 'user' WHERE username <> 'administrator';
```

</details>

<details>
<summary><b>5. 新增图书提示“保存失败”或 SQL 报 1062？</b></summary>


`books` 上有唯一索引 `uk_book_name_author`，插入同名同作者的记录会冲突。正常路径会先查重给出友好提示；如果是直接执行 SQL，请改用 `INSERT IGNORE`。
</details>

<details>
<summary><b>6. 删除读者时提示删除失败？</b></summary>


该读者存在借阅记录，`borrow` 表的外键是 `RESTRICT` 策略。先处理借阅记录（把状态改为已还或删除），再删除读者。
</details>

<details>
<summary><b>7. 侧边栏不显示 / 页面报 500？</b></summary>


确认 `WebContent/common/sidebar.jsp` 存在。它通过 `<jsp:include page="/common/sidebar.jsp" />` 动态引入，缺少该文件会导致所有页面报错。
</details>

<details>
<summary><b>8. Eclipse 里 JSP 报红叉但网站能正常跑？</b></summary>


Eclipse 的 JSP 校验器按 HTML 4.01 与单文件上下文检查，常见误报：

- `Invalid location of tag (div)`：HTML5 允许 `<a>` 内放块级元素，校验器按老标准挑刺；
- 被包含片段单开时提示变量未定义：动态包含时片段是独立编译单元。

判断方法看报错措辞：`Duplicate local variable`、`cannot be resolved` 这类属于 Java 语义错误，会真的 500；`Invalid location of tag`、`Type safety` 属于规范提示，可以忽略。
</details>

---

## 十四、开发记录：踩过的坑

| 现象                            | 原因                                   | 解决                                                  |
| ------------------------------- | -------------------------------------- | ----------------------------------------------------- |
| 访问首页一直 404                | Tomcat 端口被改成 8081，仍按 8080 访问 | 查看 `server.xml` 确认 Connector 端口                 |
| `Duplicate local variable page` | `page` 与 JSP 内置对象重名             | 变量改名 `pageBean`                                   |
| 中文提示乱码                    | 项目编码 GBK，源文件 UTF-8             | 统一改为 UTF-8，并加 `EncodingFilter`                 |
| 新增图书遇到重复直接 500        | 唯一索引冲突抛异常                     | 插入前 `exists()` 查重，批量导入改 `INSERT IGNORE`    |
| 侧边栏单开报 `ctx` 未定义       | 静态包含时片段脱离上下文               | 改为 `jsp:include`，片段内部自行取 `getContextPath()` |
| 报告里的表格列宽不生效          | 固定布局下 Word 读取的是 `tblGrid`     | 同时设置列宽与单元格宽度                              |

---

## 十五、后续可改进方向

- [ ] 借阅与归还的完整业务流程（借书扣库存、还书加库存、超期提醒）
- [ ] 图书封面图片上传与缩略图展示
- [ ] 密码加盐哈希存储（目前为明文，仅课程演示用）
- [ ] 按分类、价格区间、出版年份的组合筛选
- [ ] 操作日志与数据导入导出（Excel）
- [ ] 引入 Maven 管理依赖，改用 Spring / MyBatis 重构对比
- [ ] 补充 JUnit 单元测试与接口自动化测试

---

## 十六、作者与许可

```text
课程：WEB程序开发
作品：图书信息管理系统
环境：Eclipse Photon 4.8 + Tomcat 9.0.41 + JDK 1.8 + MySQL 5.7
作者:Bossoffer
```

本项目为课程作业，代码可自由参考学习。若用于二次开发，请保留原作者信息。
