const express = require("express");
const router = express.Router();
const pool = require("../db/pool");

router.get("/admin/reports/summary", async (req,res)=>{

  const orders = await pool.query(
    `SELECT COUNT(*) FROM orders`
  );

  const revenue = await pool.query(`
      SELECT COALESCE(SUM(total_amount),0) revenue
      FROM orders WHERE status='COMPLETED'
  `);

  const users = await pool.query(
    `SELECT COUNT(*) FROM users`
  );

  // ⭐ ADD THIS
  const drinksSold = await pool.query(`
      SELECT COALESCE(SUM(quantity),0) drinks_sold
      FROM order_items
  `);

  res.json({
    total_orders: Number(orders.rows[0].count),
    total_revenue: Number(revenue.rows[0].revenue),
    total_users: Number(users.rows[0].count),
    drinks_sold: Number(drinksSold.rows[0].drinks_sold)
  });
});
router.get("/admin/reports/daily-sales", async (req, res) => {
  try {
    const result = await pool.query(`
      SELECT 
        DATE(created_at) as date,
        COUNT(*) as orders
      FROM orders
      GROUP BY DATE(created_at)
      ORDER BY DATE(created_at)
    `);

    res.json(result.rows);

  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Server error" });
  }
});

module.exports = router;