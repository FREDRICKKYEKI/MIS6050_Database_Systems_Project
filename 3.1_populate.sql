-- MIS6050 Database Systems Project
-- Hospital Patient Medication Schema
-- Sample data: run after create_tables.sql

USE wellmeadows_db;

-- Clear existing rows (safe re-run); DELETE avoids MySQL #1701 on TRUNCATE + FKs
SET FOREIGN_KEY_CHECKS = 0;
DELETE FROM prescription;
DELETE FROM patient;
DELETE FROM bed;
DELETE FROM drug;
DELETE FROM ward;
SET FOREIGN_KEY_CHECKS = 1;

ALTER TABLE prescription AUTO_INCREMENT = 1;

-- ============================================================
-- wards
-- ============================================================
INSERT INTO ward (WardNo, WardName) VALUES
    ('Ward11', 'Orthopaedic'),
    ('Ward12', 'Cardiology'),
    ('Ward14', 'General Medicine'),
    ('Ward15', 'Paediatrics'),
    ('Ward18', 'Surgical');

-- ============================================================
-- beds (each belongs to one ward)
-- ============================================================
INSERT INTO bed (BedNo, WardNo) VALUES
    -- Orthopaedic
    ('B1',  'Ward11'),
    ('B2',  'Ward11'),
    ('B3',  'Ward11'),
    ('B4',  'Ward11'),
    ('B5',  'Ward11'),
    -- Cardiology
    ('C1',  'Ward12'),
    ('C2',  'Ward12'),
    ('C3',  'Ward12'),
    ('C4',  'Ward12'),
    -- General Medicine
    ('G1',  'Ward14'),
    ('G2',  'Ward14'),
    ('G3',  'Ward14'),
    ('G4',  'Ward14'),
    ('G5',  'Ward14'),
    -- Paediatrics
    ('P1',  'Ward15'),
    ('P2',  'Ward15'),
    ('P3',  'Ward15'),
    -- Surgical
    ('S1',  'Ward18'),
    ('S2',  'Ward18'),
    ('S3',  'Ward18'),
    ('S4',  'Ward18');

-- ============================================================
-- drugs
-- ============================================================
INSERT INTO drug (DrugNo, DrugName, Description, Dosage, QuantityInStock) VALUES
    (10223, 'Morphine',        'Pain Killer',              '10mg/ml',     120),
    (10334, 'Tetracycline',    'Antibiotic',              '0.5mg/ml',    85),
    (10401, 'Amoxicillin',     'Antibiotic',              '250mg',       200),
    (10455, 'Ibuprofen',       'Anti-inflammatory',        '400mg',       150),
    (10512, 'Paracetamol',     'Analgesic / Antipyretic',  '500mg',       300),
    (10620, 'Aspirin',         'Antiplatelet',             '75mg',        180),
    (10708, 'Metformin',       'Antidiabetic',            '500mg',       95),
    (10833, 'Lisinopril',      'ACE Inhibitor',            '10mg',        110),
    (10940, 'Omeprazole',      'Proton Pump Inhibitor',    '20mg',        140),
    (11015, 'Salbutamol',      'Bronchodilator',           '100mcg',      75),
    (11122, 'Warfarin',        'Anticoagulant',           '5mg',         60),
    (11250, 'Insulin Glargine','Long-acting Insulin',      '100units/ml', 40);

-- ============================================================
-- patients
-- ============================================================
INSERT INTO patient (PatientNo, PatientName, WardNo, BedNo) VALUES
    -- From the original medication form
    ('P10034', 'Robert MacDonald',   'Ward11', 'B4'),
    -- Orthopaedic
    ('P10041', 'Amina Otieno',       'Ward11', 'B1'),
    ('P10052', 'James Chen',         'Ward11', 'B2'),
    ('P10063', 'Grace Mwangi',       'Ward11', 'B5'),
    -- Cardiology
    ('P11012', 'David Okello',       'Ward12', 'C1'),
    ('P11028', 'Sarah Patel',        'Ward12', 'C3'),
    ('P11035', 'Michael Brown',      'Ward12', 'C4'),
    -- General Medicine
    ('P12007', 'Helen Kariuki',      'Ward14', 'G1'),
    ('P12019', 'Peter Njoroge',      'Ward14', 'G3'),
    ('P12044', 'Fatima Hassan',      'Ward14', 'G5'),
    -- Paediatrics
    ('P13002', 'Leo Wambua',         'Ward15', 'P1'),
    ('P13011', 'Maya Singh',         'Ward15', 'P2'),
    -- Surgical
    ('P14008', 'Thomas Ochieng',     'Ward18', 'S1'),
    ('P14021', 'Claire Dubois',      'Ward18', 'S3');

