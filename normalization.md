From the medication form, the repeating medication details indicate the form is **not normalized** because one patient can have multiple medications in the same record. Below is the normalization process up to **Third Normal Form (3NF)**.

---

# 1. Unnormalized Form (UNF)

The original form stores patient information together with multiple medication records.

| Patient No | Patient Name     | Ward No | Ward Name   | Bed No | Drug No           | Drug Name                      | Description                        | Dosage                   | Method       | Units/Day | Start Date                 | Finish Date                |
| ---------- | ---------------- | ------- | ----------- | ------ | ----------------- | ------------------------------ | ---------------------------------- | ------------------------ | ------------ | --------- | -------------------------- | -------------------------- |
| P10034     | Robert MacDonald | Ward11  | Orthopaedic | B4     | 10223,10334,10223 | Morphine,Tetracycline,Morphine | Pain Killer,Antibiotic,Pain Killer | 10mg/ml,0.5mg/ml,10mg/ml | Oral,IV,Oral | 50,10,10  | 24/03/13,24/03/13,25/04/14 | 24/04/14,17/04/13,02/05/15 |

# 2. First Normal Form (1NF)

Make every field atomic (one value per cell).

### PATIENT_MEDICATION

| PatientNo(PK) | PatientName | WardNo | WardName | BedNo | DrugNo(PK) | DrugName | Description | Dosage | Method | UnitsPerDay | StartDate(PK) | FinishDate |
| --------- | ---------------- | ------ | ----------- | ----- | ------ | ------------ | ----------- | -------- | ------ | ----------- | --------- | ---------- |
| P10034 | Robert MacDonald | Ward11 | Orthopaedic | B4 | 10223 | Morphine | Pain Killer | 10mg/ml | Oral | 50 | 24/03/13 | 24/04/14 |
| P10034 | Robert MacDonald | Ward11 | Orthopaedic | B4 | 10334 | Tetracycline | Antibiotic | 0.5mg/ml | IV | 10 | 24/03/13 | 17/04/13 |
| P10034 | Robert MacDonald | Ward11 | Orthopaedic | B4 | 10223 | Morphine | Pain Killer | 10mg/ml | Oral | 10 | 25/04/14 | 02/05/15 |

Primary Key:

**(PatientNo, DrugNo, StartDate)**

---

# 3. Second Normal Form (2NF)

Remove partial dependencies.

Patient information depends only on **PatientNo**, while drug information depends only on **DrugNo**.

### PATIENT

| PatientNo (PK) | PatientName      | WardNo | BedNo |
| -------------- | ---------------- | ------ | ----- |
| P10034         | Robert MacDonald | Ward11 | B4    |

---

### DRUG

| DrugNo (PK) | DrugName     | Description | Dosage   |
| ----------- | ------------ | ----------- | -------- |
| 10223       | Morphine     | Pain Killer | 10mg/ml  |
| 10334       | Tetracycline | Antibiotic  | 0.5mg/ml |

---

### PRESCRIPTION

| PatientNo (FK) | DrugNo (FK) | Method | UnitsPerDay | StartDate | FinishDate |
| -------------- | ----------- | ------ | ----------- | --------- | ---------- |
| P10034         | 10223       | Oral   | 50          | 24/03/13  | 24/04/14   |
| P10034         | 10334       | IV     | 10          | 24/03/13  | 17/04/13   |
| P10034         | 10223       | Oral   | 10          | 25/04/14  | 02/05/15   |

Composite PK:

**(PatientNo, DrugNo, StartDate)**

---

# 4. Third Normal Form (3NF)

Remove transitive dependencies.

WardName depends on WardNo, not PatientNo.

Beds belong to wards.

Create separate tables.

---

## PATIENT

| PatientNo (PK) | PatientName      | WardNo (FK) | BedNo (FK) |
| -------------- | ---------------- | ----------- | ---------- |
| P10034         | Robert MacDonald | Ward11      | B4         |

---

## WARD

| WardNo (PK) | WardName    |
| ----------- | ----------- |
| Ward11      | Orthopaedic |

