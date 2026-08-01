-- MIS6050 Database Systems Project
-- Stored functions: run after create_tables.sql and populate.sql

USE wellmeadows_db;

DROP FUNCTION IF EXISTS CheckMedicationStock;

DELIMITER //

-- Returns the quantity in stock for the given medication (DrugNo).
-- Returns NULL if the Medication ID does not exist.
CREATE FUNCTION CheckMedicationStock(p_MedicationID INT)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_qty INT;

    SELECT QuantityInStock
      INTO v_qty
      FROM drug
     WHERE DrugNo = p_MedicationID;

    RETURN v_qty;
END //

DELIMITER ;

-- Example:
-- SELECT CheckMedicationStock(10223) AS StockQty;
