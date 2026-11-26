
-- PURPOSE: Create a centralized audit logging table

USE supplychainiq;

-- 1. Create centralized audit table

CREATE TABLE audit_logs (

    audit_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,

    -- Name of the business table being audited
    table_name VARCHAR(64) NOT NULL,

    -- Primary key of the affected record
    -- VARCHAR supports different source-table key types
    record_id VARCHAR(100) NOT NULL,

    -- Type of database operation
    operation_type ENUM('INSERT', 'UPDATE', 'DELETE') NOT NULL,

    -- Values before and after the operation
    old_values JSON NULL,
    new_values JSON NULL,

    -- Audit timestamp with microsecond precision
    changed_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),

    -- Database account that initiated the connection
    changed_by VARCHAR(288) NOT NULL,

    -- Indexes for audit history searches
    INDEX idx_audit_table_record (table_name, record_id),
    INDEX idx_audit_changed_at (changed_at),
    INDEX idx_audit_operation (operation_type),
    INDEX idx_audit_changed_by (changed_by)

) ENGINE = InnoDB;


-- 2. Verify table creation

DESCRIBE audit_logs;


-- 3. Inspect indexes

SHOW INDEX FROM audit_logs;


-- 4. Confirm table engine

SELECT
    TABLE_NAME,
    ENGINE
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'supplychainiq'
  AND TABLE_NAME = 'audit_logs';
