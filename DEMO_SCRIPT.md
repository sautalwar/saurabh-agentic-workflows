# 🎬 Demo Script — GitHub Agentic Workflows

> Based on the [Quick Start Guide](https://github.github.com/gh-aw/setup/quick-start/)
>
> Estimated demo time: **~15 minutes**

---

## Overview

This demo walks through setting up and running an automated **Daily Repo Status Report** using GitHub Agentic Workflows. By the end, you'll have an AI agent running on a schedule inside GitHub Actions that analyzes your repo and creates insightful status issues — automatically.

**What you'll demonstrate:**
1. What agentic workflows are and why they matter
2. How to install and configure the `gh-aw` CLI extension
3. Adding a pre-built workflow to any repo
4. Reviewing the AI-generated output
5. Customizing the workflow to fit your needs

---

## Prerequisites

Before starting the demo, verify:

- [ ] **GitHub CLI** (`gh`) v2.0.0+ installed — [Install here](https://cli.github.com). Check: `gh --version`
- [ ] **AI Account** — one of: [GitHub Copilot](https://github.com/features/copilot), [Anthropic Claude](https://www.anthropic.com/), or [OpenAI Codex](https://openai.com/api/)
- [ ] **A GitHub repository** where you have write access with **Actions enabled**
- [ ] **OS** — Linux, macOS, or Windows with WSL

---

## Part 1: What Are Agentic Workflows? (3 min)

### Talking Points

> "Traditional CI/CD is deterministic — fixed if/then logic. Agentic workflows
> bring AI reasoning into the pipeline. The agent reads context, makes decisions,
> and generates content — all running automatically in GitHub Actions."

**Show:** `README.md` — architecture diagram and comparison table

**Key difference:**
| Traditional CI/CD | Agentic Workflow |
|---|---|
| `if label == "bug" then assign to team-a` | "Read this issue, understand its severity, find similar issues, label it, and ask the reporter for missing details" |
| Fixed, deterministic rules | Context-aware AI reasoning |
| Breaks when context changes | Adapts to new situations |

> "The aim is to become familiar with automated AI — to install something that
> will run automatically, recurringly, in the context of your repository."

---

## Part 2: Anatomy of a Workflow (3 min)

**Open:** `.github/workflows/daily-repo-status.md`

Every agentic workflow is a **single markdown file** with two parts:

### Frontmatter (YAML) — The Security Boundary
```yaml
on: schedule: daily          # WHEN it runs
permissions: issues read     # WHAT it can access (least privilege)
tools: github                # WHAT tools the AI gets
safe-outputs:                # WHAT writes are allowed
  create-issue:
    max-count: 1             # Only 1 issue per run
    close-older-issues: true # Clean up previous reports
```

### Markdown Body — The AI's Instructions
- Plain English instructions for the AI agent
- Structured like a runbook for a human maintainer
- The AI interprets this flexibly based on context

**Key insight:** *"The frontmatter is the security boundary. The markdown is the brain."*

---

## Part 3: Security Architecture (3 min)

**Open:** `SECURITY_ARCHITECTURE.md`

### Quick Threat Model
> "What happens if someone opens an issue containing a prompt injection?"

Walk through the defense layers:

1. **Container isolation** — Agent runs in a chroot jail, can't see secrets
2. **Network firewall** — Agent runs in a firewalled Docker container with allowlisted egress only
3. **Safe outputs** — Agent can't create 1000 spam issues; operation limits are enforced
4. **Output sanitization** — Secrets and suspicious URLs are stripped from any output

### Zero-Secret Design (30 seconds)
```
TRADITIONAL:                        AGENTIC WORKFLOWS:
┌──────────────────────┐            ┌──────────┐  ┌──────────┐  ┌──────────┐
│  Agent Process       │            │  Agent   │  │ MCP GW   │  │ API Proxy│
│  • GITHUB_TOKEN ❌   │            │ No keys  │  │ Has PAT  │  │ Has LLM  │
│  • API_KEY ❌        │            │ No tokens│  │          │  │ token    │
└──────────────────────┘            └──────────┘  └──────────┘  └──────────┘
One breach = everything             Isolated containers, no shared secrets
```

---

## Part 4: Live Quick Start Setup (5 min)

### Step 1 — Install the GitHub Agentic Workflows Extension

```bash
gh extension install github/gh-aw
```

If you encounter authentication issues, use:
```bash
curl -sL https://raw.githubusercontent.com/github/gh-aw/main/install-gh-aw.sh | bash
```

Or login interactively first:
```bash
gh auth login
```

### Step 2 — Add the Sample Workflow and Trigger a Run

From your repository root:

```bash
gh aw add-wizard githubnext/agentics/daily-repo-status
```

**Walk through the interactive wizard:**

1. **Check prerequisites** — Verifies repository permissions
2. **Select an AI Engine** — Choose between Copilot, Claude, or Codex
   - *Recommend Copilot for the demo*
3. **Set up the required secret** — One of:
   - `COPILOT_GITHUB_TOKEN` (for Copilot)
   - `ANTHROPIC_API_KEY` (for Claude)
   - `OPENAI_API_KEY` (for Codex)
4. **Add the workflow** — Adds `.github/workflows/daily-repo-status.md` + lock file
5. **Optionally trigger an initial run** — Say **yes** to start immediately

### Step 3 — Wait for the Workflow to Complete

> ⏱️ An automated workflow run takes **2-3 minutes**.

While waiting, show:
- **Actions tab** → point out the running workflow
- **Workflow file** → show the `.md` file and the compiled `.lock.yml`
- **Explain**: The `.md` is what you edit. The `.lock.yml` is the compiled, hardened version that Actions actually runs.

### Step 4 — Review the Result

Once complete, a new **issue** will be created in the repository with a **Daily Repo Report** containing:

- 📊 Recent repository activity (issues, PRs, discussions, releases, code changes)
- 🎯 Progress tracking, goal reminders and highlights
- 📋 Project status and recommendations
- ✅ Actionable next steps for maintainers

**Point out:**
- The `[repo-status]` title prefix (from `safe-outputs`)
- The `report` and `daily-status` labels (auto-applied)
- Older status issues are automatically closed (`close-older-issues: true`)

---

## Part 5: Customization (3 min)

> "With GitHub Agentic Workflows, you are in control! Your repository automation
> is fully customizable."

### Edit the Workflow

Open `.github/workflows/daily-repo-status.md` and modify the **"What to include"** section:

```markdown
## What to include

- Focus on security-related issues and PRs
- Highlight any dependency updates (Dependabot, Renovate)
- Track progress on issues labeled "roadmap"
- Flag PRs that have been open for more than 7 days
- Summarize any failed CI runs from the past week
```

### Recompile (if you changed frontmatter)

```bash
gh aw compile
```

### Commit, Push, and Run

```bash
git add .
git commit -m "Customize daily status report"
git push
gh aw run daily-repo-status
```

Wait 2-3 minutes, then check the new issue — it will reflect your customizations!

---

## Bonus: Other Workflows in This Repo

| Workflow | File | Trigger | What It Does |
|---|---|---|---|
| Issue Triage | `issue-triage.md` | New issue opened | Auto-labels, detects duplicates, asks clarifying questions |
| PR Reviewer | `pr-reviewer.md` | PR opened/updated | Reviews code for bugs, security, and quality |
| Docs Updater | `docs-updater.md` | Weekly schedule | Scans for stale docs and opens fix PRs |
| Smart Responder | `smart-responder.md` | Issue labeled / PR opened | Context-aware automated responses |

To add any of these to another repo:
```bash
cp .github/workflows/<workflow>.md /path/to/your-repo/.github/workflows/
cd /path/to/your-repo
gh aw compile
git add .github/workflows/ && git commit -m "Add agentic workflow" && git push
```

---

## Wrap-Up Talking Points

1. **Agentic Workflows = AI + CI/CD** — automated, recurring, context-aware
2. **Security is built in** — zero-secret agents, staged writes, network isolation, full audit trail
3. **Markdown-first** — write a `.md` file, compile it, push it. Done.
4. **AI engine flexible** — works with Copilot, Claude, or Codex
5. **Fully customizable** — edit the markdown, change the behavior. No code needed.

---

## Frequently Asked Questions

**Q: Does the agent have write access to my repo?**
A: No. By default, agents have read-only `permissions`. All writes go through the Safe Outputs pipeline — filtered, moderated, and sanitized before anything is committed.

**Q: What if the agent goes rogue?**
A: Network isolation prevents data exfiltration. Output limits prevent spam. Secret isolation prevents credential theft. Full logging enables forensic reconstruction.

**Q: How much does it cost?**
A: GitHub Actions minutes + your AI provider's API costs. Use `gh aw logs` to monitor usage.

**Q: Can I approve changes before they're applied?**
A: Yes. Use `manual-approval:` in the trigger config to require human review via GitHub Environment protection rules.

**Q: What AI engines are supported?**
A: GitHub Copilot, Anthropic Claude, and OpenAI Codex. You choose during setup.

---

## Resources

- [Quick Start Guide](https://github.github.com/gh-aw/setup/quick-start/)
- [Creating Workflows](https://github.github.com/gh-aw/setup/creating-workflows/)
- [How Agentic Workflows Work](https://github.github.com/gh-aw/introduction/how-they-work/)
- [Security Architecture](https://github.github.com/gh-aw/introduction/architecture/)
- [Frontmatter Reference](https://github.github.com/gh-aw/reference/frontmatter/)
- [Safe Outputs Reference](https://github.github.com/gh-aw/reference/safe-outputs/)
- [FAQ](https://github.github.com/gh-aw/reference/faq/)
- [Troubleshooting](https://github.github.com/gh-aw/troubleshooting/common-issues/)
