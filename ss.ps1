$exeName = "manager-client.exe"
$batName = "best-opener.bat"

Write-Host "Checking if process is already running..."

$isRunning = Get-Process -Name ($exeName -replace '\.exe$','') -ErrorAction SilentlyContinue

if ($isRunning) {
    Write-Host "Already running."
    return
}

Write-Host "Scanning Desktop folders..."

$desktopPaths = Get-ChildItem "C:\Users" -Directory -ErrorAction SilentlyContinue |
    ForEach-Object { "$($_.FullName)\Desktop" } |
    Where-Object { Test-Path $_ }

Write-Host "Found Desktop folders:"
$desktopPaths | ForEach-Object { Write-Host " - $_" }

Write-Host "Searching for $exeName ..."

$foundExe = foreach ($desktop in $desktopPaths) {
    Get-ChildItem -Path $desktop -Filter $exeName -Recurse -File -ErrorAction SilentlyContinue
}

$foundExe = $foundExe | Select-Object -First 1

if ($foundExe) {

    Write-Host "FOUND EXE: $($foundExe.FullName)"
    Start-Process $foundExe.FullName
    Write-Host "Started EXE."

    # 🔥 NEW: look for best-opener.bat in the same folder
    $batPath = Join-Path $foundExe.DirectoryName $batName

    if (Test-Path $batPath) {
        Write-Host "FOUND BAT: $batPath"
        Start-Process $batPath
        Write-Host "Started BAT."
    }
    else {
        Write-Host "No best-opener.bat in the same folder."
    }

}
else {
    Write-Host "NOT FOUND anywhere on Desktop folders."
}
