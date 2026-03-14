# Find all text files on your computer
# This script searches for .txt, .md, and .log files

param(
    [string]$SearchPath = "C:\Users\sautalwar",  # Change this to search different locations
    [switch]$AllDrives  # Use -AllDrives to search entire computer
)

Write-Host "=== Searching for Text Files ===" -ForegroundColor Cyan
Write-Host ""

if ($AllDrives) {
    $paths = Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Free -gt 0 } | Select-Object -ExpandProperty Root
    Write-Host "Searching all drives: $($paths -join ', ')" -ForegroundColor Yellow
} else {
    $paths = @($SearchPath)
    Write-Host "Searching in: $SearchPath" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "File extensions: .txt, .md, .log" -ForegroundColor Yellow
Write-Host ""

$results = @()

foreach ($path in $paths) {
    Write-Host "Scanning $path..." -ForegroundColor Gray
    
    try {
        $files = Get-ChildItem -Path $path -Recurse -File -ErrorAction SilentlyContinue |
            Where-Object { $_.Extension -in @('.txt', '.md', '.log') }
        
        $results += $files
    } catch {
        Write-Host "  Skipped (access denied or error)" -ForegroundColor DarkGray
    }
}

Write-Host ""
Write-Host "=== Results ===" -ForegroundColor Cyan
Write-Host ""

# Display files grouped by extension
$results | Group-Object Extension | ForEach-Object {
    Write-Host "$($_.Name) files ($($_.Count)):" -ForegroundColor Green
    $_.Group | Select-Object FullName | Format-Table -AutoSize
}

Write-Host ""
Write-Host "=== Summary ===" -ForegroundColor Cyan
Write-Host "Total files found: $($results.Count)" -ForegroundColor Green

# Export to file
$outputFile = "text-files-list.txt"
$results | Select-Object FullName, Length, LastWriteTime | 
    Export-Csv -Path $outputFile -NoTypeInformation
Write-Host "Full list exported to: $outputFile" -ForegroundColor Yellow
