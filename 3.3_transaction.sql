-- MIS6050 Database Systems Project
-- Transaction: record a new prescription and reduce stock
-- Requires: create_tables.sql, populate.sql, functions.sql (CheckMedicationStock)

USE wellmeadows_db;

DROP PROCEDURE IF EXISTS RecordNewPrescription;

DELIMITER //

CREATE PROCEDURE RecordNewPrescription(
    IN p_PatientNo   VARCHAR(20),
    IN p_DrugNo      INT,
    IN p_Method      VARCHAR(50),
    IN p_UnitsPerDay INT,
    IN p_StartDate   DATE,
    IN p_FinishDate  DATE
)
BEGIN
    DECLARE v_stock INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- Verify medication availability using CheckMedicationStock()
    SET v_stock = CheckMedicationStock(p_DrugNo);

    IF v_stock IS NULL OR v_stock < p_UnitsPerDay THEN
        -- Insufficient (or missing) stock: undo everything
        ROLLBACK;
        SELECT 'Transaction rolled back: insufficient or missing stock' AS Result,
               v_stock AS StockAvailable,
               p_UnitsPerDay AS UnitsRequested;
    ELSE
        -- Record the prescription
        INSERT INTO prescription (
            PatientNo, DrugNo, Method, UnitsPerDay, StartDate, FinishDate
        ) VALUES (
            p_PatientNo, p_DrugNo, p_Method, p_UnitsPerDay, p_StartDate, p_FinishDate
        );

        -- Reduce stock by the units issued for the day
        UPDATE drug
           SET QuantityInStock = QuantityInStock - p_UnitsPerDay
         WHERE DrugNo = p_DrugNo;

        COMMIT;
        SELECT 'Prescription recorded successfully' AS Result,
               CheckMedicationStock(p_DrugNo) AS StockRemaining;
    END IF;
END //

DELIMITER ;

-- Example (success — Morphine stock 120, issue 10):
-- CALL RecordNewPrescription('P10034', 10223, 'Oral', 10, '2026-08-01', '2026-08-08');
--
-- Example (rollback — request more than available):
-- CALL RecordNewPrescription('P10034', 11250, 'Subcut', 100, '2026-08-01', '2026-08-08');
