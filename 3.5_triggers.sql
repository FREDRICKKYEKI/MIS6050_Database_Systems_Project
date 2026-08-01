-- MIS6050 Database Systems Project
-- Triggers: run after create_tables.sql
-- BEFORE UPDATE on drug — validate pharmaceutical inventory quantities

USE wellmeadows_db;

DROP TRIGGER IF EXISTS trg_drug_stock_before_update;

DELIMITER //

-- Rejects UPDATE when QuantityInStock would become negative
-- or exceed a realistic hospital pharmacy ceiling (10,000 units).
CREATE TRIGGER trg_drug_stock_before_update
BEFORE UPDATE ON drug
FOR EACH ROW
BEGIN
    IF NEW.QuantityInStock < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid stock: QuantityInStock cannot be negative';
    END IF;

    IF NEW.QuantityInStock > 10000 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid stock: QuantityInStock exceeds realistic maximum (10000)';
    END IF;
END //

DELIMITER ;

-- Example (fails — negative):
-- UPDATE drug SET QuantityInStock = -5 WHERE DrugNo = 10223;
--
-- Example (fails — unrealistic):
-- UPDATE drug SET QuantityInStock = 50000 WHERE DrugNo = 10223;
--
-- Example (succeeds):
-- UPDATE drug SET QuantityInStock = 250 WHERE DrugNo = 10223;
