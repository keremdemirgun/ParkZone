import { Router } from "express";
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';

const router = Router();

router.post("/register", (req, res) => {
  // res.json({ message: "Stub route" });
  const {username, password, email, firstName, lastName, plate} = req.body;
  
  const hashedPassword = bcrypt.hashSync(password, 8);
  

});

router.post("/login", (req, res) => {
  const { username, password } = req.body;

  if (!username || !password) {
    return res.status(400).json({
      message: "Kullanıcı adı ve şifre zorunludur!"
    });
  }

  else if (username === "kerem" && password === "1234") {

    return res.status(200).json({
      message: "Giriş başarılı!",
      token: jwt.sign({ username }, "secret", { expiresIn: "1h" })
    });

  }



});

export default router;