---

## BED

| BedNo (PK) | WardNo (FK) |
| ---------- | ----------- |
| B4         | Ward11      |

---

## DRUG

| DrugNo (PK) | DrugName     | Description | Dosage   |
| ----------- | ------------ | ----------- | -------- |
| 10223       | Morphine     | Pain Killer | 10mg/ml  |
| 10334       | Tetracycline | Antibiotic  | 0.5mg/ml |

---

## PRESCRIPTION

| PrescriptionID (PK) | PatientNo (FK) | DrugNo (FK) | Method | UnitsPerDay | StartDate | FinishDate |
| ------------------- | -------------- | ----------- | ------ | ----------- | --------- | ---------- |
| 1                   | P10034         | 10223       | Oral   | 50          | 24/03/13  | 24/04/14   |
| 2                   | P10034         | 10334       | IV     | 10          | 24/03/13  | 17/04/13   |
| 3                   | P10034         | 10223       | Oral   | 10          | 25/04/14  | 02/05/15   |

---

# Final 3NF Tables

1. **PATIENT** *(PatientNo, PatientName, WardNo, BedNo)*
2. **WARD** *(WardNo, WardName)*
3. **BED** *(BedNo, WardNo)*
4. **DRUG** *(DrugNo, DrugName, Description, Dosage)*
5. **PRESCRIPTION** *(PrescriptionID, PatientNo, DrugNo, Method, UnitsPerDay, StartDate, FinishDate)*

---

# 2. Entity Relationship Diagram (ERD)

## Relationships

| Relationship | Type | Description |
| ------------ | ---- | ----------- |
| WARD → BED | 1:M | One ward has many beds |
| WARD → PATIENT | 1:M | One ward has many patients |
| BED → PATIENT | 1:M | One bed is assigned to many patients over time (one at a time logically) |
| PATIENT → PRESCRIPTION | 1:M | One patient can have many prescriptions |
| DRUG → PRESCRIPTION | 1:M | One drug can appear on many prescriptions |

```mermaid
erDiagram
    WARD ||--o{ BED : "has"
    WARD ||--o{ PATIENT : "houses"
    BED ||--o{ PATIENT : "assigned to"
    PATIENT ||--o{ PRESCRIPTION : "receives"
    DRUG ||--o{ PRESCRIPTION : "prescribed in"

    WARD {
        varchar WardNo PK
        varchar WardName
    }

    BED {
        varchar BedNo PK
        varchar WardNo FK
    }

    PATIENT {
        varchar PatientNo PK
        varchar PatientName
        varchar WardNo FK
        varchar BedNo FK
    }

    DRUG {
        int DrugNo PK
        varchar DrugName
        varchar Description
        varchar Dosage
    }

    PRESCRIPTION {
        int PrescriptionID PK
        varchar PatientNo FK
        int DrugNo FK
        varchar Method
        int UnitsPerDay
        date StartDate
        date FinishDate
    }
```

```text
                 WARD
        +-------------------+
        | PK WardNo         |
        | WardName          |
        +---------+---------+
                  |
                  |1
                  |
                  |M
              +---v------+
              |   BED    |
              +----------+
              | PK BedNo |
              | FK WardNo|
              +----+-----+
                   |
                   |1
                   |
                   |M
             +-----v------+
             |  PATIENT   |
             +------------+
             | PK PatientNo
             | PatientName
             | FK WardNo
             | FK BedNo
             +-----+------+
                   |
                   |1
                   |
                   |M
            +------v-----------+
            |  PRESCRIPTION    |
            +------------------+
            | PK PrescriptionID|
            | FK PatientNo     |
            | FK DrugNo        |
            | Method           |
            | UnitsPerDay      |
            | StartDate        |
            | FinishDate       |
            +------+-----------+
                   |
                   |M
                   |
                   |1
             +-----v------+
             |   DRUG     |
             +------------+
             | PK DrugNo  |
             | DrugName   |
             | Description|
             | Dosage     |
             +------------+
```

SQL script to create these tables: `create_tables.sql`
