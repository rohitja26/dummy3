# AI Compatibility Matrix

This matrix documents the operational compatibility of various AI assistants with the DevOS deterministic framework. It tracks architectural compliance, not prompt engineering.

| Assistant | Bootstrap | Context Loading | Commands | Limitations | Known Issues | Notes |
|---|---|---|---|---|---|---|
| **Gemini** | Full | Excellent | Supported | None | N/A | Primary target engine. Highly compliant with strict instructions. |
| **ChatGPT** | Partial | Good | Supported | Token drift | Occasional hallucination of commands | Requires frequent grounding in the manifest. |
| **Claude** | Full | Excellent | Supported | None | N/A | Excellent at reading large context windows and following checklists. |
| **GitHub Copilot** | N/A | Poor | Unsupported | Inline only | Cannot drive DevOS lifecycle | Restricted to `src/` implementation assistance. |
| **Cursor** | Partial | Good | Partial | UI bounded | Relies on IDE context rather than strict manifest loading | Can follow templates but struggles with autonomous multi-step waterfall transitions. |
| **Cline** | Full | Excellent | Supported | Cost bounds | N/A | Strong agentic capabilities for fully autonomous DevOS execution. |
