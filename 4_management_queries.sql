-- MIS6050 Database Systems Project
-- Part 4: Management Queries (four selected questions)
-- Run after create_tables.sql and populate.sql

USE wellmeadows_db;

-- ============================================================
-- 1. List all admitted patients and their assigned ward
-- ============================================================
SELECT
    p.PatientNo,
    p.PatientName,
    p.BedNo,
    w.WardNo,
    w.WardName
FROM patient p
JOIN ward w ON p.WardNo = w.WardNo
ORDER BY w.WardNo, p.PatientName;

-- ============================================================
-- 2. List patients receiving a specific medication
--    Example: Morphine (DrugNo = 10223)
-- ============================================================
SELECT
    p.PatientNo,
    p.PatientName,
    d.DrugNo,
    d.DrugName,
    pr.Method,
    pr.UnitsPerDay,
    pr.StartDate,
    pr.FinishDate
FROM prescription pr
JOIN patient p ON pr.PatientNo = p.PatientNo
JOIN drug d ON pr.DrugNo = d.DrugNo
WHERE d.DrugName = 'Morphine'
ORDER BY p.PatientName, pr.StartDate;

-- ============================================================
-- 3. Identify the most prescribed medications
-- ============================================================
SELECT
    d.DrugNo,
    d.DrugName,
    COUNT(*) AS TimesPrescribed
FROM prescription pr
JOIN drug d ON pr.DrugNo = d.DrugNo
GROUP BY d.DrugNo, d.DrugName
ORDER BY TimesPrescribed DESC, d.DrugName;

-- ============================================================
-- 4. Identify patients receiving multiple medications
-- ============================================================
SELECT
    p.PatientNo,
    p.PatientName,
    COUNT(DISTINCT pr.DrugNo) AS MedicationCount
FROM patient p
JOIN prescription pr ON p.PatientNo = pr.PatientNo
GROUP BY p.PatientNo, p.PatientName
HAVING COUNT(DISTINCT pr.DrugNo) > 1
ORDER BY MedicationCount DESC, p.PatientName;
