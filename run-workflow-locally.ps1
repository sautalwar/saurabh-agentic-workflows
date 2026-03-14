# Local GitHub Actions Workflow Simulator
# Runs the same commands as list-text-files.yml but on Windows

Write-Host "================================" -ForegroundColor Cyan
Write-Host "  List Text Files Workflow" -ForegroundColor Cyan
Write-Host "  (Running locally on Windows)" -ForegroundColor Cyan
Write-Host "================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "[List Text Files/list-files] 🚀 Start job" -ForegroundColor Green
Write-Host "[List Text Files/list-files] ⭐ Run Checkout repository" -ForegroundColor Yellow
Write-Host "  Checking out repository..." -ForegroundColor Gray
Write-Host ""

Write-Host "[List Text Files/list-files] ⭐ Run Find and list all text files" -ForegroundColor Yellow
Write-Host ""
Write-Host "=== Text Files Found ===" -ForegroundColor White

# Find all .txt, .md, and .log files (equivalent to GitHub Actions workflow)
$files = Get-ChildItem -Path . -Recurse -File -ErrorAction SilentlyContinue | 
    Where-Object { $_.Extension -in @('.txt', '.md', '.log') } |
    Sort-Object FullName

# Display files (relative paths like the Linux find command)
foreach ($file in $files) {
    $relativePath = $file.FullName.Replace((Get-Location).Path, ".").Replace("\", "/")
    Write-Host $relativePath
}

Write-Host ""
Write-Host "=== Count ===" -ForegroundColor White
Write-Host $files.Count

Write-Host ""
Write-Host "[List Text Files/list-files] ✅ Job succeeded" -ForegroundColor Green
