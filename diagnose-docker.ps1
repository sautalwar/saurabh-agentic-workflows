# Docker Desktop Comprehensive Diagnostic Script
# This script checks why Docker Desktop may not be running properly

param(
    [switch]$SaveReport
)

$reportFile = "docker-diagnostic-report.txt"
$report = @()

function Add-Report {
    param([string]$text)
    $script:report += $text
    Write-Host $text
}

Add-Report "========================================"
Add-Report "  DOCKER DESKTOP DIAGNOSTIC REPORT"
Add-Report "========================================"
Add-Report "Generated: $(Get-Date)"
Add-Report "Computer: $env:COMPUTERNAME"
Add-Report "User: $env:USERNAME"
Add-Report ""

# 1. Check Docker Desktop Processes
Add-Report "=== 1. DOCKER DESKTOP PROCESSES ==="
$dockerProcesses = Get-Process -Name "*docker*" -ErrorAction SilentlyContinue
if ($dockerProcesses) {
    Add-Report "✓ Docker processes found:"
    foreach ($proc in $dockerProcesses) {
        Add-Report "  - $($proc.Name) (PID: $($proc.Id), Memory: $([math]::Round($proc.WorkingSet/1MB, 2)) MB)"
    }
} else {
    Add-Report "✗ NO Docker processes running"
    Add-Report "  Issue: Docker Desktop is not running"
}
Add-Report ""

# 2. Check Docker Service
Add-Report "=== 2. DOCKER SERVICE STATUS ==="
$dockerService = Get-Service -Name "com.docker.service" -ErrorAction SilentlyContinue
if ($dockerService) {
    $statusSymbol = if ($dockerService.Status -eq 'Running') { "✓" } else { "✗" }
    Add-Report "$statusSymbol Service Name: $($dockerService.Name)"
    Add-Report "  Status: $($dockerService.Status)"
    Add-Report "  Start Type: $($dockerService.StartType)"
    
    if ($dockerService.Status -ne 'Running') {
        Add-Report "  Issue: Docker service is not running"
        Add-Report "  Fix: Start Docker Desktop application"
    }
} else {
    Add-Report "✗ Docker service not found"
    Add-Report "  Issue: Docker Desktop may not be installed"
}
Add-Report ""

# 3. Check Docker Installation
Add-Report "=== 3. DOCKER INSTALLATION ==="
$dockerExe = "C:\Program Files\Docker\Docker\Docker Desktop.exe"
if (Test-Path $dockerExe) {
    Add-Report "✓ Docker Desktop installed at: $dockerExe"
    $version = (Get-Item $dockerExe).VersionInfo.FileVersion
    Add-Report "  Version: $version"
} else {
    Add-Report "✗ Docker Desktop executable not found"
    Add-Report "  Expected location: $dockerExe"
    Add-Report "  Issue: Docker Desktop is not installed"
}
Add-Report ""

# 4. Check Docker CLI
Add-Report "=== 4. DOCKER CLI STATUS ==="
try {
    $dockerVersion = docker version --format json 2>&1 | ConvertFrom-Json
    Add-Report "✓ Docker CLI accessible"
    Add-Report "  Client Version: $($dockerVersion.Client.Version)"
    
    if ($dockerVersion.Server) {
        Add-Report "✓ Docker Engine accessible"
        Add-Report "  Server Version: $($dockerVersion.Server.Version)"
    } else {
        Add-Report "✗ Docker Engine not accessible"
        Add-Report "  Issue: Docker daemon is not running"
    }
} catch {
    Add-Report "✗ Docker CLI command failed"
    Add-Report "  Error: $($_.Exception.Message)"
    Add-Report "  Issue: Docker daemon is not responding"
}
Add-Report ""

