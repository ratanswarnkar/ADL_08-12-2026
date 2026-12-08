import jwt from "jsonwebtoken";
import dotenv from "dotenv";

dotenv.config();

const JWT_SECRET = process.env.JWT_SECRET || "YOUR_SECRET_KEY_CHANGE_THIS";

export const generateToken = (user) => {
  return jwt.sign(
    {
      id: user.id,
      phone: user.phone,
      email: user.email
    },
    JWT_SECRET,
    { expiresIn: "7d" } // token valid for 7 days
  );
};



export const verifyToken = (req, res, next) => {
  const authHeader = req.headers["authorization"];
  const token = authHeader && authHeader.split(" ")[1];

  if (!token) return res.status(403).json({ error:403,message: "Token missing" });

  jwt.verify(token, process.env.JWT_SECRET, (err, user) => {
    if (err) return res.status(403).json({ error:403,message: "Invalid token" });
    req.user = user;
    next();
  });
};

