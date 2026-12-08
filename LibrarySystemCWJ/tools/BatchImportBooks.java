import java.io.BufferedReader;
import java.io.FileInputStream;
import java.io.InputStreamReader;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

/**
 * 批量导入图书的小工具（独立运行，不依赖 Web 容器）。
 *
 * 特点：
 *   1. 读同目录下的 books.csv，一次性插进 library.books 表；
 *   2. 用 INSERT IGNORE + books 表的唯一索引 (book_name, author)，
 *      重复的书自动跳过，不报错，可以放心重复执行；
 *   3. 用 addBatch / executeBatch 批量提交，比逐条插入快得多；
 *   4. 整批放在一个事务里，出错会回滚，不会只进一半。
 *
 * 前置条件：books 表要有唯一索引（sql/upgrade-unique-books.sql 里创建）：
 *   ALTER TABLE books ADD UNIQUE KEY uk_book_name_author (book_name, author);
 *
 * CSV 格式（第一行表头，字段用英文逗号分隔，字段内不能有逗号）：
 *   book_name,author,publisher,price,stock,category,publish_date
 *
 * 运行方法（命令行，在本文件所在目录执行）：
 *   javac -encoding UTF-8 BatchImportBooks.java
 *   java -cp ".;mysql-connector-java-5.1.48-bin.jar" BatchImportBooks books.csv
 */
public class BatchImportBooks {

    /** 驱动类名：5.1.x 用 com.mysql.jdbc.Driver；8.x 用 com.mysql.cj.jdbc.Driver */
    private static final String DRIVER = "com.mysql.jdbc.Driver";

    /** 连接地址，库名 library；改成你自己的库名 */
    private static final String URL =
            "jdbc:mysql://localhost:3306/library"
            + "?useUnicode=true&characterEncoding=utf8&useSSL=false";

    private static final String USER = "root";
    private static final String PASSWORD = "root1234";

    /** 每攒够多少条提交一次 */
    private static final int BATCH_SIZE = 20;

    public static void main(String[] args) {

        String csvPath = args.length > 0 ? args[0] : "books.csv";

        Connection conn = null;
        PreparedStatement ps = null;
        BufferedReader br = null;

        int inserted = 0;   // 新增成功的条数
        int skipped = 0;    // 因重复被跳过的条数
        int badLines = 0;   // 格式不对、直接跳过的行数
        int batchCount = 0; // 当前批次里攒了几条

        try {
            Class.forName(DRIVER);
            conn = DriverManager.getConnection(URL, USER, PASSWORD);
            conn.setAutoCommit(false);   // 关掉自动提交，改成整批事务

            // INSERT IGNORE：遇到唯一键冲突时不报错，直接跳过这一条
            String sql = "INSERT IGNORE INTO books "
                    + "(book_name, author, publisher, price, stock, category, publish_date) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?)";
            ps = conn.prepareStatement(sql);

            br = new BufferedReader(new InputStreamReader(new FileInputStream(csvPath), "UTF-8"));

            String line;
            int lineNo = 0;

            while ((line = br.readLine()) != null) {
                lineNo++;

                // 跳过表头和空行
                if (lineNo == 1 && line.startsWith("book_name")) {
                    continue;
                }
                if (line.trim().length() == 0) {
                    continue;
                }

                String[] f = line.split(",");
                if (f.length < 7) {
                    System.out.println("[跳过] 第 " + lineNo + " 行字段不足：" + line);
                    badLines++;
                    continue;
                }

                try {
                    ps.setString(1, f[0].trim());
                    ps.setString(2, f[1].trim());
                    ps.setString(3, f[2].trim());
                    ps.setDouble(4, Double.parseDouble(f[3].trim()));
                    ps.setInt(5, Integer.parseInt(f[4].trim()));
                    ps.setString(6, f[5].trim());
                    ps.setString(7, f[6].trim());
                    ps.addBatch();
                    batchCount++;
                } catch (NumberFormatException e) {
                    System.out.println("[跳过] 第 " + lineNo + " 行数字格式不对：" + line);
                    badLines++;
                    continue;
                }

                // 攒够一批就执行
                if (batchCount >= BATCH_SIZE) {
                    int[] r = ps.executeBatch();
                    conn.commit();
                    ps.clearBatch();
                    for (int i = 0; i < r.length; i++) {
                        // 1 = 新增成功；0 = 唯一键冲突被 IGNORE 跳过；-2 = 驱动未告知影响行数
                        if (r[i] == 0) {
                            skipped++;
                        } else {
                            inserted++;
                        }
                    }
                    System.out.println("已处理：" + inserted + " 条新增，" + skipped + " 条重复跳过 …");
                    batchCount = 0;
                }
            }

            // 处理最后不足一批的部分
            if (batchCount > 0) {
                int[] r = ps.executeBatch();
                conn.commit();
                ps.clearBatch();
                for (int i = 0; i < r.length; i++) {
                    if (r[i] == 0) {
                        skipped++;
                    } else {
                        inserted++;
                    }
                }
            }

            System.out.println("--------------------------------");
            System.out.println("导入完成：新增 " + inserted + " 条，重复跳过 " + skipped + " 条，格式错误 " + badLines + " 行");
            System.out.println("当前图书总数：" + countBooks(conn) + " 本");

        } catch (Exception e) {
            System.out.println("导入失败：" + e.getMessage());
            e.printStackTrace();
            if (conn != null) {
                try {
                    conn.rollback();   // 出错整批回滚
                    System.out.println("已回滚，数据库没有留下半截数据");
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
        } finally {
            close(br);
            close(ps);
            if (conn != null) {
                try {
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
    }

    /** 查一下当前 books 表有多少条，用于结果核对 */
    private static int countBooks(Connection conn) {
        Statement st = null;
        ResultSet rs = null;
        try {
            st = conn.createStatement();
            rs = st.executeQuery("SELECT COUNT(*) FROM books");
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try {
                if (rs != null) {
                    rs.close();
                }
                if (st != null) {
                    st.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        return -1;
    }

    private static void close(AutoCloseable c) {
        if (c != null) {
            try {
                c.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
}
