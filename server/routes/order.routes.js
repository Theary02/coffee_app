// const express = require("express");
// const router = express.Router();
// const pool = require("../db/pool");

// router.post("/", async (req, res) => {
//   const { user_id, order_type, arrival_time, total_amount, payment_method, items } = req.body;

//   try {
//     // Insert order
//     const orderResult = await pool.query(
//       `INSERT INTO orders (user_id, order_type, arrival_time, total_amount, paymentmethod, status)
//        VALUES ($1, $2, $3, $4, $5, 'PENDING') RETURNING id`,
//       [user_id, order_type, arrival_time, total_amount, payment_method]
//     );

//     const orderId = orderResult.rows[0].id;

//     // Insert order items
//     for (let item of items) {
//       await pool.query(
//         `INSERT INTO order_items (order_id, drink_id, size, quantity, sweetness, ice, notes, price)
//          VALUES ($1, $2, $3, $4, $5, $6, $7, $8)`,
//         [
//           orderId,
//           item.drink_id,
//           item.size,
//           item.quantity,
//           item.sweetness,
//           item.ice,
//           item.notes || "",
//           item.price
//         ]
//       );
//     }

//     res.status(201).json({ orderId });
//   } catch (err) {
//     console.error(err);
//     res.status(500).json({ error: "Failed to save order" });
//   }
// });
// // Get all orders for a user
// router.get("/", async (req, res) => {
//   const userId = parseInt(req.query.user_id, 10);
//   if (!userId) return res.status(400).send("user_id required");

//   try {
//     const result = await pool.query(`
//       SELECT o.id AS order_id, o.user_id, o.order_type, o.arrival_time,
//              o.total_amount, o.paymentmethod, o.status,
//              json_agg(json_build_object(
//                'drink_id', d.id, 
//                'drink_name', d.name,
//                'size', oi.size,
//                'quantity', oi.quantity,
//                'sweetness', oi.sweetness,
//                'ice', oi.ice,
//                'price', oi.price
//              )) AS items
//       FROM orders o
//       JOIN order_items oi ON o.id = oi.order_id
//       JOIN drinks d ON oi.drink_id = d.id
//       WHERE o.user_id=$1
//       GROUP BY o.id
//       ORDER BY o.id DESC
//     `, [userId]);

//     res.json(result.rows);
//   } catch (err) {
//     console.error(err);
//     res.status(500).send("Error fetching orders");
//   }
// });
// // Example backend route in Node.js
// router.get("/pending-count", async (req, res) => {
//   const result = await pool.query(
//     "SELECT COUNT(*) FROM orders WHERE status='PENDING'"
//   );
//   res.json({ pending: result.rows[0].count });
// });
// router.get("/", async (req, res) => {
//   const { receipt } = req.query;

//   if (!receipt) {
//     return res.status(400).json({ error: "Missing receipt number" });
//   }

//   try {
//     const result = await pool.query(
//       "SELECT * FROM orders WHERE receipt_number=$1",
//       [receipt]
//     );

//     if (result.rows.length === 0) {
//       return res.status(404).json({ error: "Order not found" });
//     }

//     res.json(result.rows[0]); // return single order object
//   } catch (err) {
//     console.error(err);
//     res.status(500).json({ error: err.message });
//   }
// });
// router.get("/", async (req, res) => {
//   const { user_id, receipt } = req.query;
//   if (!user_id || !receipt) return res.status(400).json({ error: "Missing parameters" });

//   try {
//     const result = await pool.query(
//       "SELECT * FROM orders WHERE user_id=$1 AND receipt_number=$2",
//       [user_id, receipt]
//     );
//     if (result.rows.length === 0) return res.status(404).json({ error: "Order not found" });
//     res.json(result.rows[0]);
//   } catch (err) {
//     res.status(500).json({ error: err.message });
//   }
// });


// module.exports = router;

const express = require("express");
const router = express.Router();
const pool = require("../db/pool");

