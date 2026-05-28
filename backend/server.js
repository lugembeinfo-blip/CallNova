import express from "express";
import cors from "cors";
import dotenv from "dotenv";
import pkg from "@prisma/client";
import bcrypt from "bcryptjs";
import jwt from "jsonwebtoken";

dotenv.config();

const { PrismaClient } = pkg;
const prisma = new PrismaClient();
const app = express();

const PORT = process.env.PORT || 3000;
const JWT_SECRET = process.env.JWT_SECRET || 'CallNova@Secure#2026!API';

app.use(cors());
app.use(express.json());

// --- Routes: Health ---
app.get("/api/health", (req, res) => {
  res.json({ status: "ok", timestamp: new Date().toISOString() });
});

// --- Routes: Auth ---
app.post("/api/auth/register", async (req, res) => {
  try {
    const { email, password, displayName } = req.body;
    if (!email || !password) return res.status(400).json({ error: "Required fields missing" });

    const hashedPassword = await bcrypt.hash(password, 10);
    const user = await prisma.user.create({
      data: { email, password: hashedPassword, displayName },
    });
    res.status(201).json(user);
  } catch (error) {
    res.status(400).json({ error: "User already exists or registration failed" });
  }
});

app.post("/api/auth/login", async (req, res) => {
  try {
    const { email, password } = req.body;
    const user = await prisma.user.findUnique({ where: { email } });

    if (!user || !(await bcrypt.compare(password, user.password))) {
      return res.status(401).json({ error: "Invalid credentials" });
    }

    const token = jwt.sign({ userId: user.id }, JWT_SECRET, { expiresIn: '7d' });
    res.json({ success: true, token, user: { id: user.id, email: user.email, name: user.displayName } });
  } catch (error) {
    res.status(500).json({ error: "Internal server error" });
  }
});

// --- Routes: Lookup & Spam ---
app.get("/api/lookup/:phoneNumber", async (req, res) => {
  try {
    const { phoneNumber } = req.params;
    let numberRecord = await prisma.phoneNumber.findUnique({
      where: { phoneNumber },
      include: { business: true }
    });

    if (!numberRecord) {
      // In production, you might call a 3rd party API here. For MVP, return "Unknown"
      return res.json({
        phoneNumber,
        displayName: "Unknown Caller",
        category: "General",
        spamScore: 0,
        isSpam: false,
        reportCount: 0
      });
    }
    res.json(numberRecord);
  } catch (error) {
    res.status(500).json({ error: "Lookup failed" });
  }
});

app.post("/api/report-spam", async (req, res) => {
  try {
    const { phoneNumber, reason, displayName, category } = req.body;

    const numberRecord = await prisma.phoneNumber.upsert({
      where: { phoneNumber },
      update: {
        reportCount: { increment: 1 },
        spamScore: { increment: 10 },
      },
      create: {
        phoneNumber,
        displayName: displayName || "Reported Spam",
        category: category || "General Spam",
        reportCount: 1,
        spamScore: 20,
        isSpam: false
      }
    });

    if (numberRecord.spamScore >= 50 && !numberRecord.isSpam) {
      await prisma.phoneNumber.update({
        where: { id: numberRecord.id },
        data: { isSpam: true }
      });
    }

    await prisma.spamReport.create({
      data: {
        reason: reason || "Flagged as spam",
        phoneNumberId: numberRecord.id
      }
    });

    res.status(201).json({ message: "Reported successfully", data: numberRecord });
  } catch (error) {
    res.status(500).json({ error: "Reporting failed" });
  }
});

app.get("/api/spam-list", async (req, res) => {
  try {
    const spamList = await prisma.phoneNumber.findMany({
      where: { isSpam: true },
      orderBy: { updatedAt: "desc" },
      take: 50
    });
    res.json(spamList);
  } catch (error) {
    res.status(500).json({ error: "Failed to fetch spam list" });
  }
});

app.listen(PORT, "0.0.0.0", () => {
  console.log(`CallNova Backend running on port ${PORT}`);
});
