import { Router } from "express";
import OpenAI from "openai";

const router = Router();

const openai = new OpenAI({
  apiKey: process.env.OPENAI_API_KEY,
});

// POST /api/openai/chat - Streaming chat completion
router.post("/chat", async (req, res) => {
  try {
    const { messages, model = "gpt-4o" } = req.body;

    if (!messages || !Array.isArray(messages)) {
      res.status(400).json({ error: "messages array required" });
      return;
    }

    // Set up SSE response
    res.setHeader("Content-Type", "text/event-stream");
    res.setHeader("Cache-Control", "no-cache");
    res.setHeader("Connection", "keep-alive");

    const stream = await openai.chat.completions.create({
      model,
      messages,
      stream: true,
      temperature: 0.7,
      max_tokens: 2000,
    });

    for await (const chunk of stream) {
      const content = chunk.choices[0]?.delta?.content || "";
      if (content) {
        res.write(`data: ${JSON.stringify({ content })}\n\n`);
      }
    }

    res.write("data: [DONE]\n\n");
    res.end();
  } catch (err: any) {
    console.error("OpenAI chat error:", err);
    if (!res.headersSent) {
      res.status(500).json({ error: "OpenAI API error" });
    } else {
      res.end();
    }
  }
});

// POST /api/openai/complete - Non-streaming (for simpler use cases)
router.post("/complete", async (req, res) => {
  try {
    const { prompt, model = "gpt-4o" } = req.body;

    if (!prompt) {
      res.status(400).json({ error: "prompt required" });
      return;
    }

    const completion = await openai.chat.completions.create({
      model,
      messages: [{ role: "user", content: prompt }],
      temperature: 0.7,
      max_tokens: 2000,
    });

    res.json({
      content: completion.choices[0]?.message?.content || "",
      usage: completion.usage,
    });
  } catch (err: any) {
    console.error("OpenAI complete error:", err);
    res.status(500).json({ error: "OpenAI API error" });
  }
});

export default router;