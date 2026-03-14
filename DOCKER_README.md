# Docker Desktop Management & Diagnostics

Complete toolkit for managing, diagnosing, and automating Docker Desktop on Windows.

## 📋 What's Included

| File | Purpose | Runs On |
|------|---------|---------|
| `diagnose-docker.ps1` | Comprehensive Docker diagnostics | Local computer |
| `start-docker-desktop.ps1` | Start/restart Docker Desktop | Local computer |
| `DOCKER_DIAGNOSTIC_FINDINGS.md` | Detailed diagnostic report | Documentation |
| `.github/workflows/docker-health-check.yml` | Docker testing workflow | GitHub servers |
| `.github/workflows/docker-desktop-control.yml` | Control local Docker via self-hosted runner | Local (if configured) |

## 🔍 Current Status

**Your Docker Desktop is WORKING correctly!**

See [DOCKER_DIAGNOSTIC_FINDINGS.md](DOCKER_DIAGNOSTIC_FINDINGS.md) for full analysis.

### Key Findings:
- ✅ Docker Desktop is running (11 processes active)
- ✅ Docker Engine is accessible (v28.4.0)
- ✅ WSL2 backend is running
- ✅ No functional issues detected
- ℹ️ Windows service stopped (normal for WSL2 backend)

## 🚀 Quick Start

### Check Docker Status
```powershell
.\diagnose-docker.ps1
```

### Start Docker Desktop
```powershell
.\start-docker-desktop.ps1
```

### Force Restart Docker
```powershell
.\start-docker-desktop.ps1 -Force
```

### Run Full Diagnostic & Save Report
```powershell
.\diagnose-docker.ps1 -SaveReport
```

## 📖 Understanding GitHub Actions vs Local Scripts

### ⚠️ Important Distinction

**GitHub Actions** runs on **GitHub's cloud servers**, not your local computer.

| What You Want | Use This |
|---------------|----------|
| Check Docker on **your computer** | `.\diagnose-docker.ps1` |
| Start Docker on **your computer** | `.\start-docker-desktop.ps1` |
| Test Docker in **CI/CD pipeline** | `.github/workflows/docker-health-check.yml` |
| Control local Docker **via GitHub** | Self-hosted runner + `docker-desktop-control.yml` |
| Run workflows **locally** | `act` tool |

### GitHub Actions Workflows

#### 1. docker-health-check.yml
**Runs on:** GitHub's servers (Ubuntu)  
**Purpose:** CI/CD testing, demonstrates Docker in cloud  
**Trigger:** Manual, on push, or daily schedule

```bash
# Run on GitHub:
# Go to Actions tab → Docker Health Check → Run workflow

# Run locally with 'act':
act workflow_dispatch -W .github/workflows/docker-health-check.yml
```

#### 2. docker-desktop-control.yml
**Runs on:** Your computer (requires self-hosted runner)  
**Purpose:** Control Docker Desktop remotely via GitHub  
**Trigger:** Manual only

**Setup Required:**
1. Install GitHub self-hosted runner on your Windows PC
2. Configure runner with labels: `windows`, `docker`
3. Keep runner service active
4. Then trigger workflow from GitHub Actions tab

See file comments for detailed setup instructions.

## 🛠️ Local PowerShell Scripts

### diagnose-docker.ps1

Performs comprehensive Docker Desktop diagnostics:

**Checks:**
- Docker Desktop processes
- Docker service status
- Docker Engine connectivity
- WSL2 backend status
- Installation paths
- System requirements
- Recent errors

**Usage:**
```powershell
# Basic diagnostic
.\diagnose-docker.ps1

# Save report to file
.\diagnose-docker.ps1 -SaveReport
```

**Output:** Console report + `docker-diagnostic-report.txt` (if -SaveReport used)

### start-docker-desktop.ps1

Intelligent Docker Desktop starter:

**Features:**
- Checks if already running
- Validates daemon responsiveness
- Force restart option
- Wait for full initialization (up to 60 seconds)
- Health verification

