# 🔒 Security Architecture — GitHub Agentic Workflows

A walkthrough of how GitHub secures AI agents running in CI/CD.

---

## The Problem

Agents are **non-deterministic**. They consume untrusted inputs (issues, PRs, web pages),
reason over repository state, and make decisions at runtime. In a standard GitHub Actions
environment, everything shares one trust domain — secrets, network, filesystem.

**A prompt-injected agent with unrestricted access can:**
- Read env vars, SSH keys, `/proc` state to steal credentials
- Upload secrets to the web or encode them in public issues/PRs
- Spam the repository with hundreds of garbage issues
- Inject malicious code into pull requests

---

## The Solution: Defense in Depth

### Layer 1 — Substrate (Hardware/OS)

```
┌────────────────────────────────────────────────────┐
│              GitHub Actions Runner VM               │
│                                                     │
│  ┌──────────┐  ┌──────────┐  ┌──────────────────┐ │
│  │  Agent   │  │   MCP    │  │    API Proxy     │ │
│  │Container │  │ Gateway  │  │   (LLM auth)     │ │
│  │(chroot)  │  │(trusted) │  │   (trusted)      │ │
│  └─────┬────┘  └─────┬────┘  └────────┬─────────┘ │
│        └──── Private Docker Network ───┘           │
│                      │                              │
│  ┌───────────────────┴──────────────────────────┐  │
│  │            Firewall Container                 │  │
│  │         (domain allowlist only)               │  │
│  └───────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────┘
```

**What it enforces:**
- Process isolation via Docker containers
- Kernel-enforced communication boundaries
- Agent runs in a `chroot` jail with read-only host filesystem
- Private network between agent and trusted containers

### Layer 2 — Configuration (Compile-Time)

The `gh aw compile` command converts `.md` workflows into hardened `.lock.yml` files:

| What | How |
|---|---|
| Component loading | Only declared tools/MCPs are available |
| Communication channels | Explicit allowlist via `network:` |
| Privilege assignment | `permissions:` scopes token access |
| Secret routing | Tokens placed only in trusted containers |

### Layer 3 — Planning (Runtime)

The agent's execution is decomposed into **stages** with explicit data exchanges:

```
Agent Execution          Safe Outputs Pipeline
─────────────          ─────────────────────
Read GitHub state  ──▶  Buffer write requests
(via GitHub MCP)        │
                        ▼
                   Filter operations (allowlist check)
                        │
                        ▼
                   Moderate content (policy check)
                        │
                        ▼
                   Remove secrets (sanitization)
                        │
                        ▼
                   Apply to GitHub ✓
```

---

## Zero-Secret Agent Design

```
TRADITIONAL (dangerous):
┌─────────────────────────────────────┐
│  Agent Process                       │
│  • GITHUB_TOKEN=ghp_xxxx           │  ← Agent sees everything
│  • OPENAI_API_KEY=sk-xxxx          │
│  • DATABASE_URL=postgres://...      │
└─────────────────────────────────────┘

AGENTIC WORKFLOWS (secure):
┌──────────────┐    ┌──────────────┐    ┌──────────────┐
│    Agent     │    │  MCP Gateway │    │  API Proxy   │
│              │    │              │    │              │
│  No secrets  │───▶│  GitHub PAT  │    │  LLM Token   │
│  No tokens   │    │  MCP keys    │    │              │
│  No env vars │    │              │    │              │
└──────────────┘    └──────────────┘    └──────────────┘
     ▲                                        │
     │         Private Network                │
     └────────────────────────────────────────┘
```

The agent never touches credentials. Auth flows through dedicated proxies.

---

## Safe Outputs in Practice

### Example: Creating an Issue (Controlled)

```yaml
safe-outputs:
  mentions: false                    # No @mentions allowed
  allowed-github-references: []      # No cross-repo refs
  create-issue:
    title-prefix: "[auto] "          # Forced prefix for visibility
    labels: [automated]              # Auto-applied label
    max-count: 3                     # At most 3 issues per run
    close-older-issues: true         # Clean up previous runs
```

### What Gets Filtered

| Check | Example |
|---|---|
| Operation allowlist | Agent requests `delete-repo` → ❌ Blocked |
| Volume limits | Agent tries to create 100 issues → ❌ Capped at 3 |
| Content moderation | Offensive language in comment → ❌ Sanitized |
| Secret removal | API key in output text → ❌ Redacted |
| URL sanitization | Sketchy URLs in content → ❌ Stripped |

---

## Logging & Observability

Every trust boundary is instrumented:

| Boundary | What's Logged |
|---|---|
| Firewall | Network requests, blocked destinations |
| API Proxy | LLM request/response metadata |
| MCP Gateway | Tool invocations, parameters, results |
| MCP Servers | GitHub API calls, data accessed |
| Agent Container | Env var access attempts, file reads |

This enables **full forensic reconstruction** of any agent run.

---

## Key Takeaways

1. **Agents are untrusted by default** — treat them like external contributors
2. **Isolation is mandatory** — separate containers, separate networks, separate secrets
3. **Writes are staged** — nothing reaches GitHub without passing through the safety pipeline
4. **Everything is auditable** — comprehensive logging at every boundary
5. **Declarative config** — security properties are defined in the workflow, not bolted on later

---

*Source: [Under the Hood: Security Architecture of GitHub Agentic Workflows](https://github.blog/ai-and-ml/generative-ai/under-the-hood-security-architecture-of-github-agentic-workflows/)*
