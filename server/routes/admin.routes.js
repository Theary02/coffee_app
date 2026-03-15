// server/routes/admin.routes.js
const express = require("express");
const router = express.Router();
const pool = require("../db/pool"); // your PostgreSQL pool

// ================= Orders =================

// GET all orders with items
router.get("/orders", async (req, res) => {
  try {
    const result = await pool.query(`
      SELECT o.id AS order_id, o.user_id, o.order_type, o.total_amount, o.paymentmethod, o.status,
             oi.drink_id, d.name AS drink_name, oi.size, oi.quantity, oi.sweetness, oi.ice, oi.price
      FROM orders o
      LEFT JOIN order_items oi ON o.id = oi.order_id
      LEFT JOIN drinks d ON oi.drink_id = d.id
      ORDER BY o.id DESC
    `);
    res.json(result.rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});

// PUT update order status
// PUT /orders/:id to update status
router.put("/orders/:id", async (req, res) => {
  const { id } = req.params;
  const { status } = req.body;

  if (!status) return res.status(400).json({ error: "Missing status" });

  try {
    const result = await pool.query(
      "UPDATE orders SET status=$1 WHERE id=$2 RETURNING *",
      [status, id]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: "Order not found" });
    }

    res.json(result.rows[0]);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});

// DELETE order
router.delete("/orders/:id", async (req, res) => {
  const orderId = req.params.id;
  try {
    await pool.query("DELETE FROM order_items WHERE order_id=$1", [orderId]);
    await pool.query("DELETE FROM orders WHERE id=$1", [orderId]);
    res.json({ success: true });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});

// ================= Users =================

// GET all users
router.get("/users", async (req, res) => {
  try {
    const result = await pool.query(`
      SELECT id, username, email, phone, address, avatar_url, balance, role
      FROM users ORDER BY id ASC
    `);
    res.json(result.rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});

// PUT update user
router.put("/users/:id", async (req, res) => {
  const userId = req.params.id;
  const fields = req.body;
  const keys = Object.keys(fields);
  const values = Object.values(fields);

  if (keys.length === 0) return res.status(400).json({ message: "Nothing to update" });

  const setClause = keys.map((k, i) => `${k}=$${i+1}`).join(", ");

  try {
    const result = await pool.query(
      `UPDATE users SET ${setClause} WHERE id=$${keys.length+1} RETURNING *`,
      [...values, userId]
    );
    if (result.rows.length === 0) return res.status(404).json({ message: "User not found" });
    res.json({ success: true, user: result.rows[0] });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});

// DELETE user
router.delete("/users/:id", async (req, res) => {
  const userId = req.params.id;
  try {
    await pool.query("DELETE FROM users WHERE id=$1", [userId]);
    res.json({ success: true });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});

// ================= Drinks =================

// GET all drinks with categories
router.get("/drinks", async (req, res) => {
  try {
    const result = await pool.query(`
      SELECT d.*, c.name AS category_name
      FROM drinks d
      LEFT JOIN categories c ON d.category_id=c.id
      ORDER BY d.id ASC
    `);
    res.json(result.rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});

// POST add drink
router.post("/drinks", async (req, res) => {
  const { name, description, image, price_s, price_m, price_l, rating, category_id } = req.body;
  try {
    const result = await pool.query(`
      INSERT INTO drinks (name, description, image, price_s, price_m, price_l, rating, category_id)
      VALUES ($1,$2,$3,$4,$5,$6,$7,$8) RETURNING *
    `, [name, description, image, price_s, price_m, price_l, rating, category_id]);
    res.status(201).json(result.rows[0]);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});

// PUT update drink
router.put("/drinks/:id", async (req, res) => {
  const id = req.params.id;
  const { name, description, image, price_s, price_m, price_l, rating, category_id } = req.body;
  try {
    const result = await pool.query(`
      UPDATE drinks SET name=$1, description=$2, image=$3, price_s=$4, price_m=$5, price_l=$6, rating=$7, category_id=$8
      WHERE id=$9 RETURNING *
    `, [name, description, image, price_s, price_m, price_l, rating, category_id, id]);
    res.json(result.rows[0]);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});

// DELETE drink
router.delete("/drinks/:id", async (req, res) => {
  const id = req.params.id;
  try {
    await pool.query("DELETE FROM drinks WHERE id=$1", [id]);
    res.json({ success: true });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});

// ================= Categories =================

// GET all categories
router.get("/categories", async (req, res) => {
  try {
    const result = await pool.query("SELECT * FROM categories ORDER BY id ASC");
    res.json(result.rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});

// POST add category
router.post("/categories", async (req, res) => {
  const { name } = req.body;
  try {
    const result = await pool.query("INSERT INTO categories(name) VALUES($1) RETURNING *", [name]);
    res.json(result.rows[0]);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});

// PUT update category
router.put("/categories/:id", async (req, res) => {
  const id = req.params.id;
  const { name } = req.body;
  try {
    const result = await pool.query("UPDATE categories SET name=$1 WHERE id=$2 RETURNING *", [name, id]);
    res.json(result.rows[0]);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});

// DELETE category
router.delete("/categories/:id", async (req, res) => {
  const id = req.params.id;
  try {
    await pool.query("DELETE FROM categories WHERE id=$1", [id]);
    res.json({ success: true });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});

// REPORTS SUMMARY
router.get("/reports/summary", async (req, res) => {
  try {
    const result = await pool.query(`
      SELECT 
        COUNT(*) AS total_orders,
        COALESCE(SUM(total_amount),0) AS total_revenue,
        (SELECT COUNT(*) FROM users) AS total_users,
        COALESCE(SUM(oi.quantity),0) AS drinks_sold
      FROM orders o
      LEFT JOIN order_items oi ON o.id = oi.order_id
    `);
    res.json(result.rows[0]);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});

// DAILY SALES
router.get("/reports/daily-sales", async (req, res) => {
  try {
    const result = await pool.query(`
      SELECT DATE(created_at) AS day,
             SUM(total_amount) AS sales
      FROM orders
      GROUP BY day
      ORDER BY day DESC
    `);
    res.json(result.rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});

// TOP DRINKS
router.get("/reports/top-drinks", async (req, res) => {
  try {
    const result = await pool.query(`
      SELECT d.name, SUM(oi.quantity) AS total_sold
      FROM order_items oi
      JOIN drinks d ON oi.drink_id = d.id
      GROUP BY d.name
      ORDER BY total_sold DESC
      LIMIT 10
    `);
    res.json(result.rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;