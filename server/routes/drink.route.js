const express = require("express");
const router = express.Router();
const pool = require("../db/pool");
const multer = require("multer");
const path = require("path");
const fs = require("fs");

// ================= MULTER SETUP =================
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    const uploadDir = path.join(__dirname, "../uploads");

    if (!fs.existsSync(uploadDir)) {
      fs.mkdirSync(uploadDir, { recursive: true });
    }

    cb(null, uploadDir);
  },

  filename: (req, file, cb) => {
    const uniqueName = Date.now() + "_" + file.originalname;
    cb(null, uniqueName);
  },
});

const upload = multer({ storage });

router.get("/", async (req, res) => {
  try {
    const result = await pool.query(`
      SELECT 
        d.id,
        d.name,
        d.description,
        d.image,
        d.price_s,
        d.price_m,
        d.price_l,
        d.rating,
        d.category_id,
        c.name AS category_name
      FROM drinks d
      LEFT JOIN categories c
      ON d.category_id = c.id
      ORDER BY d.id DESC
    `);

    res.json(result.rows);
  } catch (err) {
    console.error(err);
    res.status(500).send("Error fetching drinks");
  }
});
// ================= UPDATE DRINK =================
router.put("/:id", upload.single("image"), async (req, res) => {
  try {
    console.log("BODY:", req.body);
    console.log("FILE:", req.file);

   let imagePath = req.file
    ? `/uploads/${req.file.filename}`
    : req.body.image; 

    const result = await pool.query(
      `UPDATE drinks
       SET name=$1,
           description=$2,
           image=$3,
           price_s=$4,
           price_m=$5,
           price_l=$6,
           rating=$7,
           category_id=$8
       WHERE id=$9
       RETURNING *`,
      [
        req.body.name,
        req.body.description,
        imagePath,
        parseFloat(req.body.price_s) || 0,
        parseFloat(req.body.price_m) || 0,
        parseFloat(req.body.price_l) || 0,
        parseFloat(req.body.rating) || 0,
        parseInt(req.body.category_id) || null,
        parseInt(req.params.id),
      ]
    );

    if (result.rowCount === 0) {
      return res.status(404).json({ error: "Drink not found" });
    }

    res.json({
      success: true,
      drink: result.rows[0],
    });

  } catch (err) {
    console.error("UPDATE ERROR:", err);
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;