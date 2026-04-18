const express = require('express');
const router = express.Router();
const { createUser } = require("../controllers/userController");

router.post("/register", creatUser);

module.exports = router;
