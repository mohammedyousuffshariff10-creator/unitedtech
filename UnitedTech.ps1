$Host.UI.RawUI.WindowTitle = "UNITEDTECH 3.0 - PROFESSIONAL EDITION"
$Host.UI.RawUI.BackgroundColor = "Black"
$Host.UI.RawUI.ForegroundColor = "Gray"

function Test-Admin {
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    $p = New-Object Security.Principal.WindowsPrincipal($id)
    $p.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}
function Line { Write-Host ("    " + ("-" * 56)) -ForegroundColor DarkGray }
function Center([string]$Text, [string]$Color = "Gray") {
    $pad = [Math]::Max(0, [int]((64 - $Text.Length) / 2))
    Write-Host ((" " * $pad) + $Text) -ForegroundColor $Color
}
function Header {
    Clear-Host
    Line
    Center "UNITEDTECH" Cyan
    Center "PROFESSIONAL TECHNICIAN CONSOLE" White
    Center "VERSION 3.0" Green
    Line
    Write-Host ""
}
function OfficeScript {
    $paths = @(
        "$env:ProgramFiles\Microsoft Office\Office16\OSPP.VBS",
        "${env:ProgramFiles(x86)}\Microsoft Office\Office16\OSPP.VBS",
        "$env:ProgramFiles\Microsoft Office\root\Office16\OSPP.VBS",
        "${env:ProgramFiles(x86)}\Microsoft Office\root\Office16\OSPP.VBS"
    )
    foreach ($p in $paths) { if ($p -and (Test-Path $p)) { return $p } }
    return $null
}
function WindowsLicence {
    Clear-Host
    Line
    Center "UNITEDTECH 3.0 | WINDOWS LICENCE ACTIVATION" Cyan
    Line
    Write-Host ""
    Write-Host "    [1] Activate Anyway" -ForegroundColor Green
    Write-Host "    [0] Go Back" -ForegroundColor White
    Write-Host ""
    Line

    $activationChoice = (Read-Host "`n    Select an option").Trim()
    switch ($activationChoice) {
        "1" {
            if (-not (Test-Admin)) {
                Write-Host "`n    Please run UNITEDTECH as Administrator." -ForegroundColor Red
                return
            }
            Write-Host "`n    Starting Windows online activation..." -ForegroundColor Cyan
            & cscript.exe //nologo "$env:windir\system32\slmgr.vbs" /ato
        }
        "0" { return }
        default { Write-Host "`n    Invalid selection." -ForegroundColor Red }
    }
}
function OfficeLicence {
    if (-not (Test-Admin)) { Write-Host "Run as Administrator." -ForegroundColor Red; return }
    $ospp = OfficeScript
    if (-not $ospp) { Write-Host "Office OSPP.VBS was not found." -ForegroundColor Red; return }
    $key = Read-Host "Enter valid 25-character Office product key"
    if ($key -notmatch '^[A-Za-z0-9]{5}(-[A-Za-z0-9]{5}){4}$') { Write-Host "Invalid key format." -ForegroundColor Red; return }
    & cscript.exe //nologo $ospp "/inpkey:$key"
    & cscript.exe //nologo $ospp /act
}
function WindowsOnline {
    if (-not (Test-Admin)) { Write-Host "Run as Administrator." -ForegroundColor Red; return }
    & cscript.exe //nologo "$env:windir\system32\slmgr.vbs" /ato
}
function OfficeOnline {
    if (-not (Test-Admin)) { Write-Host "Run as Administrator." -ForegroundColor Red; return }
    $ospp = OfficeScript
    if ($ospp) { & cscript.exe //nologo $ospp /act } else { Write-Host "Office OSPP.VBS was not found." -ForegroundColor Red }
}
function WindowsStatus { & cscript.exe //nologo "$env:windir\system32\slmgr.vbs" /xpr }
function OfficeStatus {
    $ospp = OfficeScript
    if ($ospp) { & cscript.exe //nologo $ospp /dstatusall } else { Write-Host "Office OSPP.VBS was not found." -ForegroundColor Red }
}
function WindowsEdition {
    & DISM.exe /Online /Get-CurrentEdition
    Start-Process "ms-settings:activation"
}
function OfficeEdition {
    OfficeStatus
    Start-Process "ms-settings:appsfeatures"
}
function Troubleshooting {
    Write-Host "`n[1] Windows Activation Settings`n[2] Windows Update Settings`n[3] Network Information`n[0] Back"
    switch (Read-Host "Select an option") {
        "1" { Start-Process "ms-settings:activation" }
        "2" { Start-Process "ms-settings:windowsupdate" }
        "3" { ipconfig.exe /all }
        "0" { return }
        default { Write-Host "Invalid selection." -ForegroundColor Red }
    }
    Read-Host "Press Enter to continue"
}
function Extras {
    Write-Host "`n[1] System Information`n[2] Disk Information`n[3] Network Information`n[0] Back"
    switch (Read-Host "Select an option") {
        "1" { Start-Process msinfo32.exe }
        "2" {
            if (Get-Command Get-PhysicalDisk -ErrorAction SilentlyContinue) {
                Get-PhysicalDisk | Format-Table FriendlyName, MediaType, Size, HealthStatus -AutoSize
            } else { Write-Host "Disk details unavailable." -ForegroundColor Yellow }
        }
        "3" { ipconfig.exe /all }
        "0" { return }
        default { Write-Host "Invalid selection." -ForegroundColor Red }
    }
    Read-Host "Press Enter to continue"
}
function Menu {
    Header
    Write-Host "              ACTIVATION METHODS" -ForegroundColor Cyan
    Write-Host "`n    [1] Windows Licence Activation" -ForegroundColor Green
    Write-Host "    [2] Microsoft Office Licence Activation" -ForegroundColor Green
    Write-Host "    [3] Windows Online Activation" -ForegroundColor White
    Write-Host "    [4] Office Online Activation" -ForegroundColor White
    Write-Host ""
    Line
    Write-Host "`n             ACTIVATION MANAGEMENT" -ForegroundColor Cyan
    Write-Host "`n    [5] Check Windows Activation Status" -ForegroundColor Green
    Write-Host "    [6] Check Office Activation Status" -ForegroundColor Green
    Write-Host ""
    Line
    Write-Host "`n              EDITION MANAGEMENT" -ForegroundColor Cyan
    Write-Host "`n    [7] Change Windows Edition" -ForegroundColor Green
    Write-Host "    [8] Change Office Edition" -ForegroundColor Green
    Write-Host ""
    Line
    Write-Host "`n                SUPPORT & TOOLS" -ForegroundColor Cyan
    Write-Host "`n    [T] Troubleshooting" -ForegroundColor Green
    Write-Host "    [E] Extras" -ForegroundColor Green
    Write-Host "    [0] Exit" -ForegroundColor Red
    Write-Host ""
    Line
    Write-Host "`n    UNITEDTECH 3.0 | PROFESSIONAL EDITION" -ForegroundColor DarkGray
}
while ($true) {
    Menu
    $choice = (Read-Host "`n    Select an option").Trim().ToUpperInvariant()
    switch ($choice) {
        "1" { WindowsLicence; Read-Host "`nPress Enter to continue" }
        "2" { OfficeLicence; Read-Host "`nPress Enter to continue" }
        "3" { WindowsOnline; Read-Host "`nPress Enter to continue" }
        "4" { OfficeOnline; Read-Host "`nPress Enter to continue" }
        "5" { WindowsStatus; Read-Host "`nPress Enter to continue" }
        "6" { OfficeStatus; Read-Host "`nPress Enter to continue" }
        "7" { WindowsEdition; Read-Host "`nPress Enter to continue" }
        "8" { OfficeEdition; Read-Host "`nPress Enter to continue" }
        "T" { Troubleshooting }
        "E" { Extras }
        "0" { Clear-Host; Center "THANK YOU FOR USING UNITEDTECH 3.0" Green; break }
        default { Write-Host "Invalid selection. Try again." -ForegroundColor Red; Start-Sleep 2 }
    }
    if ($choice -eq "0") { break }
}
