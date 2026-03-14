# Start Docker Desktop
# This script ensures Docker Desktop is running and healthy

param(
    [switch]$Force,  # Force restart even if already running
    [int]$TimeoutSeconds = 60  # Max time to wait for Docker to be ready
)

Write-Host "======================================" -ForegroundColor Cyan
Write-Host "  Docker Desktop Starter Script" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

# Check if Docker Desktop is installed
$dockerExe = "C:\Program Files\Docker\Docker\Docker Desktop.exe"
if (-not (Test-Path $dockerExe)) {
    Write-Host "✗ Docker Desktop not found at: $dockerExe" -ForegroundColor Red
    Write-Host "  Please install Docker Desktop from https://www.docker.com/products/docker-desktop/" -ForegroundColor Yellow
    exit 1
}

Write-Host "✓ Docker Desktop found: $dockerExe" -ForegroundColor Green

# Check if Docker Desktop is already running
$dockerProcess = Get-Process -Name "Docker Desktop" -ErrorAction SilentlyContinue

if ($dockerProcess -and -not $Force) {
    Write-Host "✓ Docker Desktop is already running (PID: $($dockerProcess[0].Id))" -ForegroundColor Green
    Write-Host ""
    
    # Check if Docker daemon is responsive
    Write-Host "Checking Docker daemon status..." -ForegroundColor Yellow
    try {
        $null = docker version 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✓ Docker daemon is responsive" -ForegroundColor Green
            Write-Host ""
            Write-Host "Docker Desktop is ready to use!" -ForegroundColor Green
            exit 0
        } else {
            Write-Host "✗ Docker daemon is not responding" -ForegroundColor Yellow
            Write-Host "  Will restart Docker Desktop..." -ForegroundColor Yellow
            $Force = $true
        }
    } catch {
        Write-Host "✗ Docker daemon is not responding" -ForegroundColor Yellow
        Write-Host "  Will restart Docker Desktop..." -ForegroundColor Yellow
        $Force = $true
    }
}

# Stop Docker Desktop if force restart or not responding
if ($Force -and $dockerProcess) {
    Write-Host "Stopping Docker Desktop..." -ForegroundColor Yellow
    Stop-Process -Name "Docker Desktop" -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 3
    Write-Host "✓ Docker Desktop stopped" -ForegroundColor Green
}

# Start Docker Desktop
Write-Host "Starting Docker Desktop..." -ForegroundColor Yellow
Start-Process $dockerExe

Write-Host "✓ Docker Desktop process started" -ForegroundColor Green
Write-Host ""

# Wait for Docker daemon to be ready
Write-Host "Waiting for Docker daemon to be ready..." -ForegroundColor Yellow
Write-Host "(This may take 30-60 seconds)" -ForegroundColor Gray

$startTime = Get-Date
$ready = $false

while (((Get-Date) - $startTime).TotalSeconds -lt $TimeoutSeconds) {
    Start-Sleep -Seconds 2
    
    try {
        $dockerVersion = docker version --format "{{.Server.Version}}" 2>&1
        if ($LASTEXITCODE -eq 0 -and $dockerVersion) {
            $ready = $true
            break
        }
    } catch {
        # Still waiting...
    }
    
    Write-Host "." -NoNewline -ForegroundColor Gray
}

Write-Host ""
Write-Host ""

if ($ready) {
    Write-Host "✓ Docker daemon is ready!" -ForegroundColor Green
    Write-Host ""
    
    # Display Docker info
    Write-Host "Docker Information:" -ForegroundColor Cyan
    Write-Host "  Client Version: $(docker version --format '{{.Client.Version}}')" -ForegroundColor White
    Write-Host "  Server Version: $(docker version --format '{{.Server.Version}}')" -ForegroundColor White
    
    # Check WSL2 backend
    $wslStatus = wsl --list --verbose 2>&1 | Select-String "docker-desktop"
    if ($wslStatus -match "Running") {
        Write-Host "  WSL2 Backend: Running ✓" -ForegroundColor Green
    }
    
    Write-Host ""
    Write-Host "======================================" -ForegroundColor Cyan
    Write-Host "Docker Desktop is ready to use!" -ForegroundColor Green
    Write-Host "======================================" -ForegroundColor Cyan
    
    exit 0
} else {
    Write-Host "✗ Docker daemon did not start within $TimeoutSeconds seconds" -ForegroundColor Red
    Write-Host ""
    Write-Host "Troubleshooting steps:" -ForegroundColor Yellow
    Write-Host "  1. Check if Docker Desktop window opened (look in taskbar)" -ForegroundColor White
    Write-Host "  2. Check system tray for Docker whale icon" -ForegroundColor White
    Write-Host "  3. Run diagnostics: .\diagnose-docker.ps1" -ForegroundColor White
    Write-Host "  4. Check Docker Desktop logs in: %APPDATA%\Docker\log" -ForegroundColor White
    Write-Host ""
    
    exit 1
}