**Usage:**
```powershell
# Start if not running
.\start-docker-desktop.ps1

# Force restart even if running
.\start-docker-desktop.ps1 -Force

# Custom timeout (default: 60 seconds)
.\start-docker-desktop.ps1 -TimeoutSeconds 120
```

**Exit Codes:**
- `0` - Success, Docker ready
- `1` - Failure or timeout

## 📊 Diagnostic Report Findings

### Why Docker Desktop Appeared "Not Running"

Your diagnostic revealed Docker **IS** running, but the confusion arose from:

1. **Hidden UI Window**
   - Docker Desktop runs in system tray
   - No visible window unless you click the whale icon
   - Many processes running in background

2. **Service Status Misleading**
   - `com.docker.service` shows as "Stopped"
   - This is **normal** when using WSL2 backend
   - Docker runs through WSL2, not Windows service

3. **Slow Initialization**
   - Docker Desktop takes 30-60 seconds to start
   - WSL2 backend must initialize first
   - Appears unresponsive during startup

### Architecture

```
Windows Host
├── Docker Desktop.exe (GUI - System Tray)
├── com.docker.service (Stopped - not used with WSL2)
└── WSL2 Backend ✓
    ├── docker-desktop (distribution) - RUNNING
    ├── Docker Engine (v28.4.0) ✓
    └── Container Runtime ✓
```

## 🔧 Troubleshooting

### Docker Desktop Won't Start

1. **Run diagnostics:**
   ```powershell
   .\diagnose-docker.ps1 -SaveReport
   ```

2. **Check WSL2:**
   ```powershell
   wsl --status
   wsl --list --verbose
   ```

3. **Restart Docker:**
   ```powershell
   .\start-docker-desktop.ps1 -Force
   ```

4. **Check Event Logs:**
   ```powershell
   Get-EventLog -LogName Application -Source "Docker*" -Newest 10
   ```

### Common Issues

| Issue | Solution |
|-------|----------|
| "Docker daemon not responding" | `.\start-docker-desktop.ps1 -Force` |
| WSL2 distribution stopped | Restart Docker Desktop |
| Slow startup | Wait 60 seconds, check system resources |
| Service stopped | Normal for WSL2 - ignore |

## 🧪 Testing Docker

### Verify Docker Works

```powershell
# Check version
docker version

# List containers
docker ps

# Run test container
docker run hello-world

# Check WSL2 backend
wsl --list --verbose
```

### Run Workflows Locally

Using **act** tool:

```powershell
# Install act (if not already installed)
winget install nektos.act

# Run docker health check locally
act workflow_dispatch -W .github/workflows/docker-health-check.yml

# Run with Docker Desktop check
act workflow_dispatch -W .github/workflows/list-text-files.yml
```

## 📚 Additional Resources

- [Docker Desktop Documentation](https://docs.docker.com/desktop/windows/)
- [WSL2 Backend](https://docs.docker.com/desktop/wsl/)
- [GitHub Actions - Self-hosted Runners](https://docs.github.com/en/actions/hosting-your-own-runners)
- [act - Local GitHub Actions](https://github.com/nektos/act)

## 🎯 Summary

Your Docker Desktop setup:
- ✅ **Status:** Working correctly
- ✅ **Version:** 4.46.0
- ✅ **Backend:** WSL2 (running)
- ✅ **Engine:** 28.4.0
- ✅ **No action required**

Use the provided scripts for management and diagnostics.

## 📁 Files Reference

```
.
├── diagnose-docker.ps1                    # Diagnostic script
├── start-docker-desktop.ps1               # Startup script
├── DOCKER_DIAGNOSTIC_FINDINGS.md          # Full diagnostic report
├── docker-diagnostic-report.txt           # Auto-generated report
└── .github/workflows/
    ├── docker-health-check.yml            # CI/CD testing
    └── docker-desktop-control.yml         # Self-hosted control
```

---

**Last Diagnostic:** March 14, 2026  
**Status:** ✅ Operational  
**Computer:** LAPTOP-0ILBAC22
