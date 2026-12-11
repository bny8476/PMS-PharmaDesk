SET @col_exists = (
    SELECT COUNT(*)
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'medicines'
      AND COLUMN_NAME = 'tax_percentage'
);

SET @sql = IF(
    @col_exists = 0,
    'ALTER TABLE medicines ADD COLUMN tax_percentage DECIMAL(38,2)',
    'ALTER TABLE medicines MODIFY COLUMN tax_percentage DECIMAL(38,2)'
);

PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