// ================= CREATE ORDER =================
router.post("/", async (req, res) => {
  const { user_id, order_type, arrival_time, total_amount, payment_method, items, receipt_number } = req.body;

  try {
    const orderResult = await pool.query(
      `INSERT INTO orders (user_id, order_type, arrival_time, total_amount, paymentmethod, status, receipt_number)
       VALUES ($1, $2, $3, $4, $5, 'PENDING', $6) RETURNING id`,
      [user_id, order_type, arrival_time, total_amount, payment_method, receipt_number]
    );

    const orderId = orderResult.rows[0].id;

    for (let item of items) {
      await pool.query(
        `INSERT INTO order_items (order_id, drink_id, size, quantity, sweetness, ice, notes, price)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8)`,
        [orderId, item.drink_id, item.size, item.quantity, item.sweetness, item.ice, item.notes || "", item.price]
      );
    }

    res.status(201).json({ orderId, receipt_number });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Failed to save order" });
  }
});

// ================= GET ORDERS BY USER ID =================
router.get("/user/:user_id", async (req, res) => {
  const userId = parseInt(req.params.user_id, 10);
  if (!userId) return res.status(400).json({ error: "user_id required" });

  try {
    const result = await pool.query(
      `SELECT o.id AS order_id, o.user_id, o.order_type, o.arrival_time,
              o.total_amount, o.paymentmethod, o.status, o.receipt_number,
              json_agg(json_build_object(
                'drink_id', d.id, 
                'drink_name', d.name,
                'size', oi.size,
                'quantity', oi.quantity,
                'sweetness', oi.sweetness,
                'ice', oi.ice,
                'price', oi.price,
                'notes', oi.notes
              )) AS items
       FROM orders o
       JOIN order_items oi ON o.id = oi.order_id
       JOIN drinks d ON oi.drink_id = d.id
       WHERE o.user_id=$1
       GROUP BY o.id
       ORDER BY o.id DESC`,
      [userId]
    );

    res.json(result.rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Error fetching orders" });
  }
});

// ================= GET ALL ORDERS (ADMIN) =================
router.get("/admin/all", async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT o.id AS order_id, o.user_id, o.order_type, o.arrival_time,
              o.total_amount, o.paymentmethod, o.status, o.receipt_number,
              json_agg(json_build_object(
                'drink_id', d.id, 
                'drink_name', d.name,
                'size', oi.size,
                'quantity', oi.quantity,
                'sweetness', oi.sweetness,
                'ice', oi.ice,
                'price', oi.price
              )) AS items
       FROM orders o
       JOIN order_items oi ON o.id = oi.order_id
       JOIN drinks d ON oi.drink_id = d.id
       GROUP BY o.id
       ORDER BY o.id DESC`
    );

    res.json(result.rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Error fetching orders" });
  }
});

// ================= GET PENDING COUNT =================
router.get("/admin/pending-count", async (req, res) => {
  try {
    const result = await pool.query(
      "SELECT COUNT(*) as count FROM orders WHERE status='PENDING'"
    );
    res.json({ pending: parseInt(result.rows[0].count) });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Error fetching pending count" });
  }
});

// ================= GET ORDER BY RECEIPT =================
router.get("/receipt/:receipt_number", async (req, res) => {
  const { receipt_number } = req.params;

  try {
    const result = await pool.query(
      `SELECT o.id AS order_id, o.user_id, o.order_type, o.arrival_time,
              o.total_amount, o.paymentmethod, o.status, o.receipt_number,
              json_agg(json_build_object(
                'drink_id', d.id, 
                'drink_name', d.name,
                'size', oi.size,
                'quantity', oi.quantity,
                'sweetness', oi.sweetness,
                'ice', oi.ice,
                'price', oi.price
              )) AS items
       FROM orders o
       JOIN order_items oi ON o.id = oi.order_id
       JOIN drinks d ON oi.drink_id = d.id
       WHERE o.receipt_number=$1
       GROUP BY o.id`,
      [receipt_number]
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

// ================= UPDATE ORDER STATUS =================
router.put("/:id/status", async (req, res) => {
  const { id } = req.params;
  const { status } = req.body;

  try {
    const result = await pool.query(
      "UPDATE orders SET status=$1 WHERE id=$2 RETURNING *",
      [status, id]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: "Order not found" });
    }

    res.json({ success: true, order: result.rows[0] });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});

// ================= DELETE ORDER =================
router.delete("/:id", async (req, res) => {
  const { id } = req.params;

  try {
    await pool.query("DELETE FROM order_items WHERE order_id=$1", [id]);
    const result = await pool.query("DELETE FROM orders WHERE id=$1 RETURNING *", [id]);

    if (result.rows.length === 0) {
      return res.status(404).json({ error: "Order not found" });
    }

    res.json({ success: true, message: "Order deleted" });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;
