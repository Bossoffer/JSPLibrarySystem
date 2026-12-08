/*
 Navicat Premium Data Transfer

 Source Server         : JSP_Database
 Source Server Type    : MySQL
 Source Server Version : 50736
 Source Host           : localhost:3306
 Source Schema         : library

 Target Server Type    : MySQL
 Target Server Version : 50736
 File Encoding         : 65001

 Date: 07/12/2026 18:44:21
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for books
-- ----------------------------
DROP TABLE IF EXISTS `books`;
CREATE TABLE `books`  (
  `book_id` int(11) NOT NULL AUTO_INCREMENT COMMENT '图书编号',
  `book_name` varchar(80) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL COMMENT '书名',
  `author` varchar(40) CHARACTER SET utf8 COLLATE utf8_general_ci NULL DEFAULT NULL COMMENT '作者',
  `publisher` varchar(60) CHARACTER SET utf8 COLLATE utf8_general_ci NULL DEFAULT NULL COMMENT '出版社',
  `price` decimal(8, 2) NOT NULL DEFAULT 0.00 COMMENT '价格',
  `stock` int(11) NOT NULL DEFAULT 0 COMMENT '库存',
  `category` varchar(30) CHARACTER SET utf8 COLLATE utf8_general_ci NULL DEFAULT NULL COMMENT '分类',
  `publish_date` date NULL DEFAULT NULL COMMENT '出版日期',
  PRIMARY KEY (`book_id`) USING BTREE,
  UNIQUE INDEX `uk_book_name_author`(`book_name`, `author`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 86 CHARACTER SET = utf8 COLLATE = utf8_general_ci COMMENT = '图书表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of books
-- ----------------------------
INSERT INTO `books` VALUES (1, 'Java核心技术 卷I', 'Cay S. Horstmann', '机械工业出版社', 119.00, 12, '计算机', '2022-01-01');
INSERT INTO `books` VALUES (2, 'Java Web开发详解', '孙卫琴', '电子工业出版社', 89.00, 8, '计算机', '2021-06-01');
INSERT INTO `books` VALUES (3, '深入理解Java虚拟机', '周志明', '机械工业出版社', 99.00, 5, '计算机', '2019-12-01');
INSERT INTO `books` VALUES (4, 'MySQL必知必会', 'Ben Forta', '人民邮电出版社', 49.00, 20, '计算机', '2009-01-01');
INSERT INTO `books` VALUES (5, 'Head First 设计模式', 'Freeman', '中国电力出版社', 98.00, 6, '计算机', '2007-09-01');
INSERT INTO `books` VALUES (6, '算法导论', 'Thomas H. Cormen', '机械工业出版社', 128.00, 4, '计算机', '2013-01-01');
INSERT INTO `books` VALUES (7, '计算机网络（第7版）', '谢希仁', '电子工业出版社', 49.00, 15, '计算机', '2017-01-01');
INSERT INTO `books` VALUES (8, '操作系统概念', 'Silberschatz', '机械工业出版社', 79.00, 7, '计算机', '2018-01-01');
INSERT INTO `books` VALUES (9, '数据库系统概论', '王珊', '高等教育出版社', 42.00, 18, '计算机', '2014-09-01');
INSERT INTO `books` VALUES (10, 'Python编程从入门到实践', 'Eric Matthes', '人民邮电出版社', 89.00, 10, '计算机', '2020-10-01');
INSERT INTO `books` VALUES (11, '活着', '余华', '作家出版社', 45.00, 25, '文学', '2012-08-01');
INSERT INTO `books` VALUES (12, '平凡的世界', '路遥', '北京十月文艺出版社', 108.00, 14, '文学', '2017-06-01');
INSERT INTO `books` VALUES (13, '围城', '钱钟书', '人民文学出版社', 39.00, 11, '文学', '1991-02-01');
INSERT INTO `books` VALUES (14, '百年孤独', '加西亚·马尔克斯', '南海出版公司', 55.00, 9, '文学', '2011-06-01');
INSERT INTO `books` VALUES (15, '三体', '刘慈欣', '重庆出版社', 93.00, 16, '科幻', '2008-01-01');
INSERT INTO `books` VALUES (16, '流浪地球', '刘慈欣', '长江文艺出版社', 32.00, 13, '科幻', '2008-11-01');
INSERT INTO `books` VALUES (17, '明朝那些事儿', '当年明月', '浙江人民出版社', 358.00, 6, '历史', '2011-11-01');
INSERT INTO `books` VALUES (18, '人类简史', '尤瓦尔·赫拉利', '中信出版社', 68.00, 8, '历史', '2014-11-01');
INSERT INTO `books` VALUES (19, '中国哲学简史', '冯友兰', '北京大学出版社', 45.00, 5, '哲学', '2013-01-01');
INSERT INTO `books` VALUES (20, '经济学原理', '曼昆', '北京大学出版社', 88.00, 7, '经济', '2015-05-01');
INSERT INTO `books` VALUES (21, '管理学（第13版）', '罗宾斯', '中国人民大学出版社', 79.00, 6, '管理', '2017-09-01');
INSERT INTO `books` VALUES (22, '大学英语四级真题', '新东方', '浙江教育出版社', 39.80, 30, '外语', '2023-01-01');
INSERT INTO `books` VALUES (23, '新概念英语2', '亚历山大', '外语教学与研究出版社', 45.90, 22, '外语', '1997-10-01');
INSERT INTO `books` VALUES (24, '高等数学（上册）', '同济大学', '高等教育出版社', 39.50, 40, '教材', '2014-07-01');
INSERT INTO `books` VALUES (25, '线性代数', '同济大学', '高等教育出版社', 25.00, 38, '教材', '2014-06-01');
INSERT INTO `books` VALUES (26, '概率论与数理统计', '盛骤', '高等教育出版社', 33.00, 35, '教材', '2008-06-01');
INSERT INTO `books` VALUES (27, '大学物理（上）', '马文蔚', '高等教育出版社', 42.00, 28, '教材', '2014-08-01');
INSERT INTO `books` VALUES (28, 'C程序设计（第五版）', '谭浩强', '清华大学出版社', 45.00, 24, '教材', '2017-08-01');
INSERT INTO `books` VALUES (29, '数据结构（C语言版）', '严蔚敏', '清华大学出版社', 35.00, 19, '教材', '2007-05-01');
INSERT INTO `books` VALUES (30, '软件工程导论', '张海藩', '清华大学出版社', 39.50, 12, '教材', '2013-08-01');
INSERT INTO `books` VALUES (31, '学前儿童科学教育（第五版）', '郦燕君', '高等教育出版社', 26.00, 5, '教育类', '2026-12-01');
INSERT INTO `books` VALUES (32, '舞蹈基础与幼儿舞蹈（第四版）', '邹琳玲 许乐乐', '高等教育出版社', 42.00, 6, '教育类', '2026-12-01');
INSERT INTO `books` VALUES (36, 'Java并发编程实战', 'Brian Goetz', '机械工业出版社', 79.00, 8, '计算机', '2012-03-01');
INSERT INTO `books` VALUES (37, 'Effective Java', 'Joshua Bloch', '机械工业出版社', 89.00, 6, '计算机', '2019-01-01');
INSERT INTO `books` VALUES (38, 'Spring实战（第5版）', 'Craig Walls', '人民邮电出版社', 99.00, 7, '计算机', '2020-05-01');
INSERT INTO `books` VALUES (39, 'MyBatis从入门到精通', '刘增辉', '电子工业出版社', 79.00, 9, '计算机', '2017-07-01');
INSERT INTO `books` VALUES (40, '高性能MySQL', 'Baron Schwartz', '电子工业出版社', 128.00, 4, '计算机', '2013-05-01');
INSERT INTO `books` VALUES (41, 'Redis设计与实现', '黄健宏', '机械工业出版社', 79.00, 6, '计算机', '2014-06-01');
INSERT INTO `books` VALUES (42, '图解HTTP', '上野宣', '人民邮电出版社', 49.00, 11, '计算机', '2014-05-01');
INSERT INTO `books` VALUES (43, '计算机网络 自顶向下方法', 'James Kurose', '机械工业出版社', 89.00, 5, '计算机', '2018-06-01');
INSERT INTO `books` VALUES (44, '代码整洁之道', 'Robert C. Martin', '人民邮电出版社', 59.00, 7, '计算机', '2010-01-01');
INSERT INTO `books` VALUES (45, '重构 改善既有代码的设计', 'Martin Fowler', '人民邮电出版社', 99.00, 5, '计算机', '2019-05-01');
INSERT INTO `books` VALUES (46, '深入理解计算机系统', 'Randal E. Bryant', '机械工业出版社', 139.00, 6, '计算机', '2016-11-01');
INSERT INTO `books` VALUES (47, 'JavaScript高级程序设计', 'Nicholas C. Zakas', '人民邮电出版社', 99.00, 8, '计算机', '2020-05-01');
INSERT INTO `books` VALUES (48, '鸟哥的Linux私房菜', '鸟哥', '人民邮电出版社', 88.00, 6, '计算机', '2018-01-01');
INSERT INTO `books` VALUES (49, '算法（第4版）', 'Robert Sedgewick', '人民邮电出版社', 99.00, 5, '计算机', '2012-10-01');
INSERT INTO `books` VALUES (50, '人工智能 一种现代的方法', 'Stuart Russell', '清华大学出版社', 128.00, 3, '计算机', '2013-09-01');
INSERT INTO `books` VALUES (51, '数据挖掘导论', 'Pang-Ning Tan', '人民邮电出版社', 69.00, 4, '计算机', '2011-01-01');
INSERT INTO `books` VALUES (52, '机器学习', '周志华', '清华大学出版社', 88.00, 6, '计算机', '2016-01-01');
INSERT INTO `books` VALUES (53, '深度学习', 'Ian Goodfellow', '人民邮电出版社', 168.00, 3, '计算机', '2017-08-01');
INSERT INTO `books` VALUES (54, '统计学习方法', '李航', '清华大学出版社', 69.00, 4, '计算机', '2019-05-01');
INSERT INTO `books` VALUES (55, '黑客与画家', 'Paul Graham', '人民邮电出版社', 59.00, 5, '计算机', '2011-04-01');
INSERT INTO `books` VALUES (56, '红楼梦', '曹雪芹', '人民文学出版社', 59.70, 12, '文学', '1996-12-01');
INSERT INTO `books` VALUES (57, '西游记', '吴承恩', '人民文学出版社', 47.20, 10, '文学', '2010-08-01');
INSERT INTO `books` VALUES (58, '水浒传', '施耐庵', '人民文学出版社', 53.30, 9, '文学', '1997-01-01');
INSERT INTO `books` VALUES (59, '三国演义', '罗贯中', '人民文学出版社', 58.00, 9, '文学', '1998-05-01');
INSERT INTO `books` VALUES (60, '呐喊', '鲁迅', '人民文学出版社', 29.00, 14, '文学', '2000-01-01');
INSERT INTO `books` VALUES (61, '边城', '沈从文', '北京十月文艺出版社', 32.00, 8, '文学', '2017-03-01');
INSERT INTO `books` VALUES (62, '骆驼祥子', '老舍', '人民文学出版社', 28.00, 12, '文学', '2012-06-01');
INSERT INTO `books` VALUES (63, '白鹿原', '陈忠实', '人民文学出版社', 45.00, 7, '文学', '2012-09-01');
INSERT INTO `books` VALUES (64, '尘埃落定', '阿来', '人民文学出版社', 39.00, 6, '文学', '1998-01-01');
INSERT INTO `books` VALUES (65, '平凡的世界（普及版）', '路遥', '北京十月文艺出版社', 68.00, 11, '文学', '2017-06-01');
INSERT INTO `books` VALUES (66, '万历十五年', '黄仁宇', '中华书局', 28.00, 9, '历史', '2007-01-01');
INSERT INTO `books` VALUES (67, '中国通史', '吕思勉', '中华书局', 49.00, 5, '历史', '2015-09-01');
INSERT INTO `books` VALUES (68, '史记', '司马迁', '中华书局', 98.00, 4, '历史', '2014-08-01');
INSERT INTO `books` VALUES (69, '全球通史', '斯塔夫里阿诺斯', '北京大学出版社', 138.00, 3, '历史', '2006-10-01');
INSERT INTO `books` VALUES (70, '枪炮 病菌与钢铁', '贾雷德·戴蒙德', '中信出版社', 69.00, 6, '历史', '2016-07-01');
INSERT INTO `books` VALUES (71, '时间简史', '史蒂芬·霍金', '湖南科学技术出版社', 45.00, 8, '科普', '2010-04-01');
INSERT INTO `books` VALUES (72, '果壳中的宇宙', '史蒂芬·霍金', '湖南科学技术出版社', 55.00, 6, '科普', '2010-04-01');
INSERT INTO `books` VALUES (73, '生命是什么', '薛定谔', '商务印书馆', 26.00, 7, '科普', '2017-12-01');
INSERT INTO `books` VALUES (74, '上帝掷骰子吗', '曹天元', '北京联合出版公司', 59.90, 5, '科普', '2019-04-01');
INSERT INTO `books` VALUES (75, '经济学原理（第8版）', '曼昆', '北京大学出版社', 118.00, 5, '经济', '2020-04-01');
INSERT INTO `books` VALUES (76, '国富论', '亚当·斯密', '商务印书馆', 78.00, 4, '经济', '2015-05-01');
INSERT INTO `books` VALUES (77, '资本论', '马克思', '人民出版社', 158.00, 3, '经济', '2004-01-01');
INSERT INTO `books` VALUES (78, '薛兆丰经济学讲义', '薛兆丰', '中信出版社', 68.00, 7, '经济', '2018-07-01');
INSERT INTO `books` VALUES (79, '卓有成效的管理者', '彼得·德鲁克', '机械工业出版社', 45.00, 6, '管理', '2019-01-01');
INSERT INTO `books` VALUES (80, '影响力', '罗伯特·西奥迪尼', '万卷出版公司', 58.00, 5, '管理', '2010-09-01');
INSERT INTO `books` VALUES (81, '金字塔原理', '芭芭拉·明托', '南海出版公司', 68.00, 4, '管理', '2013-08-01');
INSERT INTO `books` VALUES (82, '小王子', '圣埃克苏佩里', '人民文学出版社', 25.00, 15, '少儿', '2018-01-01');
INSERT INTO `books` VALUES (83, '夏洛的网', 'E.B.怀特', '上海译文出版社', 29.00, 13, '少儿', '2014-07-01');
INSERT INTO `books` VALUES (84, '窗边的小豆豆', '黑柳彻子', '南海出版公司', 39.50, 10, '少儿', '2018-06-01');
INSERT INTO `books` VALUES (85, '艺术的故事', '贡布里希', '广西美术出版社', 280.00, 2, '艺术', '2008-04-01');

-- ----------------------------
-- Table structure for borrow
-- ----------------------------
DROP TABLE IF EXISTS `borrow`;
CREATE TABLE `borrow`  (
  `borrow_id` int(11) NOT NULL AUTO_INCREMENT COMMENT '借阅编号',
  `reader_id` int(11) NOT NULL COMMENT '读者编号',
  `book_id` int(11) NOT NULL COMMENT '图书编号',
  `borrow_date` date NOT NULL COMMENT '借出日期',
  `return_date` date NULL DEFAULT NULL COMMENT '归还日期',
  `status` varchar(10) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT '借出' COMMENT '状态：借出 / 已还',
  PRIMARY KEY (`borrow_id`) USING BTREE,
  INDEX `fk_borrow_reader`(`reader_id`) USING BTREE,
  INDEX `fk_borrow_book`(`book_id`) USING BTREE,
  CONSTRAINT `fk_borrow_book` FOREIGN KEY (`book_id`) REFERENCES `books` (`book_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_borrow_reader` FOREIGN KEY (`reader_id`) REFERENCES `readers` (`reader_id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 21 CHARACTER SET = utf8 COLLATE = utf8_general_ci COMMENT = '借阅表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of borrow
-- ----------------------------
INSERT INTO `borrow` VALUES (1, 1, 1, '2026-11-01', '2026-11-20', '已还');
INSERT INTO `borrow` VALUES (2, 1, 4, '2026-12-01', NULL, '借出');
INSERT INTO `borrow` VALUES (3, 2, 11, '2026-11-05', '2026-11-18', '已还');
INSERT INTO `borrow` VALUES (4, 3, 15, '2026-11-10', NULL, '借出');
INSERT INTO `borrow` VALUES (5, 4, 21, '2026-11-12', '2026-12-02', '已还');
INSERT INTO `borrow` VALUES (6, 5, 2, '2026-11-15', NULL, '借出');
INSERT INTO `borrow` VALUES (7, 6, 24, '2026-11-16', '2026-11-30', '已还');
INSERT INTO `borrow` VALUES (8, 7, 10, '2026-11-20', NULL, '借出');
INSERT INTO `borrow` VALUES (9, 8, 25, '2026-11-22', '2026-12-05', '已还');
INSERT INTO `borrow` VALUES (10, 9, 5, '2026-11-25', NULL, '借出');
INSERT INTO `borrow` VALUES (11, 10, 28, '2026-11-28', '2026-12-08', '已还');
INSERT INTO `borrow` VALUES (12, 11, 16, '2026-12-01', NULL, '借出');
INSERT INTO `borrow` VALUES (13, 14, 80, '2026-12-05', '2027-01-05', '已还');
INSERT INTO `borrow` VALUES (14, 15, 52, '2026-12-05', '2027-01-05', '已还');
INSERT INTO `borrow` VALUES (15, 16, 40, '2026-12-05', '2027-01-05', '已还');
INSERT INTO `borrow` VALUES (16, 17, 22, '2026-12-06', NULL, '借出');
INSERT INTO `borrow` VALUES (17, 18, 32, '2026-12-06', NULL, '借出');
INSERT INTO `borrow` VALUES (18, 19, 80, '2026-12-01', NULL, '借出');
INSERT INTO `borrow` VALUES (19, 20, 52, '2026-12-04', NULL, '借出');
INSERT INTO `borrow` VALUES (20, 21, 74, '2026-12-05', NULL, '借出');

-- ----------------------------
-- Table structure for readers
-- ----------------------------
DROP TABLE IF EXISTS `readers`;
CREATE TABLE `readers`  (
  `reader_id` int(11) NOT NULL AUTO_INCREMENT COMMENT '读者编号',
  `reader_name` varchar(30) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL COMMENT '姓名',
  `gender` char(2) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT '男' COMMENT '性别',
  `phone` varchar(20) CHARACTER SET utf8 COLLATE utf8_general_ci NULL DEFAULT NULL COMMENT '联系电话',
  `email` varchar(50) CHARACTER SET utf8 COLLATE utf8_general_ci NULL DEFAULT NULL COMMENT '邮箱',
  `register_date` date NOT NULL COMMENT '注册日期',
  PRIMARY KEY (`reader_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 33 CHARACTER SET = utf8 COLLATE = utf8_general_ci COMMENT = '读者表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of readers
-- ----------------------------
INSERT INTO `readers` VALUES (1, '张伟', '男', '13800000001', 'zhangwei@qq.com', '2025-09-01');
INSERT INTO `readers` VALUES (2, '王芳', '女', '13800000002', 'wangfang@qq.com', '2025-09-03');
INSERT INTO `readers` VALUES (3, '李强', '男', '13800000003', 'liqiang@163.com', '2025-09-05');
INSERT INTO `readers` VALUES (4, '刘洋', '女', '13800000004', 'liuyang@163.com', '2025-09-08');
INSERT INTO `readers` VALUES (5, '陈晨', '男', '13800000005', 'chenchen@qq.com', '2025-09-10');
INSERT INTO `readers` VALUES (6, '杨帆', '女', '13800000006', 'yangfan@126.com', '2025-09-12');
INSERT INTO `readers` VALUES (7, '赵磊', '男', '13800000007', 'zhaolei@126.com', '2025-09-15');
INSERT INTO `readers` VALUES (8, '黄敏', '女', '13800000008', 'huangmin@qq.com', '2025-09-18');
INSERT INTO `readers` VALUES (9, '周杰', '男', '13800000009', 'zhoujie@163.com', '2025-09-20');
INSERT INTO `readers` VALUES (10, '吴倩', '女', '13800000010', 'wuqian@qq.com', '2025-09-22');
INSERT INTO `readers` VALUES (11, '徐涛', '男', '13800000011', 'xutao@126.com', '2025-09-25');
INSERT INTO `readers` VALUES (12, '孙丽', '女', '13800000012', 'sunli@163.com', '2025-09-28');
INSERT INTO `readers` VALUES (13, '马超', '男', '13800000013', 'machao@qq.com', '2025-10-01');
INSERT INTO `readers` VALUES (14, '朱琳', '女', '13800000014', 'zhulin@126.com', '2025-10-05');
INSERT INTO `readers` VALUES (15, '胡军', '男', '13800000015', 'hujun@163.com', '2025-10-08');
INSERT INTO `readers` VALUES (16, '郭静', '女', '13800000016', 'guojing@qq.com', '2025-10-10');
INSERT INTO `readers` VALUES (17, '林峰', '男', '13800000017', 'linfeng@126.com', '2025-10-12');
INSERT INTO `readers` VALUES (18, '何雪', '女', '13800000018', 'hexue@163.com', '2025-10-15');
INSERT INTO `readers` VALUES (19, '高翔', '男', '13800000019', 'gaoxiang@qq.com', '2025-10-18');
INSERT INTO `readers` VALUES (20, '罗曼', '女', '13800000020', 'luoman@126.com', '2025-10-20');
INSERT INTO `readers` VALUES (21, '梁宇', '男', '13800000021', 'liangyu@163.com', '2025-10-22');
INSERT INTO `readers` VALUES (22, '宋佳', '女', '13800000022', 'songjia@qq.com', '2025-10-25');
INSERT INTO `readers` VALUES (23, '唐磊', '男', '13800000023', 'tanglei@126.com', '2025-10-28');
INSERT INTO `readers` VALUES (24, '许婷', '女', '13800000024', 'xuting@163.com', '2025-11-01');
INSERT INTO `readers` VALUES (25, '冯浩', '男', '13800000025', 'fenghao@qq.com', '2025-11-03');
INSERT INTO `readers` VALUES (26, '马明子', '男', '19600014512', 'Mamingzi@Google.com', '2026-12-05');
INSERT INTO `readers` VALUES (27, '冯举子', '男', '13896454847', 'Fengjuzi@163.com', '2026-12-05');
INSERT INTO `readers` VALUES (28, '玛丽', '女', '18869454123', 'Marry@Google.com', '2026-12-05');
INSERT INTO `readers` VALUES (29, '蓝森', '男', '19842534789', 'Lan886@163.com', '2026-12-05');
INSERT INTO `readers` VALUES (30, '柯严严', '女', '13207982523', 'KEYANYAN@qq.com', '2026-12-05');
INSERT INTO `readers` VALUES (31, '蓝雨', '女', '13286887985', '2625258596@qq.com', '2026-12-04');
INSERT INTO `readers` VALUES (32, '程大大', '男', '13279854152', '2641235652@qq.com', '2026-12-05');

-- ----------------------------
-- Table structure for users
-- ----------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users`  (
  `id` int(11) NOT NULL AUTO_INCREMENT COMMENT '用户编号',
  `username` varchar(30) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL COMMENT '登录名',
  `password` varchar(50) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL COMMENT '密码（课程作品明文存储，便于演示）',
  `create_time` datetime(0) NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '注册时间',
  `role` varchar(20) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'user',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `username`(`username`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 11 CHARACTER SET = utf8 COLLATE = utf8_general_ci COMMENT = '用户表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of users
-- ----------------------------
INSERT INTO `users` VALUES (1, 'admin', '123456', '2026-12-04 20:11:00', 'user');
INSERT INTO `users` VALUES (6, 'Cheng', '88888888', '2026-12-05 15:27:08', 'user');
INSERT INTO `users` VALUES (7, 'administrator', 'admin123@', '2026-12-05 15:43:32', 'admin');
INSERT INTO `users` VALUES (8, 'Student', '123456', '2026-12-05 16:17:22', 'user');
INSERT INTO `users` VALUES (9, 'Student2', '123456', '2026-12-05 16:18:16', 'user');
INSERT INTO `users` VALUES (10, 'adminTest', '88888888', '2026-12-05 16:36:48', 'admin');

SET FOREIGN_KEY_CHECKS = 1;