-- ============================================================
-- prescriptions
-- FinishDate NULL = ongoing course
-- ============================================================
INSERT INTO prescription (PatientNo, DrugNo, Method, UnitsPerDay, StartDate, FinishDate) VALUES
    -- Robert MacDonald (original form data)
    ('P10034', 10223, 'Oral',      50, '2013-03-24', '2014-04-24'),
    ('P10034', 10334, 'IV',        10, '2013-03-24', '2013-04-17'),
    ('P10034', 10223, 'Oral',      10, '2014-04-25', '2015-05-02'),

    -- Amina Otieno — post hip replacement pain management
    ('P10041', 10223, 'IV',         4, '2025-11-02', '2025-11-08'),
    ('P10041', 10455, 'Oral',       3, '2025-11-08', '2025-11-22'),
    ('P10041', 10512, 'Oral',       4, '2025-11-02', NULL),

    -- James Chen — fracture, antibiotic cover
    ('P10052', 10401, 'Oral',       3, '2025-12-01', '2025-12-14'),
    ('P10052', 10512, 'Oral',       4, '2025-12-01', '2025-12-10'),

    -- Grace Mwangi — knee surgery recovery
    ('P10063', 10223, 'Oral',       6, '2026-01-10', '2026-01-17'),
    ('P10063', 10455, 'Oral',       2, '2026-01-17', NULL),

    -- David Okello — cardiac care
    ('P11012', 10620, 'Oral',       1, '2025-10-15', NULL),
    ('P11012', 10833, 'Oral',       1, '2025-10-15', NULL),
    ('P11012', 11122, 'Oral',       1, '2025-10-20', '2026-01-20'),

    -- Sarah Patel — hypertension / reflux
    ('P11028', 10833, 'Oral',       1, '2025-09-01', NULL),
    ('P11028', 10940, 'Oral',       1, '2025-09-01', NULL),

    -- Michael Brown — post MI, anticoagulation
    ('P11035', 10620, 'Oral',       1, '2026-02-01', NULL),
    ('P11035', 11122, 'Oral',       1, '2026-02-01', NULL),
    ('P11035', 10940, 'Oral',       1, '2026-02-03', '2026-03-03'),

    -- Helen Kariuki — type 2 diabetes
    ('P12007', 10708, 'Oral',       2, '2025-08-12', NULL),
    ('P12007', 10940, 'Oral',       1, '2025-08-12', NULL),

    -- Peter Njoroge — pneumonia
    ('P12019', 10401, 'Oral',       3, '2026-03-05', '2026-03-19'),
    ('P12019', 10512, 'Oral',       4, '2026-03-05', '2026-03-12'),
    ('P12019', 11015, 'Inhaled',    4, '2026-03-05', '2026-03-15'),

    -- Fatima Hassan — gastric ulcer + pain
    ('P12044', 10940, 'Oral',       1, '2026-01-20', NULL),
    ('P12044', 10512, 'Oral',       3, '2026-01-20', '2026-01-27'),

    -- Leo Wambua (paediatric) — ear infection
    ('P13002', 10401, 'Oral',       2, '2026-04-01', '2026-04-10'),
    ('P13002', 10512, 'Oral',       3, '2026-04-01', '2026-04-05'),

    -- Maya Singh (paediatric) — asthma flare
    ('P13011', 11015, 'Inhaled',    6, '2026-05-10', '2026-05-17'),
    ('P13011', 10512, 'Oral',       3, '2026-05-10', '2026-05-14'),

    -- Thomas Ochieng — post-op surgical
    ('P14008', 10223, 'IV',         8, '2026-06-01', '2026-06-04'),
    ('P14008', 10334, 'IV',        12, '2026-06-01', '2026-06-08'),
    ('P14008', 10455, 'Oral',       3, '2026-06-04', '2026-06-18'),

    -- Claire Dubois — appendectomy recovery + insulin
    ('P14021', 10401, 'IV',         4, '2026-06-12', '2026-06-19'),
    ('P14021', 10512, 'Oral',       4, '2026-06-12', '2026-06-16'),
    ('P14021', 11250, 'Subcut',     1, '2026-06-12', NULL);