# 5. Check WSL2 Status
Add-Report "=== 5. WSL2 STATUS (Required for Docker) ==="
try {
    $wslStatus = wsl --status 2>&1
    if ($LASTEXITCODE -eq 0) {
        Add-Report "✓ WSL2 is installed"
        $wslList = wsl --list --verbose 2>&1 | Out-String
        Add-Report $wslList
        
        # Check docker-desktop distribution
        if ($wslList -match "docker-desktop.*Running") {
            Add-Report "✓ docker-desktop WSL distribution is running"
        } elseif ($wslList -match "docker-desktop.*Stopped") {
            Add-Report "✗ docker-desktop WSL distribution is stopped"
            Add-Report "  Issue: Docker's Linux backend is not running"
            Add-Report "  Fix: Restart Docker Desktop"
        } else {
            Add-Report "✗ docker-desktop WSL distribution not found"
            Add-Report "  Issue: Docker Desktop WSL integration is broken"
        }
    } else {
        Add-Report "✗ WSL2 not installed or not working"
        Add-Report "  Issue: Docker Desktop requires WSL2 on Windows"
    }
} catch {
    Add-Report "✗ Could not check WSL2 status"
    Add-Report "  Error: $($_.Exception.Message)"
}
Add-Report ""

# 6. Check Docker Desktop Settings
Add-Report "=== 6. DOCKER DESKTOP SETTINGS ==="
$settingsPath = "$env:APPDATA\Docker\settings.json"
if (Test-Path $settingsPath) {
    Add-Report "✓ Settings file found: $settingsPath"
    try {
        $settings = Get-Content $settingsPath | ConvertFrom-Json
        Add-Report "  WSL2 Backend: $($settings.wslEngineEnabled)"
        Add-Report "  Auto-start: $($settings.autoStart)"
    } catch {
        Add-Report "  Could not parse settings file"
    }
} else {
    Add-Report "✗ Settings file not found"
}
Add-Report ""

# 7. Check System Requirements
Add-Report "=== 7. SYSTEM REQUIREMENTS ==="
$os = Get-CimInstance Win32_OperatingSystem
Add-Report "✓ OS: $($os.Caption) $($os.Version)"
Add-Report "  Build: $($os.BuildNumber)"

# Check Hyper-V feature
$hyperv = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V -ErrorAction SilentlyContinue
if ($hyperv) {
    $statusSymbol = if ($hyperv.State -eq 'Enabled') { "✓" } else { "✗" }
    Add-Report "$statusSymbol Hyper-V: $($hyperv.State)"
}

# Check WSL feature
$wslFeature = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Windows-Subsystem-Linux -ErrorAction SilentlyContinue
if ($wslFeature) {
    $statusSymbol = if ($wslFeature.State -eq 'Enabled') { "✓" } else { "✗" }
    Add-Report "$statusSymbol WSL: $($wslFeature.State)"
}
Add-Report ""

# 8. Check Recent Docker Logs
Add-Report "=== 8. RECENT DOCKER ERRORS (Event Log) ==="
$dockerLogs = Get-EventLog -LogName Application -Source "Docker*" -EntryType Error -Newest 5 -ErrorAction SilentlyContinue
if ($dockerLogs) {
    foreach ($log in $dockerLogs) {
        Add-Report "  [$($log.TimeGenerated)] $($log.Message.Split("`n")[0])"
    }
} else {
    Add-Report "  No recent Docker errors in Event Log"
}
Add-Report ""

# 9. Summary and Recommendations
Add-Report "=== 9. SUMMARY & RECOMMENDATIONS ==="

$issues = @()
$fixes = @()

if (-not $dockerProcesses) {
    $issues += "Docker Desktop is not running"
    $fixes += "Start Docker Desktop from Start Menu or run: Start-Process 'C:\Program Files\Docker\Docker\Docker Desktop.exe'"
}

if ($dockerService -and $dockerService.Status -ne 'Running') {
    $issues += "Docker service is stopped"
    $fixes += "Restart Docker Desktop application"
}

if ($wslList -match "docker-desktop.*Stopped") {
    $issues += "Docker WSL2 backend is not running"
    $fixes += "Restart Docker Desktop to initialize WSL2 backend"
}

if ($issues.Count -eq 0) {
    Add-Report "✓ Docker Desktop appears to be working correctly!"
} else {
    Add-Report "✗ Issues found:"
    foreach ($issue in $issues) {
        Add-Report "  - $issue"
    }
    Add-Report ""
    Add-Report "Recommended fixes:"
    foreach ($fix in $fixes) {
        Add-Report "  - $fix"
    }
}

Add-Report ""
Add-Report "========================================"

# Save report if requested
if ($SaveReport) {
    $report | Out-File -FilePath $reportFile -Encoding UTF8
    Add-Report ""
    Add-Report "Report saved to: $reportFile"
}
