-- MIS6050 Database Systems Project
-- Hospital Patient Medication Schema (3NF)
-- Create tables in dependency order so foreign keys resolve correctly.

CREATE DATABASE IF NOT EXISTS wellmeadows_db;
USE wellmeadows_db;

-- ============================================================
-- ward: one ward has many beds
-- ============================================================
CREATE TABLE ward (
    WardNo   VARCHAR(20)  NOT NULL,
    WardName VARCHAR(100) NOT NULL,
    CONSTRAINT PK_WARD PRIMARY KEY (WardNo)
);

-- ============================================================
-- bed: each bed belongs to one ward
-- ============================================================
CREATE TABLE bed (
    BedNo  VARCHAR(20) NOT NULL,
    WardNo VARCHAR(20) NOT NULL,
    CONSTRAINT PK_BED PRIMARY KEY (BedNo),
    CONSTRAINT FK_BED_WARD FOREIGN KEY (WardNo)
        REFERENCES ward (WardNo)
);

-- ============================================================
-- drug: medication catalogue
-- ============================================================
CREATE TABLE drug (
    DrugNo          INT          NOT NULL,
    DrugName        VARCHAR(100) NOT NULL,
    Description     VARCHAR(255) NOT NULL,
    Dosage          VARCHAR(50)  NOT NULL,
    QuantityInStock INT          NOT NULL DEFAULT 0,
    CONSTRAINT PK_DRUG PRIMARY KEY (DrugNo),
    CONSTRAINT CK_DRUG_STOCK CHECK (QuantityInStock >= 0)
);

-- ============================================================
-- patient: assigned to one ward and one bed
-- ============================================================
CREATE TABLE patient (
    PatientNo   VARCHAR(20)  NOT NULL,
    PatientName VARCHAR(100) NOT NULL,
    WardNo      VARCHAR(20)  NOT NULL,
    BedNo       VARCHAR(20)  NOT NULL,
    CONSTRAINT PK_PATIENT PRIMARY KEY (PatientNo),
    CONSTRAINT FK_PATIENT_WARD FOREIGN KEY (WardNo)
        REFERENCES ward (WardNo),
    CONSTRAINT FK_PATIENT_BED FOREIGN KEY (BedNo)
        REFERENCES bed (BedNo)
);

-- ============================================================
-- prescription: links a patient to a prescribed drug
-- ============================================================
CREATE TABLE prescription (
    PrescriptionID INT          NOT NULL AUTO_INCREMENT,
    PatientNo      VARCHAR(20)  NOT NULL,
    DrugNo         INT          NOT NULL,
    Method         VARCHAR(50)  NOT NULL,
    UnitsPerDay    INT          NOT NULL,
    StartDate      DATE         NOT NULL,
    FinishDate     DATE         NULL,
    CONSTRAINT PK_PRESCRIPTION PRIMARY KEY (PrescriptionID),
    CONSTRAINT FK_PRESCRIPTION_PATIENT FOREIGN KEY (PatientNo)
        REFERENCES patient (PatientNo),
    CONSTRAINT FK_PRESCRIPTION_DRUG FOREIGN KEY (DrugNo)
        REFERENCES drug (DrugNo),
    CONSTRAINT CK_PRESCRIPTION_DATES CHECK (
        FinishDate IS NULL OR FinishDate >= StartDate
    ),
    CONSTRAINT CK_PRESCRIPTION_UNITS CHECK (UnitsPerDay > 0)
);

-- Load sample data with: SOURCE populate.sql;
