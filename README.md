# CA-Lab

Computer Architecture Lab — cumulative ARM/Verilog exercises, developed by teammates with GPT/Astra and Claude Code.

## Repository structure

```text
CA-Lab/
├── AGENTS.md          # Instructions for GPT/Astra
├── CLAUDE.md          # Instructions for Claude Code
├── README.md          # Team workflow & prompts
├── CA1/
├── CA2/
├── CA3/
├── CA4/
│   ├── code/          # HDL implementation
│   ├── Description/   # Requirements / lab handout
│   ├── Screenshot/    # Evidence / waveform captures
│   └── Simulation/    # Testbenches and simulation files
└── MAIN/
```

Other CA folders may vary; inspect actual paths before acting.

## Working agreement

1. **Choose a CA.** The assigned CA's `Description/` is the source of requirements.
2. **Start the agent from the repository root.** GPT/Astra follows `AGENTS.md`; Claude Code follows `CLAUDE.md`. Explicitly tell the agent to read its instruction file and the target description.
3. **Build on verified work.** Each CA carries forward earlier CAs. Keep existing verified code and behavior unchanged; implement the *new* requirements by adding code. If modifying verified logic is unavoidable, ask for approval first.
4. **Verify and review.** Run the available tests/simulations, inspect changes, then commit the completed CA. Prefer a working branch and a reviewed PR before merging to `main`.

## Ready-to-copy prompts

### Implement the next CA

```text
Read AGENTS.md (GPT/Astra) or CLAUDE.md (Claude Code) at the repository root.
Target: CA[NUMBER].
Read CA[NUMBER]/Description/ fully. Inspect its existing code and the previous CA.
Implement the missing requirements inside CA[NUMBER] only.
The inherited implementation is verified: preserve it unchanged, adding new code instead.
If modifying verified logic is unavoidable, explain and ask first.
Run available verification. Report changed files, results, and blockers.
Do not commit or push.
```

### Complete or fix a specific CA

```text
Read your root agent instruction file. Target: CA[NUMBER].
Read its Description/ and inspect the existing implementation.
Complete this specific task: [TASK].
Preserve all previously verified functionality and earlier CA folders.
Make the smallest additive change possible, test it, and summarize the result.
Do not commit or push.
```

### Review an agent's work

```text
Read your root agent instruction file and CA[NUMBER]/Description/.
Review the current changes against the description and previous verified CA.
Check for missing requirements, regressions, and unintended edits to inherited logic.
Run available tests. Do not change files; report findings and exact file locations.
```

### Prepare a handoff

```text
Summarize work on CA[NUMBER] for my teammate: implemented features,
files added or changed, tests run and results, remaining work, and any risks.
Do not change files or commit.
```

Replace `[NUMBER]` and `[TASK]` before sending. Each teammate can use the same prompts with their own agent.
