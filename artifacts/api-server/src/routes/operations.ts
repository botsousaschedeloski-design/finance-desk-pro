import { Router } from "express";
import { eq, and, desc } from "drizzle-orm";
import { db, operations } from "@workspace/db";

const router = Router();

function getUserId(req: any): string {
  return (req.headers["x-user-id"] as string) ?? "";
}

// GET /api/operations - List all operations for user
router.get("/", async (req, res) => {
  try {
    const userId = getUserId(req);
    const result = await db
      .select()
      .from(operations)
      .where(eq(operations.userId, userId))
      .orderBy(desc(operations.createdAt));
    res.json(result);
  } catch (err) {
    console.error("GET /operations error:", err);
    res.status(500).json({ error: "Internal server error" });
  }
});

// POST /api/operations - Create new operation
router.post("/", async (req, res) => {
  try {
    const userId = getUserId(req);
    const { type, data } = req.body;
    if (!type || !data) {
      res.status(400).json({ error: "type and data are required" });
      return;
    }
    const [created] = await db
      .insert(operations)
      .values({ userId, type, data })
      .returning();
    res.status(201).json(created);
  } catch (err) {
    console.error("POST /operations error:", err);
    res.status(500).json({ error: "Internal server error" });
  }
});

// DELETE /api/operations/:id - Delete operation
router.delete("/:id", async (req, res) => {
  try {
    const userId = getUserId(req);
    const id = Number(req.params.id);

    // Verify ownership first
    const [op] = await db
      .select()
      .from(operations)
      .where(and(eq(operations.id, id), eq(operations.userId, userId)));

    if (!op) {
      res.status(404).json({ error: "Operation not found" });
      return;
    }

    await db.delete(operations)
      .where(and(eq(operations.id, id), eq(operations.userId, userId)));
    res.status(204).send();
  } catch (err) {
    console.error("DELETE /operations/:id error:", err);
    res.status(500).json({ error: "Internal server error" });
  }
});

export default router;