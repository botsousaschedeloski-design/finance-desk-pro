import { pgTable, serial, text, timestamp, jsonb } from "drizzle-orm/pg-core";
import { createInsertSchema } from "drizzle-zod";
import { z } from "zod/v4";

export const operations = pgTable("operations", {
  id:        serial("id").primaryKey(),
  userId:    text("user_id").notNull(),
  type:      text("type").notNull(),
  data:      jsonb("data").notNull(),
  createdAt: timestamp("created_at", { withTimezone: true }).defaultNow().notNull(),
});

export const insertOperationSchema = createInsertSchema(operations).omit({
  id: true,
  createdAt: true,
});

export type Operation = typeof operations.$inferSelect;
export type InsertOperation = z.infer<typeof insertOperationSchema>;