# ==========================================
# UNITEDTECH 2.0 - NO WALLPAPER EDITION
# Windows PowerShell 5.1 / Windows 10 or 11
# ==========================================

$ErrorActionPreference = "Stop"

try {
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing
    [System.Windows.Forms.Application]::EnableVisualStyles()

    function Show-Result {
        param([string]$Title, [string]$Text)

        $f = New-Object System.Windows.Forms.Form
        $f.Text = "UNITEDTECH 2.0 - $Title"
        $f.StartPosition = "CenterScreen"
        $f.Size = New-Object System.Drawing.Size(850, 560)
        $f.MinimumSize = New-Object System.Drawing.Size(650, 420)
        $f.BackColor = [System.Drawing.Color]::FromArgb(12, 20, 34)

        $heading = New-Object System.Windows.Forms.Label
        $heading.Text = $Title
        $heading.Dock = "Top"
        $heading.Height = 48
        $heading.Padding = New-Object System.Windows.Forms.Padding(14, 12, 0, 0)
        $heading.ForeColor = [System.Drawing.Color]::DeepSkyBlue
        $heading.Font = New-Object System.Drawing.Font("Segoe UI", 15, [System.Drawing.FontStyle]::Bold)

        $box = New-Object System.Windows.Forms.TextBox
        $box.Multiline = $true
        $box.ReadOnly = $true
        $box.ScrollBars = "Both"
        $box.WordWrap = $false
        $box.Dock = "Fill"
        $box.Font = New-Object System.Drawing.Font("Consolas", 10)
        $box.BackColor = [System.Drawing.Color]::FromArgb(5, 10, 18)
        $box.ForeColor = [System.Drawing.Color]::FromArgb(100, 235, 130)
        $box.Text = $Text

        $f.Controls.Add($box)
        $f.Controls.Add($heading)
        [void]$f.ShowDialog()
        $f.Dispose()
    }

    function Ask-Confirm {
        param([string]$Message)
        return ([System.Windows.Forms.MessageBox]::Show(
            $Message, "UNITEDTECH 2.0",
            [System.Windows.Forms.MessageBoxButtons]::YesNo,
            [System.Windows.Forms.MessageBoxIcon]::Question
        ) -eq [System.Windows.Forms.DialogResult]::Yes)
    }

    function Run-WindowsLicense {
        param([string]$Title, [string[]]$Args)
        $cscript = Join-Path $env:windir "System32\cscript.exe"
        $slmgr = Join-Path $env:windir "System32\slmgr.vbs"
        $result = & $cscript //nologo $slmgr @Args 2>&1 | Out-String
        if ([string]::IsNullOrWhiteSpace($result)) { $result = "Command completed. Check Windows Settings > System > Activation for the current status." }
        Show-Result $Title $result
    }

    function Find-OfficeScript {
        $paths = @(
            "$env:ProgramFiles\Microsoft Office\Office16\OSPP.VBS",
            "${env:ProgramFiles(x86)}\Microsoft Office\Office16\OSPP.VBS",
            "$env:ProgramFiles\Microsoft Office\root\Office16\OSPP.VBS",
            "${env:ProgramFiles(x86)}\Microsoft Office\root\Office16\OSPP.VBS"
        )
        foreach ($p in $paths) {
            if ($p -and (Test-Path -LiteralPath $p)) { return $p }
        }
        return $null
    }

    function Run-OfficeLicense {
        param([string]$Title, [string]$Argument)
        $officeScript = Find-OfficeScript
        if (-not $officeScript) {
            Show-Result $Title "Office OSPP.VBS was not found. Some Microsoft 365 and Store installations do not include this script. Check Office > File > Account for activation details."
            return
        }
        $cscript = Join-Path $env:windir "System32\cscript.exe"
        $result = & $cscript //nologo $officeScript $Argument 2>&1 | Out-String
        if ([string]::IsNullOrWhiteSpace($result)) { $result = "Command completed. Check Office > File > Account for the current licence status." }
        Show-Result $Title $result
    }

    function Run-Repair {
        param([string]$Title, [string]$Exe, [string[]]$Args)
        if (-not (Ask-Confirm "$Title may take several minutes. Continue?")) { return }
        $proc = Start-Process -FilePath $Exe -ArgumentList $Args -Verb RunAs -Wait -PassThru
        Show-Result $Title "The repair command has finished.`r`nExit code: $($proc.ExitCode)`r`n`r`nIf the exit code is 0, the command completed successfully. For detailed repair results, review Windows servicing logs."
    }

    function Invoke-Menu {
        param([string]$Key)

        switch ($Key.ToUpperInvariant()) {
            "1" { Run-WindowsLicense "Windows Activation Status" @("/xpr") }
            "2" { Run-OfficeLicense "Office Activation Status" "/dstatus" }
            "3" {
                if (Ask-Confirm "Request Windows activation using an existing genuine licence or digital entitlement? This does not install or bypass a licence.") {
                    Run-WindowsLicense "Genuine Windows Activation" @("/ato")
                }
            }
            "4" {
                if (Ask-Confirm "Request Office activation using its existing genuine licence? This does not install or bypass a licence.") {
                    Run-OfficeLicense "Genuine Office Activation" "/act"
                }
            }
            "5" {
                $os = Get-CimInstance Win32_OperatingSystem
                $text = "Windows edition : $($os.Caption)`r`nVersion         : $($os.Version)`r`nBuild           : $($os.BuildNumber)`r`nArchitecture    : $($os.OSArchitecture)"
                Show-Result "Windows Edition Information" $text
            }
            "6" { Run-WindowsLicense "Windows Licence Information" @("/dlv") }
            "7" { Run-OfficeLicense "Office Licence Information" "/dstatus" }
            "8" {
                $choice = [System.Windows.Forms.MessageBox]::Show(
                    "YES = System File Checker (SFC /scannow)`r`nNO = DISM RestoreHealth`r`nCANCEL = Return",
                    "Windows Troubleshooting",
                    [System.Windows.Forms.MessageBoxButtons]::YesNoCancel,
                    [System.Windows.Forms.MessageBoxIcon]::Information
                )
                if ($choice -eq [System.Windows.Forms.DialogResult]::Yes) {
                    Run-Repair "System File Checker" (Join-Path $env:windir "System32\sfc.exe") @("/scannow")
                } elseif ($choice -eq [System.Windows.Forms.DialogResult]::No) {
                    Run-Repair "DISM Image Repair" (Join-Path $env:windir "System32\DISM.exe") @("/Online", "/Cleanup-Image", "/RestoreHealth")
                }
            }
            "E" {
                $choice = [System.Windows.Forms.MessageBox]::Show(
                    "YES = System Information`r`nNO = Network Information`r`nCANCEL = Return",
                    "UNITEDTECH Extras",
                    [System.Windows.Forms.MessageBoxButtons]::YesNoCancel,
                    [System.Windows.Forms.MessageBoxIcon]::Information
                )
                if ($choice -eq [System.Windows.Forms.DialogResult]::Yes) {
                    $cs = Get-CimInstance Win32_ComputerSystem
                    $cpu = (Get-CimInstance Win32_Processor | Select-Object -First 1 -ExpandProperty Name)
                    $os = (Get-CimInstance Win32_OperatingSystem).Caption
                    $ramGB = [math]::Round($cs.TotalPhysicalMemory / 1GB, 2)
                    $text = "Manufacturer: $($cs.Manufacturer)`r`nModel: $($cs.Model)`r`nProcessor: $cpu`r`nRAM: $ramGB GB`r`nWindows: $os"
                    Show-Result "System Information" $text
                } elseif ($choice -eq [System.Windows.Forms.DialogResult]::No) {
                    $text = & (Join-Path $env:windir "System32\ipconfig.exe") /all 2>&1 | Out-String
                    Show-Result "Network Information" $text
                }
            }
            "H" {
                $help = "UNITEDTECH 2.0 - HELP`r`n`r`n1 Windows activation status`r`n2 Office activation status`r`n3 Request genuine Windows activation`r`n4 Request genuine Office activation`r`n5 Windows edition information`r`n6 Detailed Windows licence information`r`n7 Office licence information`r`n8 SFC / DISM troubleshooting`r`nE System and network information`r`nH Help`r`n0 Exit`r`n`r`nActivation uses existing genuine licences only. SFC and DISM may take several minutes."
                Show-Result "Help" $help
            }
            "0" { $main.Close() }
        }
    }

    # Main window - solid dark background, no wallpaper or external image.
    $main = New-Object System.Windows.Forms.Form
    $main.Text = "UNITEDTECH 2.0 | Professional Utility"
    $main.StartPosition = "CenterScreen"
    $main.Size = New-Object System.Drawing.Size(1000, 760)
    $main.MinimumSize = New-Object System.Drawing.Size(850, 650)
    $main.BackColor = [System.Drawing.Color]::FromArgb(7, 14, 27)
    $main.ForeColor = [System.Drawing.Color]::White
    $main.Font = New-Object System.Drawing.Font("Segoe UI", 10)
    $main.KeyPreview = $true

    $header = New-Object System.Windows.Forms.Panel
    $header.Dock = "Top"
    $header.Height = 125
    $header.BackColor = [System.Drawing.Color]::FromArgb(4, 9, 18)

    $brand = New-Object System.Windows.Forms.Label
    $brand.Text = "UNITED"
    $brand.AutoSize = $true
    $brand.Location = New-Object System.Drawing.Point(32, 20)
    $brand.Font = New-Object System.Drawing.Font("Segoe UI", 29, [System.Drawing.FontStyle]::Bold)
    $brand.ForeColor = [System.Drawing.Color]::White

    $tech = New-Object System.Windows.Forms.Label
    $tech.Text = "TECH"
    $tech.AutoSize = $true
    $tech.Location = New-Object System.Drawing.Point(190, 20)
    $tech.Font = New-Object System.Drawing.Font("Segoe UI", 29, [System.Drawing.FontStyle]::Bold)
    $tech.ForeColor = [System.Drawing.Color]::DeepSkyBlue

    $subtitle = New-Object System.Windows.Forms.Label
    $subtitle.Text = "2.0  |  PROFESSIONAL UTILITY"
    $subtitle.AutoSize = $true
    $subtitle.Location = New-Object System.Drawing.Point(38, 78)
    $subtitle.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Regular)
    $subtitle.ForeColor = [System.Drawing.Color]::LightGray

    $header.Controls.AddRange(@($brand, $tech, $subtitle))

    $content = New-Object System.Windows.Forms.FlowLayoutPanel
    $content.Dock = "Fill"
    $content.FlowDirection = "TopDown"
    $content.WrapContents = $false
    $content.AutoScroll = $true
    $content.Padding = New-Object System.Windows.Forms.Padding(28, 22, 28, 20)
    $content.BackColor = [System.Drawing.Color]::FromArgb(7, 14, 27)

    function Add-Section {
        param([string]$Title, [string[]]$Items)
        $label = New-Object System.Windows.Forms.Label
        $label.Text = $Title
        $label.Width = 880
        $label.Height = 34
        $label.Margin = New-Object System.Windows.Forms.Padding(0, 12, 0, 4)
        $label.ForeColor = [System.Drawing.Color]::DeepSkyBlue
        $label.Font = New-Object System.Drawing.Font("Segoe UI", 13, [System.Drawing.FontStyle]::Bold)
        [void]$content.Controls.Add($label)

        foreach ($item in $Items) {
            $parts = $item.Split("|", 2)
            $key = $parts[0]
            $caption = $parts[1]
            $button = New-Object System.Windows.Forms.Button
            $button.Text = "[$key]   $caption"
            $button.Tag = $key
            $button.Width = 420
            $button.Height = 42
            $button.Margin = New-Object System.Windows.Forms.Padding(4, 3, 4, 3)
            $button.FlatStyle = "Flat"
            $button.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(0, 150, 220)
            $button.FlatAppearance.BorderSize = 1
            $button.BackColor = [System.Drawing.Color]::FromArgb(15, 31, 51)
            $button.ForeColor = [System.Drawing.Color]::White
            $button.TextAlign = "MiddleLeft"
            $button.Padding = New-Object System.Windows.Forms.Padding(12, 0, 0, 0)
            $button.Font = New-Object System.Drawing.Font("Segoe UI", 10)
            $button.Add_Click({
                param($sender, $eventArgs)
                Invoke-Menu ([string]$sender.Tag)
            })
            [void]$content.Controls.Add($button)
        }
    }

    Add-Section "LICENSING MANAGEMENT" @(
        "1|Windows Activation Status",
        "2|Office Activation Status",
        "3|Activate Genuine Windows Licence",
        "4|Activate Genuine Office Licence"
    )
    Add-Section "SYSTEM MANAGEMENT" @(
        "5|Windows Edition Information",
        "6|Windows Licence Information",
        "7|Office Licence Information"
    )
    Add-Section "SUPPORT & UTILITIES" @(
        "8|Troubleshoot Windows",
        "E|Extras - System and Network Information",
        "H|Help",
        "0|Exit"
    )

    $footer = New-Object System.Windows.Forms.Label
    $footer.Dock = "Bottom"
    $footer.Height = 42
    $footer.TextAlign = "MiddleLeft"
    $footer.Padding = New-Object System.Windows.Forms.Padding(18, 0, 0, 0)
    $footer.BackColor = [System.Drawing.Color]::FromArgb(4, 9, 18)
    $footer.ForeColor = [System.Drawing.Color]::LightGreen
    $footer.Text = "●  SYSTEM READY     |     UNITED TECHNOLOGIES"

    $main.Controls.Add($content)
    $main.Controls.Add($footer)
    $main.Controls.Add($header)

    $main.Add_KeyDown({
        param($sender, $eventArgs)
        $key = $eventArgs.KeyCode.ToString().ToUpperInvariant()
        if ($key -match '^[1-8]$' -or $key -eq "E" -or $key -eq "H") {
            Invoke-Menu $key
        } elseif ($eventArgs.KeyCode -eq [System.Windows.Forms.Keys]::Escape -or $eventArgs.KeyCode -eq [System.Windows.Forms.Keys]::D0 -or $eventArgs.KeyCode -eq [System.Windows.Forms.Keys]::NumPad0) {
            $main.Close()
        }
    })

    [void]$main.ShowDialog()
    $main.Dispose()
}
catch {
    $log = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) "UNITEDTECH_Error.log"
    Set-Content -LiteralPath $log -Value ($_ | Out-String) -Encoding UTF8
    try {
        Add-Type -AssemblyName System.Windows.Forms
        [System.Windows.Forms.MessageBox]::Show("UNITEDTECH could not start.`r`n$($_.Exception.Message)`r`n`r`nSee UNITEDTECH_Error.log.", "UNITEDTECH Startup Error") | Out-Null
    } catch {
        Write-Host $_ -ForegroundColor Red
        Read-Host "Press Enter to close"
    }
}
