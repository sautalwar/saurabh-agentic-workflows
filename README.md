# 🤖 GitHub Agentic Workflows — Demo

> **Continuous AI**: Systematic, automated application of AI to software collaboration.

This repository demonstrates [GitHub Agentic Workflows](https://github.github.com/gh-aw/) — a framework for running AI coding agents **automatically** inside GitHub Actions. Unlike traditional CI/CD (fixed if/then logic), agentic workflows use AI to understand context, make decisions, and generate content autonomously.

---

## 📂 What's in This Demo

| Workflow | File | Trigger | What It Does |
|---|---|---|---|
| Daily Status | `daily-repo-status.md` | Daily schedule / manual | Creates a status report issue with activity insights |
| Issue Triage | `issue-triage.md` | New issue opened | Auto-labels, detects duplicates, asks clarifying questions |
| PR Reviewer | `pr-reviewer.md` | PR opened/updated | Reviews code, suggests improvements, checks for bugs |
| Docs Updater | `docs-updater.md` | Weekly schedule | Scans for stale docs and opens PRs to fix them |
| Smart Responder | `smart-responder.md` | Issue labeled / PR opened | Context-aware automated responses |

---

## 🏗️ Architecture Overview

Agentic Workflows run on GitHub Actions with a **defense-in-depth security model**:

```
┌─────────────────────────────────────────────────────┐
│                  PLANNING LAYER                      │
│  Safe Outputs MCP │ Call Filtering │ Output Sanitize │
├─────────────────────────────────────────────────────┤
│               CONFIGURATION LAYER                    │
│  Compiler (gh-aw) │ Firewall Policies │ MCP Config  │
├─────────────────────────────────────────────────────┤
│                 SUBSTRATE LAYER                      │
│  Actions Runner VM │ Docker Containers │ Trusted CTR │
└─────────────────────────────────────────────────────┘
```

### Key Security Principles

1. **Zero-Secret Agents** — Agents never see API keys, tokens, or credentials. An isolated API proxy and MCP gateway handle auth.
2. **Stage & Vet All Writes** — Agents can only *request* writes via Safe Outputs. A deterministic pipeline filters, moderates, and sanitizes before anything is committed.
3. **Network Isolation** — Agents run in firewalled Docker containers with allowlisted egress only.
4. **Log Everything** — Full audit trail at every trust boundary for forensic reconstruction.

---

## 🚀 Quick Start

### Prerequisites

- GitHub CLI (`gh`) v2.0.0+ — [Install](https://cli.github.com). Check: `gh --version`
- A GitHub repository with Actions enabled
- An AI account: [GitHub Copilot](https://github.com/features/copilot), [Anthropic Claude](https://www.anthropic.com/), or [OpenAI Codex](https://openai.com/api/)
- OS: Linux, macOS, or Windows with WSL

### 1. Install the Extension

```bash
gh extension install github/gh-aw
```

If you encounter authentication issues:
```bash
curl -sL https://raw.githubusercontent.com/github/gh-aw/main/install-gh-aw.sh | bash
```

### 2. Add a Pre-Built Workflow (Recommended)

The fastest way to get started — use the interactive wizard:

```bash
# From your repository root:
gh aw add-wizard githubnext/agentics/daily-repo-status
```

This interactive wizard will:
- ✅ Check prerequisites and repository permissions
- ✅ Let you select an AI engine (Copilot / Claude / Codex)
- ✅ Set up the required secret (`COPILOT_GITHUB_TOKEN`, `ANTHROPIC_API_KEY`, or `OPENAI_API_KEY`)
- ✅ Add the workflow + lock file to `.github/workflows/`
- ✅ Optionally trigger an initial run

### 3. Wait for the Workflow to Complete

An automated workflow run takes **2-3 minutes**. Once complete, a new issue will be created in your repository with a **Daily Repo Report** analyzing:

- Recent repository activity (issues, PRs, discussions, releases, code changes)
- Progress tracking, goal reminders and highlights
- Project status and recommendations
- Actionable next steps for maintainers

### 4. Or Add Workflows Manually from This Demo

```bash
# From your repository root:
gh aw add-wizard githubnext/agentics/daily-repo-status
```

This interactive wizard will:
- ✅ Check prerequisites
- ✅ Let you select an AI engine (Copilot / Claude / Codex)
- ✅ Set up required secrets
- ✅ Add the workflow + lock file to `.github/workflows/`
- ✅ Optionally trigger an initial run

### 4. Or Add Workflows Manually from This Demo

```bash
# Copy any .md workflow to your repo's .github/workflows/
cp .github/workflows/issue-triage.md /path/to/your-repo/.github/workflows/

# Compile to generate the lock file
cd /path/to/your-repo
gh aw compile

# Commit both files
git add .github/workflows/issue-triage.md .github/workflows/issue-triage.lock.yml
git commit -m "Add issue triage agentic workflow"
git push
```

### 5. Customize Your Workflow

1. Open `.github/workflows/daily-repo-status.md`
2. Edit the "What to include" section to match your priorities
3. If you changed the frontmatter, regenerate the YAML: `gh aw compile`
4. Commit and push
5. Trigger a run: `gh aw run daily-repo-status`

### 6. Trigger a Run

```bash
gh aw run issue-triage
```

---

## 📖 How It Works

### Workflow = Frontmatter + Markdown

Every agentic workflow is a `.md` file with two parts:

```markdown
---
# FRONTMATTER: Declarative config (YAML)
on: <triggers>           # When to run
permissions: <scope>     # What it can access
tools: <capabilities>    # What tools the AI has
safe-outputs: <rules>    # What writes are allowed
network: <policy>        # Network access rules
---

# MARKDOWN: Natural language instructions
Tell the AI what to do, in plain English.
```

The `gh aw compile` command converts this into a hardened GitHub Actions `.lock.yml` file with:
- Container isolation
- Network firewall rules
- Permission scoping
- Output sanitization pipelines

### Execution Flow

```
Trigger (issue/PR/schedule)
    │
    ▼
┌──────────────────┐
│  Activation Job  │  Check permissions, roles, rate limits
└────────┬─────────┘
         │
         ▼
┌──────────────────┐
│   Agent Job      │  AI reads context, reasons, acts
│  ┌──────────┐    │
│  │  Agent   │────│──▶ MCP Gateway ──▶ GitHub API (read-only)
│  │(isolated)│    │
│  │ container│────│──▶ API Proxy ──▶ LLM (authenticated)
│  └──────────┘    │
└────────┬─────────┘
         │
         ▼
┌──────────────────┐
│  Safe Outputs    │  Filter ▶ Moderate ▶ Sanitize ▶ Apply
└──────────────────┘
```

---

## 🔒 Security Deep Dive

### Threat Model

Agents are **non-deterministic** and consume **untrusted inputs** — they cannot be trusted by default:

| Threat | Mitigation |
|---|---|
| Prompt injection (malicious issues/PRs) | Network isolation + output sanitization |
| Secret exfiltration | Zero-secret containers + API proxy |
| Spam/abuse (mass issue creation) | Safe outputs with operation limits |
| Rogue MCP servers | Trusted MCP gateway in separate container |
| Arbitrary network access | Firewalled egress with domain allowlists |

### Container Architecture

```
┌─────────────── GitHub Actions Runner VM ───────────────┐
│                                                         │
│  ┌─────────────┐  ┌──────────────┐  ┌───────────────┐ │
│  │   Agent      │  │  MCP Gateway │  │  API Proxy    │ │
│  │  Container   │  │  (trusted)   │  │  (trusted)    │ │
│  │             │  │              │  │               │ │
│  │ • chroot    │  │ • Launches   │  │ • Holds LLM   │ │
│  │   jail      │  │   MCP servers│  │   auth tokens │ │
│  │ • No secrets│  │ • Has GitHub │  │ • Routes model│ │
│  │ • R/O host  │  │   PAT        │  │   traffic     │ │
│  │   mount     │  │ • stdio comm │  │               │ │
│  └──────┬──────┘  └──────┬───────┘  └───────┬───────┘ │
│         │                │                   │         │
│         └────── Private Docker Network ──────┘         │
│                                                         │
│  ┌─────────────────────────────────────────────────┐   │
│  │              Firewall Container                  │   │
│  │         (domain allowlist enforcement)           │   │
│  └─────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────┘
```

---

## 📚 Resources

- [Official Quick Start](https://github.github.com/gh-aw/setup/quick-start/)
- [Creating Workflows](https://github.github.com/gh-aw/setup/creating-workflows/)
- [How Agentic Workflows Work](https://github.github.com/gh-aw/introduction/how-they-work/)
- [Security Architecture Blog Post](https://github.blog/ai-and-ml/generative-ai/under-the-hood-security-architecture-of-github-agentic-workflows/)
- [Frontmatter Reference](https://github.github.com/gh-aw/reference/frontmatter/)
- [Safe Outputs Reference](https://github.github.com/gh-aw/reference/safe-outputs/)
- [FAQ](https://github.github.com/gh-aw/reference/faq/)
- [Troubleshooting](https://github.github.com/gh-aw/troubleshooting/common-issues/)
- [Peli's Agent Factory](https://github.github.com/gh-aw/blog/2026-01-12-welcome-to-pelis-agent-factory/)
- [Community Discussion](https://github.com/orgs/community/discussions/186451)
