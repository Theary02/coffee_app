const express = require("express");
const router = express.Router();
const pool = require("../db/pool");
const multer = require("multer");
const path = require("path");
const fs = require("fs");

// ================= MULTER SETUP FOR AVATARS =================
const avatarStorage = multer.diskStorage({
  destination: (req, file, cb) => {
    const uploadDir = path.join(__dirname, "../uploads/avatars");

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

const uploadAvatar = multer({ storage: avatarStorage });

// ================= GET USER PROFILE =================
router.get("/:id", async (req, res) => {
  const userId = parseInt(req.params.id, 10);

  try {
    if (!userId || isNaN(userId)) {
      return res.status(400).json({ error: "Invalid user ID" });
    }

    const result = await pool.query(
      `SELECT id, username, email, phone, address, avatar_url, role, balance 
       FROM users WHERE id = $1`,
      [userId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: "User not found" });
    }

    const user = result.rows[0];

    // Sanitize all fields
    const response = {
      id: user.id || 0,
      username: user.username || "User",
      email: user.email || "",
      phone: user.phone || "",
      address: user.address || "",
      avatar_url: user.avatar_url || "",
      role: user.role || "USER",
      balance: user.balance || 0,
    };

    console.log("User profile response:", response);
    res.status(200).json(response);
  } catch (err) {
    console.error("Get user error:", err);
    res.status(500).json({ error: "Failed to fetch user" });
  }
});

// ================= UPLOAD AVATAR =================
router.post("/:id/avatar", uploadAvatar.single("avatar"), async (req, res) => {
  const userId = parseInt(req.params.id, 10);

  if (!userId || isNaN(userId)) {
    return res.status(400).json({ error: "Invalid user ID" });
  }

  if (!req.file) {
    return res.status(400).json({ error: "No file uploaded" });
  }

  try {
    // Save relative path
    const avatarPath = `/uploads/avatars/${req.file.filename}`;

    console.log(`Uploading avatar for user ${userId}: ${avatarPath}`);

    // Update database
    const result = await pool.query(
      "UPDATE users SET avatar_url = $1 WHERE id = $2 RETURNING id, avatar_url",
      [avatarPath, userId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: "User not found" });
    }

    const updatedAvatar = result.rows[0].avatar_url || "";
    console.log(`Avatar saved: ${updatedAvatar}`);

    res.status(200).json({
      success: true,
      avatar_url: updatedAvatar,
    });
  } catch (err) {
    console.error("Avatar upload error:", err);
    res.status(500).json({ error: "Failed to upload avatar", details: err.message });
  }
});

// ================= UPDATE USER PROFILE =================
router.put("/:id", async (req, res) => {
  const userId = parseInt(req.params.id, 10);
  const { username, phone, address, avatar_url } = req.body;

  if (!userId || isNaN(userId)) {
    return res.status(400).json({ error: "Invalid user ID" });
  }

  try {
    // Sanitize inputs
    const sanitizedUsername = username || "";
    const sanitizedPhone = phone || "";
    const sanitizedAddress = address || "";
    const sanitizedAvatarUrl = avatar_url || "";

    console.log(`Updating user ${userId}:`, {
      username: sanitizedUsername,
      phone: sanitizedPhone,
      address: sanitizedAddress,
      avatar_url: sanitizedAvatarUrl,
    });

    const result = await pool.query(
      `UPDATE users 
       SET username = $1, phone = $2, address = $3, avatar_url = $4 
       WHERE id = $5 
       RETURNING id, username, phone, address, avatar_url, role, email, balance`,
      [sanitizedUsername, sanitizedPhone, sanitizedAddress, sanitizedAvatarUrl, userId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: "User not found" });
    }

    const updatedUser = result.rows[0];
    
    const response = {
      success: true,
      user: {
        id: updatedUser.id || 0,
        username: updatedUser.username || "",
        email: updatedUser.email || "",
        phone: updatedUser.phone || "",
        address: updatedUser.address || "",
        avatar_url: updatedUser.avatar_url || "",
        role: updatedUser.role || "USER",
        balance: updatedUser.balance || 0,
      },
    };

    console.log(`User ${userId} updated successfully:`, response);
    res.status(200).json(response);
  } catch (err) {
    console.error("Update user error:", err);
    res.status(500).json({ error: "Failed to update user", details: err.message });
  }
});

// ================= GET USER BALANCE =================
router.get("/:id/balance", async (req, res) => {
  const userId = parseInt(req.params.id, 10);

  if (!userId || isNaN(userId)) {
    return res.status(400).json({ error: "Invalid user ID" });
  }

  try {
    const result = await pool.query(
      "SELECT COALESCE(balance, 0) as balance FROM users WHERE id = $1",
      [userId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: "User not found" });
    }

    res.status(200).json({ balance: result.rows[0].balance || 0 });
  } catch (err) {
    console.error("Fetch balance error:", err);
    res.status(500).json({ error: "Failed to fetch balance", details: err.message });
  }
});

