-- MIS6050 Database Systems Project
-- Stored procedure: Prescribe medication
-- Uses the RecordNewPrescription transaction (transaction.sql)
-- Requires: create_tables.sql, populate.sql, functions.sql, transaction.sql

USE wellmeadows_db;

DROP PROCEDURE IF EXISTS PrescribeMedication;

DELIMITER //

CREATE PROCEDURE PrescribeMedication(
    IN p_PatientNo   VARCHAR(20),
    IN p_DrugNo      INT,
    IN p_Method      VARCHAR(50),
    IN p_UnitsPerDay INT,
    IN p_StartDate   DATE,
    IN p_FinishDate  DATE
)
BEGIN
    -- Delegate to the prescription transaction:
    -- checks stock, inserts prescription, reduces drug stock (or rolls back)
    CALL RecordNewPrescription(
        p_PatientNo,
        p_DrugNo,
        p_Method,
        p_UnitsPerDay,
        p_StartDate,
        p_FinishDate
    );
END //

DELIMITER ;

-- Example (success — Morphine stock 120, issue 10):
-- CALL PrescribeMedication('P10034', 10223, 'Oral', 10, '2026-08-01', '2026-08-08');
--
-- Example (rollback — request more than available):
-- CALL PrescribeMedication('P10034', 11250, 'Subcut', 100, '2026-08-01', '2026-08-08');
