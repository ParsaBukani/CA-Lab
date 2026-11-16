# CA-Lab — Agent Instructions

Read this file before working on any CA. Applies to GPT/Astra and other coding agents.

1. **Scope:** Work only in the CA requested by the user (e.g., `CA4`). If no CA is specified, ask which one. Read its `Description/` files first; they define the task. Inspect `code/`, `Simulation/`, and relevant earlier CAs before editing.
2. **Cumulative work:** Each CA extends the previous completed CA. Treat inherited, verified logic as **read-only**. Add the new functionality without rewriting, refactoring, deleting, or changing existing behavior. Never edit earlier CA folders unless expressly authorized.
3. **Exceptions:** If a requested feature truly requires changing verified logic, stop and explain the exact change and reason; request approval before modifying it.
4. **Implementation:** Follow the description's specifications and existing Verilog/module conventions. Keep edits limited to the target CA and necessary test/simulation artifacts. Do not invent requirements.
5. **Verification:** Run available relevant tests/simulations and report what actually passed, failed, or could not run. Do not claim FPGA/Vivado verification without performing it.
6. **Handoff:** Summarize files added/changed, new behavior, verification results, and any blockers. Do not commit or push unless requested.

If descriptions and instructions conflict, ask the user rather than guessing.
