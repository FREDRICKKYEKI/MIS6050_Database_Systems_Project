// MIS6050 Database Systems Project
// Part 6.1: MongoDB find / lookup queries
// Run in mongosh / Atlas against database: wellmeadows_db
// Collections (singular): patient, prescription, drug, bed, ward
//
// Atlas patient shape (nested):
//   { patientNo, patientName, bedNo, ward: { wardNo, wardName }, prescriptions: [...] }
// Drug docs need reorderLevel for query 3 — run the setup block once if missing.

// ============================================================
// SETUP (run once): add reorderLevel to drug docs
// ============================================================
// db.drug.updateOne({ drugNo: 10223 }, { $set: { reorderLevel: 100 } });
// db.drug.updateOne({ drugNo: 10334 }, { $set: { reorderLevel: 90 } });
// db.drug.updateOne({ drugNo: 10401 }, { $set: { reorderLevel: 80 } });
// db.drug.updateOne({ drugNo: 10455 }, { $set: { reorderLevel: 70 } });
// db.drug.updateOne({ drugNo: 10512 }, { $set: { reorderLevel: 120 } });
// db.drug.updateOne({ drugNo: 10620 }, { $set: { reorderLevel: 80 } });
// db.drug.updateOne({ drugNo: 10708 }, { $set: { reorderLevel: 100 } });
// db.drug.updateOne({ drugNo: 10833 }, { $set: { reorderLevel: 60 } });
// db.drug.updateOne({ drugNo: 10940 }, { $set: { reorderLevel: 70 } });
// db.drug.updateOne({ drugNo: 11015 }, { $set: { reorderLevel: 80 } });
// db.drug.updateOne({ drugNo: 11122 }, { $set: { reorderLevel: 50 } });
// db.drug.updateOne({ drugNo: 11250 }, { $set: { reorderLevel: 50 } });

// ============================================================
// 1. Find patients in a specified ward
//    Example: Ward11 (Orthopaedic)
//    NOTE: wardNo lives under ward.wardNo (not top-level)
// ============================================================
db.patient.find({ "ward.wardNo": "Ward11" }).toArray();


// ============================================================
// 2. Find patients receiving a specific medication
//    Example: Morphine (drugNo = 10223)
//    Uses embedded prescriptions on patient documents
// ============================================================
db.patient.aggregate([
  { $match: { "prescriptions.drug.drugNo": 10223 } },
  { $unwind: "$prescriptions" },
  { $match: { "prescriptions.drug.drugNo": 10223 } },
  {
    $project: {
      _id: 0,
      patientNo: 1,
      patientName: 1,
      wardNo: "$ward.wardNo",
      bedNo: 1,
      drugNo: "$prescriptions.drug.drugNo",
      drugName: "$prescriptions.drug.drugName",
      method: "$prescriptions.method",
      unitsPerDay: "$prescriptions.unitsPerDay",
      startDate: "$prescriptions.startDate",
      finishDate: "$prescriptions.finishDate"
    }
  },
  { $sort: { patientName: 1, startDate: 1 } }
]).toArray();



// ============================================================
// 3. Find medications below reorder level
//    Requires reorderLevel on each drug document (see SETUP)
// ============================================================
db.drug.find({
  $expr: { $lt: ["$quantityInStock", "$reorderLevel"] }
}).toArray();


// ============================================================
// 4. Find prescriptions issued within a date range
//    Example: 2013-01-01 to 2025-12-31 (inclusive, by startDate)
//    Uses the separate prescription collection
// ============================================================
db.prescription.find({
  startDate: {
    $gte: "2013-01-01",
    $lte: "2025-12-31"
  }
}).sort({ startDate: 1 }).toArray();

// ============================================================
// 5. Find patients occupying a specific bed
//    Example: bed B4
// ============================================================
db.patient.find({ bedNo: "B4" }).toArray();
