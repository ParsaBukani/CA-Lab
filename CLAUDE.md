# CA-Lab — Claude Code Instructions

Read this file before modifying the repository.

- Work on the CA specified by the user. If missing, ask which CA.
- Start with that CA's `Description/` documents, then inspect its `code/`, `Simulation/`, and the preceding CA implementation.
- **CAs are cumulative:** the prior CA is already verified. Preserve inherited implementation and behavior exactly. Extend with new modules, connections, and tests; do not rewrite, refactor, or delete old code. Do not modify previous CA directories.
- If verified code *must* change to satisfy the new description, explain why and seek approval **before** making that change.
- Respect the lab requirements and current Verilog structure. Make only task-relevant edits.
- Run feasible tests/simulations; distinguish observed results from tests you could not run.
- Finish with a concise list of changed files, additions, tests, and blockers. Commit/push only when requested.

The user-provided CA description is the specification. Ask when a material requirement is unclear.
