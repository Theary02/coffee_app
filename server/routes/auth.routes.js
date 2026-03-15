const express = require("express");
const router = express.Router();
const pool = require("../db/pool");

router.post("/login", async (req, res) => {
  try {
    const { username, phone, password_hash } = req.body;

    const result = await pool.query(
      `SELECT id, username, email, phone, address, avatar_url, role, password_hash
       FROM users
       WHERE username=$1 AND phone=$2
       LIMIT 1`,
      [username.trim(), phone.trim()]
    );

    if (result.rows.length === 0) return res.status(404).json({ message: "USER_NOT_FOUND" });

    const user = result.rows[0];
    if (user.password_hash !== password_hash) return res.status(401).json({ message: "WRONG_PASSWORD" });

    delete user.password_hash;
    res.json(user);
  } catch (err) {
    console.error(err);
    res.status(500).send("Login error");
  }
});

router.post("/createusers", async (req, res) => {
  try {
    const { username, email, password_hash, phone, address, avatar_url } = req.body;
    const result = await pool.query(
      `INSERT INTO users (username,email,password_hash,phone,address,avatar_url)
       VALUES ($1,$2,$3,$4,$5,$6) RETURNING id`,
      [username, email, password_hash, phone, address, avatar_url]
    );
    res.json({ id: result.rows[0].id });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Create user failed" });
  }
});

module.exports = router;