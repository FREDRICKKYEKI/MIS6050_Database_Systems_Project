// MIS6050 Database Systems Project
// Part 6.2: MongoDB aggregation pipelines
// Run in mongosh / Atlas against database: wellmeadows_db
// Collections: patients, prescriptions, drugs, beds, wards

// ============================================================
// 1. Calculate medication usage by ward
//    Groups prescriptions by ward and sums unitsPerDay
// ============================================================
db.prescriptions.aggregate([
  {
    $lookup: {
      from: "patients",
      localField: "patientNo",
      foreignField: "patientNo",
      as: "patient"
    }
  },
  { $unwind: "$patient" },
  {
    $lookup: {
      from: "wards",
      localField: "patient.wardNo",
      foreignField: "wardNo",
      as: "ward"
    }
  },
  { $unwind: "$ward" },
  {
    $lookup: {
      from: "drugs",
      localField: "drugNo",
      foreignField: "drugNo",
      as: "drug"
    }
  },
  { $unwind: "$drug" },
  {
    $group: {
      _id: {
        wardNo: "$patient.wardNo",
        wardName: "$ward.wardName",
        drugNo: "$drugNo",
        drugName: "$drug.drugName"
      },
      prescriptionCount: { $sum: 1 },
      totalUnitsPerDay: { $sum: "$unitsPerDay" }
    }
  },
  {
    $group: {
      _id: {
        wardNo: "$_id.wardNo",
        wardName: "$_id.wardName"
      },
      totalPrescriptions: { $sum: "$prescriptionCount" },
      totalUnitsPerDay: { $sum: "$totalUnitsPerDay" },
      medications: {
        $push: {
          drugNo: "$_id.drugNo",
          drugName: "$_id.drugName",
          prescriptionCount: "$prescriptionCount",
          unitsPerDay: "$totalUnitsPerDay"
        }
      }
    }
  },
  {
    $project: {
      _id: 0,
      wardNo: "$_id.wardNo",
      wardName: "$_id.wardName",
      totalPrescriptions: 1,
      totalUnitsPerDay: 1,
      medications: 1
    }
  },
  { $sort: { wardNo: 1 } }
]);

// ============================================================
// 2. Determine the most prescribed drugs
// ============================================================
db.prescriptions.aggregate([
  {
    $group: {
      _id: "$drugNo",
      timesPrescribed: { $sum: 1 },
      totalUnitsPerDay: { $sum: "$unitsPerDay" }
    }
  },
  {
    $lookup: {
      from: "drugs",
      localField: "_id",
      foreignField: "drugNo",
      as: "drug"
    }
  },
  { $unwind: "$drug" },
  {
    $project: {
      _id: 0,
      drugNo: "$_id",
      drugName: "$drug.drugName",
      description: "$drug.description",
      timesPrescribed: 1,
      totalUnitsPerDay: 1
    }
  },
  { $sort: { timesPrescribed: -1, drugName: 1 } }
]);

// ============================================================
// 3. Calculate inventory valuation
//    Per-drug value = quantityInStock × unitCost; then grand total
// ============================================================
db.drugs.aggregate([
  {
    $project: {
      _id: 0,
      drugNo: 1,
      drugName: 1,
      quantityInStock: 1,
      unitCost: 1,
      stockValue: {
        $multiply: ["$quantityInStock", "$unitCost"]
      }
    }
  },
  {
    $group: {
      _id: null,
      drugs: {
        $push: {
          drugNo: "$drugNo",
          drugName: "$drugName",
          quantityInStock: "$quantityInStock",
          unitCost: "$unitCost",
          stockValue: "$stockValue"
        }
      },
      totalInventoryValue: { $sum: "$stockValue" }
    }
  },
  {
    $project: {
      _id: 0,
      drugs: 1,
      totalInventoryValue: 1
    }
  }
]);

// ============================================================
// 4. Determine average prescriptions per patient
// ============================================================
db.prescriptions.aggregate([
  {
    $group: {
      _id: "$patientNo",
      prescriptionCount: { $sum: 1 }
    }
  },
  {
    $group: {
      _id: null,
      patientsWithPrescriptions: { $sum: 1 },
      totalPrescriptions: { $sum: "$prescriptionCount" },
      avgPrescriptionsPerPatient: { $avg: "$prescriptionCount" }
    }
  },
  {
    $project: {
      _id: 0,
      patientsWithPrescriptions: 1,
      totalPrescriptions: 1,
      avgPrescriptionsPerPatient: {
        $round: ["$avgPrescriptionsPerPatient", 2]
      }
    }
  }
]);
