import express from "express";
import flash from "connect-flash";
import path from "path";
import session from "express-session";
import dotenv from "dotenv";
import expressLayouts from "express-ejs-layouts";
import loadPermissions from "./middlewares/loadPermissions.middleware.js";
import adminRoutes from "./routes/admin.routes.js";
import ecommerceRoutes from "./routes/ecommerce.routes.js";
import agencyRoutes from "./routes/agency.routes.js";
import MySQLStore from "express-mysql-session";

dotenv.config();

const app = express();

/* ================================
   BASIC APP CONFIG
================================ */
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

/* ================================
   VIEW ENGINE (EJS)
================================ */
app.set("view engine", "ejs");
app.set("views", path.join(process.cwd(), "views"));

/* ================================
   EJS LAYOUTS
================================ */
app.use(expressLayouts);

/* ================================
   DYNAMIC LAYOUT SETTING
================================ */
app.use((req, res, next) => {
  if (req.path.startsWith('/ecommerce')) {
    app.set("layout", "ecommerce/layout");
  } else if (req.path.startsWith('/agency')) {
    app.set("layout", "agency/layout");
  } else {
    app.set("layout", "admin/layout");
  }
  next();
});

/* ================================
   STATIC FILES
================================ */
app.use(
  "/admin/assets",
  express.static(path.join(process.cwd(), "public/admin/assets"))
);

app.use(
  "/uploads",
  express.static(path.join(process.cwd(), "uploads"))
);

const MySQLSessionStore = MySQLStore(session);

const sessionStore = new MySQLSessionStore({
  host: process.env.DB_HOST,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
  clearExpired: true,
  expiration: 1000 * 60 * 60 * 6
});

/* ================================
   SESSION CONFIG
================================ */

app.use(
  session({
    store: sessionStore,
    name: process.env.SESSION_NAME,
    secret: process.env.SESSION_SECRET,

    resave: false,
    saveUninitialized: false,
    rolling: true, // ✅ REQUIRED (idle-based logout)

    cookie: {
      httpOnly: true,
      secure: process.env.NODE_ENV === "production",
      sameSite: "lax",
      maxAge: 1000 * 60 * 10 // ⏳ 10 minutes inactivity
    }
  })
);

/* ================================
   GLOBAL FLASH MIDDLEWARE  ✅ REQUIRED
================================ */
app.use((req, res, next) => {
  req.toast = (type, message) => {
    req.session.flash = { type, message };
  };
  next();
});

app.use((req, res, next) => {
  res.locals.flash = req.session.flash ?? null;
  delete req.session.flash;
  next();
});

/* ===
=============================
   GLOBAL LOCALS
================================ */
app.use((req, res, next) => {
  res.locals.user = req.session.user || null;
  res.locals.activePage = "";
  res.locals.permissions = {};   // ✅ GUARANTEED DEFAULT
  next();
});

app.use(loadPermissions);

/* ================================
   ROOT (CONFIRMATION)
================================ */
app.get("/", (req, res) => {
  return res.redirect("/admin/login");
});

/* ================================
   ROUTES
================================ */
app.use("/admin", adminRoutes);
app.use("/ecommerce", ecommerceRoutes);
app.use("/agency", agencyRoutes);

/* ================================
   404 HANDLER
================================ */
app.use((req, res) => {
  res.status(404).render("admin/pages/404", {
    pageTitle: "Page Not Found"
  });
});

/* ================================
   ERROR HANDLER
================================ */
app.use((err, req, res, next) => {
  console.error("❌ ERROR:", err);
  res.status(500).render("admin/pages/500", {
    pageTitle: "Server Error"
  });
});


export default app;
