const express = require("express");
const cors = require("cors");
const path = require("path");

const app = express();

// routes
const authRoutes = require("./routes/auth.routes");
const userRoutes = require("./routes/user.routes");
const orderRoutes = require("./routes/order.routes");
const drinkRoutes = require("./routes/drink.route");
const adminRoutes = require("./routes/admin.routes");

// middleware
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

app.use("/", authRoutes);
app.use("/users", userRoutes);
app.use("/orders", orderRoutes);
app.use("/drinks", drinkRoutes);
app.use("/admin", adminRoutes);

app.get("/test", (req,res)=>{
  res.send("SERVER OK");
});

app.listen(3000, () =>
  console.log("✅ Server running on port 3000")
);