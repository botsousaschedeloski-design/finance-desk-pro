import { pgTable, serial, text, timestamp, jsonb, index } from "drizzle-orm/pg-core";
import { createInsertSchema } from "drizzle-zod";
import { z } from "zod/v4";

export const messages = pgTable("messages", {
  id:              serial("id").primaryKey(),
  conversationId:  text("conversation_id").notNull(),
  role:            text("role").notNull(), // "user" | "assistant"
  content:         text("content").notNull(),
  tokens:          jsonb("tokens"), // { prompt: number, completion: number, total: number }
  createdAt:       timestamp("created_at", { withTimezone: true }).defaultNow().notNull(),
}, (table) => ({
  idxConvo: index("idx_conversation_id").on(table.conversationId),
  idxCreated: index("idx_created_at").on(table.createdAt),
}));

export const insertMessageSchema = createInsertSchema(messages).omit({
  id: true,
  createdAt: true,
});

export type Message = typeof messages.$inferSelect;
export type InsertMessage = z.infer<typeof insertMessageSchema>;