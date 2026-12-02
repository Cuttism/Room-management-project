package dal;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * Database Context for SQL Server connection backed by HikariCP connection pooling.
 */
public class DBContext {
    private static final Logger LOGGER = Logger.getLogger(DBContext.class.getName());

    private static final String SERVER_NAME = System.getenv("DB_SERVER") != null ? System.getenv("DB_SERVER") : "localhost";
    private static final String PORT_NUMBER = System.getenv("DB_PORT") != null ? System.getenv("DB_PORT") : "1433";
    private static final String DATABASE_NAME = System.getenv("DB_NAME") != null ? System.getenv("DB_NAME") : "QuanlyNhatro";
    private static final String USERNAME = System.getenv("DB_USER") != null ? System.getenv("DB_USER") : "sa";
    private static final String PASSWORD = System.getenv("DB_PASSWORD") != null ? System.getenv("DB_PASSWORD") : "123456";

    private static volatile HikariDataSource dataSource;

    static {
        try {
            Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        } catch (ClassNotFoundException e) {
            LOGGER.log(Level.SEVERE, "SQL Server JDBC Driver not found!", e);
        }
        Runtime.getRuntime().addShutdownHook(new Thread(DBContext::shutdown, "db-pool-shutdown"));
    }

    private static String buildJdbcUrl() {
        return String.format(
                "jdbc:sqlserver://%s:%s;databaseName=%s;encrypt=true;trustServerCertificate=true;loginTimeout=3;characterEncoding=UTF-8",
                SERVER_NAME, PORT_NUMBER, DATABASE_NAME
        );
    }

    private static HikariDataSource getOrInitDataSource() {
        if (dataSource == null || dataSource.isClosed()) {
            synchronized (DBContext.class) {
                if (dataSource == null || dataSource.isClosed()) {
                    HikariConfig config = new HikariConfig();
                    config.setJdbcUrl(buildJdbcUrl());
                    config.setUsername(USERNAME);
                    config.setPassword(PASSWORD);
                    config.setDriverClassName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
                    config.setPoolName("QuanlyNhatroPool");
                    config.setMaximumPoolSize(10);
                    config.setMinimumIdle(2);
                    config.setConnectionTimeout(5000);
                    config.setIdleTimeout(300000);
                    config.setMaxLifetime(1800000);
                    config.setConnectionTestQuery("SELECT 1");
                    dataSource = new HikariDataSource(config);
                }
            }
        }
        return dataSource;
    }

    public static Connection getConnection() throws SQLException {
        try {
            return getOrInitDataSource().getConnection();
        } catch (Exception e) {
            LOGGER.log(Level.WARNING, "HikariCP unavailable, falling back to direct DriverManager connection", e);
            DriverManager.setLoginTimeout(3);
            return DriverManager.getConnection(buildJdbcUrl(), USERNAME, PASSWORD);
        }
    }

    public static void closeConnection(Connection connection) {
        if (connection != null) {
            try {
                if (!connection.isClosed()) {
                    connection.close();
                }
            } catch (SQLException e) {
                LOGGER.log(Level.WARNING, "Failed to close database connection", e);
            }
        }
    }

    public static void shutdown() {
        HikariDataSource ds = dataSource;
        if (ds != null && !ds.isClosed()) {
            ds.close();
        }
    }
}
