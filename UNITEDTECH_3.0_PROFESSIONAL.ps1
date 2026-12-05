# ============================================================
# UNITEDTECH 3.0 - KEYBOARD EDITION
# Windows PowerShell 5.1 | Windows 10 / 11
# Personal technician utility. No wallpaper or mouse controls.
# ============================================================

$ErrorActionPreference = 'Continue'
$Host.UI.RawUI.WindowTitle = 'UNITEDTECH | PROFESSIONAL TECHNICIAN CONSOLE | v3.0'

function Write-Rule {
    Write-Host ('  ' + ('=' * $sixty)) -ForegroundColor DarkCyan
}

# Keep the separator width in one place without relying on external modules.
$sixty = 60

function Pause-Menu {
    Write-Host ''
    [void](Read-Host 'Press ENTER to return to the main menu')
}

function Test-IsAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Get-OfficeScript {
    $candidates = @(
        (Join-Path $env:ProgramFiles 'Microsoft Office\Office16\OSPP.VBS'),
        (Join-Path $env:ProgramFiles 'Microsoft Office\root\Office16\OSPP.VBS'),
        (Join-Path ${env:ProgramFiles(x86)} 'Microsoft Office\Office16\OSPP.VBS'),
        (Join-Path ${env:ProgramFiles(x86)} 'Microsoft Office\root\Office16\OSPP.VBS')
    )

    foreach ($candidate in $candidates) {
        if ($candidate -and (Test-Path -LiteralPath $candidate)) {
            return $candidate
        }
    }
    return $null
}

function Show-CommandOutput {
    param(
        [Parameter(Mandatory = $true)][string]$Title,
        [Parameter(Mandatory = $true)][scriptblock]$Command
    )

    Clear-Host
    Write-Host ''
    Write-Host "  $Title" -ForegroundColor Cyan
    Write-Rule
    Write-Host ''
    try {
        & $Command
    }
    catch {
        Write-Host "Operation failed: $($_.Exception.Message)" -ForegroundColor Red
    }
    Pause-Menu
}

function Show-MainMenu {
    Clear-Host
    Write-Host ''
    Write-Host '  +====================================================================+' -ForegroundColor DarkCyan
    Write-Host '  |                                                                    |' -ForegroundColor DarkCyan
    Write-Host '  |                         UNITEDTECH                                 |' -ForegroundColor Cyan
    Write-Host '  |                 PROFESSIONAL TECHNICIAN CONSOLE                    |' -ForegroundColor White
    Write-Host '  |                                                                    |' -ForegroundColor DarkCyan
    Write-Host '  |                         VERSION 3.0                                |' -ForegroundColor Gray
    Write-Host '  +====================================================================+' -ForegroundColor DarkCyan
    Write-Host ''
    Write-Host '  WINDOWS MANAGEMENT  |  DIAGNOSTICS  |  LICENSING' -ForegroundColor Gray
    Write-Host ''
    Write-Host '  LICENSING MANAGEMENT' -ForegroundColor Cyan
    Write-Host '  [1] Windows Activation Status' -ForegroundColor Green
    Write-Host '  [2] Office Activation Status' -ForegroundColor Green
    Write-Host '  [3] Activate Existing Genuine Windows Licence' -ForegroundColor White
    Write-Host '  [4] Activate Existing Genuine Office Licence' -ForegroundColor White
    Write-Host ''
    Write-Host '  SYSTEM MANAGEMENT' -ForegroundColor Cyan
    Write-Host '  [5] Windows Edition Information' -ForegroundColor Green
    Write-Host '  [6] Windows Licence Information' -ForegroundColor Green
    Write-Host '  [7] Office Licence Information' -ForegroundColor Green
    Write-Host ''
    Write-Host '  SUPPORT & UTILITIES' -ForegroundColor Cyan
    Write-Host '  [8] Windows Troubleshooting' -ForegroundColor Green
    Write-Host '  [E] Extras' -ForegroundColor Green
    Write-Host '  [H] Help' -ForegroundColor Green
    Write-Host '  [0] Exit' -ForegroundColor Red
    Write-Host ''
    Write-Host '  --------------------------------------------------------------------' -ForegroundColor DarkCyan
    if (Test-IsAdministrator) {
        Write-Host '  SESSION: ADMINISTRATOR' -ForegroundColor Green
    }
    else {
        Write-Host '  SESSION: STANDARD USER - Some repair tasks may require Administrator' -ForegroundColor Yellow
    }
    Write-Host ''
}

