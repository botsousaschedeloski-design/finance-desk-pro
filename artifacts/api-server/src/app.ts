import express from "express";
import cors from "cors";
import { json } from "body-parser";
import { logger } from "./lib/logger.js";
import operationsRouter from "./routes/operations.js";
import openaiRouter from "./routes/openai.js";
import { healthzRouter } from "./routes/healthz.js";

const app = express();

// Middleware
app.use(cors({
  origin: process.env.FRONTEND_URL || "*",
  credentials: true,
}));
app.use(json({ limit: "10mb" }));
app.use(logger);

// Request logging
app.use((req, _res, next) => {
  logger.debug({ method: req.method, url: req.url, ip: req.ip });
  next();
});

// API Routes
app.use("/api/healthz", healthzRouter);
app.use("/api/operations", operationsRouter);
app.use("/api/openai", openaiRouter);

// Serve static files in production
if (process.env.NODE_ENV === "production") {
  const path = require("path");
  app.use(express.static(path.join(process.cwd(), "dist/public")));
  app.get("*", (_req, res) => {
    res.sendFile(path.join(process.cwd(), "dist/public/index.html"));
  });
}

// Error handler
app.use((err: Error, _req: express.Request, res: express.Response, _next: express.NextFunction) => {
  logger.error({ error: err.message, stack: err.stack });
  res.status(500).json({ error: "Internal server error" });
});

const PORT = process.env.PORT || 8080;
app.listen(PORT, () => {
  logger.info(`🚀 API Server listening on port ${PORT}`);
});