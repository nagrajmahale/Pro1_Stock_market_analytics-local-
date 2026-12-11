-- =====================================================
-- File: sql/ddl/02_create_trigger.sql
-- Purpose: Automatically update updated_at in dim_company
-- =====================================================

USE stock_market;

DROP TRIGGER IF EXISTS trg_dim_company_updated_at;

DELIMITER //

CREATE TRIGGER trg_dim_company_updated_at
BEFORE UPDATE ON dim_company
FOR EACH ROW
BEGIN
    SET NEW.updated_at = NOW();
END //

DELIMITER ;