function Show-WindowsStatus {
    Show-CommandOutput -Title 'WINDOWS ACTIVATION STATUS' -Command {
        & cscript.exe //nologo (Join-Path $env:windir 'System32\slmgr.vbs') /xpr
    }
}

function Show-OfficeStatus {
    Show-CommandOutput -Title 'OFFICE ACTIVATION STATUS' -Command {
        $office = Get-OfficeScript
        if ($office) {
            & cscript.exe //nologo $office /dstatus
        }
        else {
            Write-Host 'Office licensing script (OSPP.VBS) was not found.' -ForegroundColor Yellow
            Write-Host 'This can happen with Microsoft Store or some Microsoft 365 installations.' -ForegroundColor Gray
        }
    }
}

function Activate-WindowsLicence {
    Clear-Host
    Write-Host '  ACTIVATE EXISTING GENUINE WINDOWS LICENCE' -ForegroundColor Cyan
    Write-Rule
    Write-Host '  This asks Windows to activate using a licence already installed' -ForegroundColor Gray
    Write-Host '  on this device. It does not provide or install a licence key.' -ForegroundColor Gray
    Write-Host ''
    $confirm = Read-Host '  Continue? Type Y to confirm'
    if ($confirm -match '^(Y|YES)$') {
        & cscript.exe //nologo (Join-Path $env:windir 'System32\slmgr.vbs') /ato
    }
    else {
        Write-Host '  Cancelled.' -ForegroundColor Yellow
    }
    Pause-Menu
}

function Activate-OfficeLicence {
    Clear-Host
    Write-Host '  ACTIVATE EXISTING GENUINE OFFICE LICENCE' -ForegroundColor Cyan
    Write-Rule
    Write-Host '  This asks Office to activate using a valid licence already' -ForegroundColor Gray
    Write-Host '  installed for this Office product.' -ForegroundColor Gray
    Write-Host ''
    $office = Get-OfficeScript
    if (-not $office) {
        Write-Host 'Office licensing script (OSPP.VBS) was not found.' -ForegroundColor Yellow
    }
    else {
        $confirm = Read-Host '  Continue? Type Y to confirm'
        if ($confirm -match '^(Y|YES)$') {
            & cscript.exe //nologo $office /act
        }
        else {
            Write-Host '  Cancelled.' -ForegroundColor Yellow
        }
    }
    Pause-Menu
}

function Show-WindowsEdition {
    Show-CommandOutput -Title 'WINDOWS EDITION INFORMATION' -Command {
        Get-CimInstance -ClassName Win32_OperatingSystem |
            Format-List Caption, Version, BuildNumber, OSArchitecture
    }
}

function Show-WindowsLicenceInfo {
    Show-CommandOutput -Title 'WINDOWS LICENCE INFORMATION' -Command {
        & cscript.exe //nologo (Join-Path $env:windir 'System32\slmgr.vbs') /dlv
    }
}

function Show-OfficeLicenceInfo {
    Show-CommandOutput -Title 'OFFICE LICENCE INFORMATION' -Command {
        $office = Get-OfficeScript
        if ($office) {
            & cscript.exe //nologo $office /dstatus
        }
        else {
            Write-Host 'Office licensing script (OSPP.VBS) was not found.' -ForegroundColor Yellow
        }
    }
}