// ================= TOP-UP BALANCE =================
router.post("/:id/topup", async (req, res) => {
  const userId = parseInt(req.params.id, 10);
  const { amount } = req.body;

  if (!userId || isNaN(userId)) {
    return res.status(400).json({ error: "Invalid user ID" });
  }

  if (!amount || amount <= 0) {
    return res.status(400).json({ error: "Invalid amount" });
  }

  try {
    const result = await pool.query(
      "UPDATE users SET balance = COALESCE(balance, 0) + $1 WHERE id = $2 RETURNING balance",
      [amount, userId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: "User not found" });
    }

    res.status(200).json({ balance: result.rows[0].balance || 0 });
  } catch (err) {
    console.error("Top-up error:", err);
    res.status(500).json({ error: "Failed to top-up balance", details: err.message });
  }
});

// ================= DEDUCT BALANCE =================
router.post("/:id/deduct", async (req, res) => {
  const userId = parseInt(req.params.id, 10);
  const { amount } = req.body;

  if (!userId || isNaN(userId)) {
    return res.status(400).json({ error: "Invalid user ID" });
  }

  if (!amount || amount <= 0) {
    return res.status(400).json({ error: "Invalid amount" });
  }

  try {
    const result = await pool.query(
      "UPDATE users SET balance = COALESCE(balance, 0) - $1 WHERE id = $2 RETURNING balance",
      [amount, userId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: "User not found" });
    }

    res.status(200).json({
      success: true,
      balance: result.rows[0].balance || 0,
    });
  } catch (err) {
    console.error("Deduct error:", err);
    res.status(500).json({ error: "Failed to deduct balance", details: err.message });
  }
});

// ================= GET ALL USERS (ADMIN) =================
router.get("/", async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT id, username, email, phone, address, avatar_url, role, balance 
       FROM users ORDER BY id DESC`
    );

    // Sanitize all user records
    const sanitizedUsers = result.rows.map((user) => ({
      id: user.id || 0,
      username: user.username || "User",
      email: user.email || "",
      phone: user.phone || "",
      address: user.address || "",
      avatar_url: user.avatar_url || "",
      role: user.role || "USER",
      balance: user.balance || 0,
    }));

    res.status(200).json(sanitizedUsers);
  } catch (err) {
    console.error("Fetch users error:", err);
    res.status(500).json({ error: "Failed to fetch users", details: err.message });
  }
});

// ================= UPDATE USER INFO (ADMIN) =================
router.put("/:id", async (req, res) => {
  const userId = parseInt(req.params.id, 10);
  const { username, phone, address, email, role } = req.body;

  if (!userId || isNaN(userId)) {
    return res.status(400).json({ error: "Invalid user ID" });
  }

  try {
    const result = await pool.query(
      `UPDATE users 
       SET username = COALESCE($1, username), 
           phone = COALESCE($2, phone), 
           address = COALESCE($3, address),
           email = COALESCE($4, email),
           role = COALESCE($5, role)
       WHERE id = $6 
       RETURNING id, username, email, phone, address, avatar_url, role, balance`,
      [username, phone, address, email, role, userId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: "User not found" });
    }

    const updatedUser = result.rows[0];
    
    const response = {
      id: updatedUser.id || 0,
      username: updatedUser.username || "",
      email: updatedUser.email || "",
      phone: updatedUser.phone || "",
      address: updatedUser.address || "",
      avatar_url: updatedUser.avatar_url || "",
      role: updatedUser.role || "USER",
      balance: updatedUser.balance || 0,
    };

    res.status(200).json(response);
  } catch (err) {
    console.error("Update user info error:", err);
    res.status(500).json({ error: "Failed to update user", details: err.message });
  }
});

// ================= DELETE USER =================
router.delete("/:id", async (req, res) => {
  const userId = parseInt(req.params.id, 10);

  if (!userId || isNaN(userId)) {
    return res.status(400).json({ error: "Invalid user ID" });
  }

  try {
    const result = await pool.query("DELETE FROM users WHERE id = $1 RETURNING id", [userId]);

    if (result.rows.length === 0) {
      return res.status(404).json({ error: "User not found" });
    }

    res.status(200).json({ success: true, message: "User deleted" });
  } catch (err) {
    console.error("Delete user error:", err);
    res.status(500).json({ error: "Failed to delete user", details: err.message });
  }
});

module.exports = router;
