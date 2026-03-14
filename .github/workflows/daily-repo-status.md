---
description: |
  This workflow creates daily repo status reports. It gathers recent repository
  activity (issues, PRs, discussions, releases, code changes) and generates
  engaging GitHub issues with productivity insights, community highlights,
  and project recommendations.

on:
  schedule: daily
  workflow_dispatch:

permissions:
  contents: read
  issues: read
  pull-requests: read

network: defaults

tools:
  github:
    # If in a public repo, setting `lockdown: false` allows
    # reading issues, pull requests and comments from 3rd-parties
    # If in a private repo this has no particular effect.
    lockdown: false

safe-outputs:
  mentions: false
  allowed-github-references: []
  create-issue:
    title-prefix: "[repo-status] "
    labels: [report, daily-status]
    close-older-issues: true
---

# Daily Repo Status

Create an upbeat daily status report for the repo as a GitHub issue.

## What to include

- **All pull requests submitted by @sautalwar** to [sautalwar_MSDEMO/FabricDemo](https://github.com/sautalwar_MSDEMO/FabricDemo) — include their status (open, merged, closed, draft), review state, and any reviewer comments
- Summary of open PRs: title, age, number of approvals, requested reviewers, and any blocking review comments
- Summary of recently merged PRs: what changed, who approved, time-to-merge
- Any PRs with failing checks or requested changes that need attention
- Progress tracking and highlights across all submitted PRs
- Actionable next steps (PRs needing rebasing, review follow-ups, stale PRs to close)

## Style

- Be positive, encouraging, and helpful 🌟
- Use emojis moderately for engagement
- Keep it concise - adjust length based on actual activity

## Process

1. Query all pull requests authored by @sautalwar in the sautalwar_MSDEMO/FabricDemo repository
2. Categorize PRs by status: open (needs review, changes requested, approved), recently merged, and closed
3. For each open PR, check CI status, review state, and time since last update
4. Create a new GitHub issue summarizing findings with clear action items