function Show-TroubleshootingMenu {
    do {
        Clear-Host
        Write-Host '  WINDOWS TROUBLESHOOTING' -ForegroundColor Cyan
        Write-Rule
        Write-Host '  [1] System File Checker (SFC /scannow)' -ForegroundColor Green
        Write-Host '  [2] DISM image health repair' -ForegroundColor Green
        Write-Host '  [3] DISM quick health check' -ForegroundColor Green
        Write-Host '  [0] Return to main menu' -ForegroundColor Red
        Write-Host ''
        $tool = (Read-Host '  Select an option').Trim().ToUpperInvariant()

        switch ($tool) {
            '1' {
                Show-CommandOutput -Title 'SYSTEM FILE CHECKER' -Command {
                    if (-not (Test-IsAdministrator)) {
                        Write-Host 'Administrator rights are recommended. Reopen UNITEDTECH as Administrator.' -ForegroundColor Yellow
                    }
                    else {
                        & sfc.exe /scannow
                    }
                }
            }
            '2' {
                Show-CommandOutput -Title 'DISM RESTORE HEALTH' -Command {
                    if (-not (Test-IsAdministrator)) {
                        Write-Host 'Administrator rights are required. Reopen UNITEDTECH as Administrator.' -ForegroundColor Yellow
                    }
                    else {
                        & DISM.exe /Online /Cleanup-Image /RestoreHealth
                    }
                }
            }
            '3' {
                Show-CommandOutput -Title 'DISM CHECK HEALTH' -Command {
                    & DISM.exe /Online /Cleanup-Image /CheckHealth
                }
            }
            '0' { break }
            default {
                Write-Host '  Invalid selection. Choose 1, 2, 3 or 0.' -ForegroundColor Red
                Start-Sleep -Seconds 1
            }
        }
    } while ($tool -ne '0')
}

function Show-ExtrasMenu {
    do {
        Clear-Host
        Write-Host '  UNITEDTECH EXTRAS' -ForegroundColor Cyan
        Write-Rule
        Write-Host '  [1] System Information' -ForegroundColor Green
        Write-Host '  [2] Network Information' -ForegroundColor Green
        Write-Host '  [0] Return to main menu' -ForegroundColor Red
        Write-Host ''
        $extra = (Read-Host '  Select an option').Trim().ToUpperInvariant()

        switch ($extra) {
            '1' {
                Show-CommandOutput -Title 'SYSTEM INFORMATION' -Command {
                    Get-ComputerInfo |
                        Select-Object CsManufacturer, CsModel, CsName, CsProcessors,
                            WindowsProductName, WindowsVersion, OsArchitecture |
                        Format-List
                    try {
                        $ram = (Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory
                        'Installed RAM: {0:N2} GB' -f ($ram / 1GB)
                    }
                    catch { }
                }
            }
            '2' {
                Show-CommandOutput -Title 'NETWORK INFORMATION' -Command {
                    & ipconfig.exe /all
                }
            }
            '0' { break }
            default {
                Write-Host '  Invalid selection. Choose 1, 2 or 0.' -ForegroundColor Red
                Start-Sleep -Seconds 1
            }
        }
    } while ($extra -ne '0')
}

function Show-Help {
    Show-CommandOutput -Title 'UNITEDTECH HELP' -Command {
        Write-Host 'Use your keyboard to choose an option from the menu.' -ForegroundColor Gray
        Write-Host 'Enter 1-8 for the main tools, E for Extras, H for Help, or 0 to exit.' -ForegroundColor Gray
        Write-Host 'Activation options only use a genuine licence already available to Windows or Office.' -ForegroundColor Gray
        Write-Host 'SFC and DISM repair operations may require Administrator access.' -ForegroundColor Gray
        Write-Host 'No mouse clicks are required.' -ForegroundColor Gray
    }
}

# Main keyboard-only loop
$running = $true
while ($running) {
    Show-MainMenu
    $choice = (Read-Host '  Enter your choice [1-8, E, H, 0]').Trim().ToUpperInvariant()

    switch ($choice) {
        '1' { Show-WindowsStatus }
        '2' { Show-OfficeStatus }
        '3' { Activate-WindowsLicence }
        '4' { Activate-OfficeLicence }
        '5' { Show-WindowsEdition }
        '6' { Show-WindowsLicenceInfo }
        '7' { Show-OfficeLicenceInfo }
        '8' { Show-TroubleshootingMenu }
        'E' { Show-ExtrasMenu }
        'H' { Show-Help }
        '0' {
            Clear-Host
            Write-Host ''
            Write-Host '  Thank you for using UNITEDTECH.' -ForegroundColor Cyan
            Write-Host '  Closing application...' -ForegroundColor Gray
            $running = $false
        }
        default {
            Write-Host ''
            Write-Host '  Invalid selection. Please choose 1-8, E, H or 0.' -ForegroundColor Red
            Start-Sleep -Seconds 1
        }
    }
}
