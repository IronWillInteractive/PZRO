#requires -Version 5.1
<#
.SYNOPSIS
  Project REDEMPTION — GUI installer / uninstaller for local mods folder.
#>
param(
    [switch]$Install,
    [switch]$Uninstall
)

if ($Install -and $Uninstall) {
    throw 'Use -Install or -Uninstall, not both.'
}

$script:LockedMode = $null
if ($Install) { $script:LockedMode = 'Install' }
elseif ($Uninstall) { $script:LockedMode = 'Uninstall' }

$script:ProcessExitCode = 0

$ErrorActionPreference = 'Stop'
$script:LogPath = Join-Path $env:TEMP 'RedemptionInstall.log'
$script:RepoRoot = $PSScriptRoot

function Write-BootLog {
    param([string]$Message)
    $line = "[{0}] {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Message
    Add-Content -LiteralPath $script:LogPath -Value $line -Encoding UTF8 -ErrorAction SilentlyContinue
}

Write-BootLog 'INSTALL.ps1 starting'
$script:SourceMod = Join-Path $RepoRoot 'Contents\mods\RedemptionOverhaul'
$script:SourcePlaylist = Join-Path $RepoRoot 'title_background_playlist.txt'
$script:MarkerName = '.redemption_installed.json'
$script:NtfyUrl = 'https://ntfy.sh/mysecret-pzro-install-updates'
$script:DefaultPzHint = 'C:\Program Files (x86)\Steam\steamapps\common\ProjectZomboid'

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

function Send-RedemptionNotify {
    param([string]$Body)
    try {
        $t = Get-Date -Format 'hh:mm:ss tt'
        $payload = "$Body`n`nProject: RedemptionOverhaul`n$t"
        $title = if ($script:LockedMode -eq 'Uninstall') { 'REDEMPTION Uninstall' } else { 'REDEMPTION Install' }
        $null = & curl.exe -H "Title: $title" -d $payload $script:NtfyUrl 2>&1
    }
    catch {
        # Notify failure must not break installer
    }
}

function Write-Log {
    param([string]$Message, [switch]$IsError)
    $line = "[{0}] {1}" -f (Get-Date -Format 'HH:mm:ss'), $Message
    if ($script:LogBox) {
        if ($LogBox.InvokeRequired) {
            $LogBox.Invoke([Action]{
                $LogBox.AppendText($line + [Environment]::NewLine)
                $LogBox.SelectionStart = $LogBox.Text.Length
                $LogBox.ScrollToCaret()
            }) | Out-Null
        }
        else {
            $LogBox.AppendText($line + [Environment]::NewLine)
            $LogBox.SelectionStart = $LogBox.Text.Length
            $LogBox.ScrollToCaret()
        }
    }
    if ($IsError) { Write-Warning $Message }
}

function Test-PzGameRoot {
    param([string]$Path)
    if ([string]::IsNullOrWhiteSpace($Path)) { return $false }
    $p = $Path.Trim().TrimEnd('\')
    if (-not (Test-Path -LiteralPath $p)) { return $false }
    $exes = @('ProjectZomboid64.exe', 'ProjectZomboid32.exe', 'ProjectZomboid.exe')
    foreach ($e in $exes) {
        if (Test-Path -LiteralPath (Join-Path $p $e)) { return $true }
    }
  if ((Test-Path -LiteralPath (Join-Path $p 'media')) -and (Test-Path -LiteralPath (Join-Path $p 'mods'))) {
        return $true
    }
    return $false
}

function Get-DestModPath {
    param([string]$PzRoot)
    Join-Path ($PzRoot.Trim().TrimEnd('\')) 'mods\RedemptionOverhaul'
}

function Read-InstallMarker {
    param([string]$PzRoot)
    $markerPath = Join-Path (Get-DestModPath $PzRoot) $script:MarkerName
    if (-not (Test-Path -LiteralPath $markerPath)) { return $null }
    try {
        return Get-Content -LiteralPath $markerPath -Raw -Encoding UTF8 | ConvertFrom-Json
    }
    catch {
        return $null
    }
}

function Write-InstallMarker {
    param(
        [string]$PzRoot,
        [bool]$PlaylistCopied,
        [string]$PlaylistPath
    )
    $destMod = Get-DestModPath $PzRoot
    $obj = [ordered]@{
        installedAt      = (Get-Date).ToString('o')
        installerVersion = '1'
        pzRoot           = $PzRoot.Trim().TrimEnd('\')
        modFolder        = $destMod
        playlistCopied   = $PlaylistCopied
        playlistPath     = $PlaylistPath
    }
    $json = $obj | ConvertTo-Json -Depth 4
    $markerPath = Join-Path $destMod $script:MarkerName
    Set-Content -LiteralPath $markerPath -Value $json -Encoding UTF8
}

function Set-UiBusy {
    param([bool]$Busy)
    if ($script:Form.InvokeRequired) {
        $Form.Invoke([Action]{ Set-UiBusy -Busy $Busy }) | Out-Null
        return
    }
    if ($script:BtnInstall.Visible) { $BtnInstall.Enabled = -not $Busy }
    if ($script:BtnUninstall.Visible) { $BtnUninstall.Enabled = -not $Busy }
    $BtnBrowse.Enabled = -not $Busy
    $PathBox.Enabled = -not $Busy
    $Progress.Style = if ($Busy) { 'Marquee' } else { 'Blocks' }
    $Progress.MarqueeAnimationSpeed = if ($Busy) { 30 } else { 0 }
}

function Invoke-InstallOperation {
    param([string]$PzRoot)
    $pz = $PzRoot.Trim().TrimEnd('\')
    $destMod = Get-DestModPath $pz

    if (-not (Test-Path -LiteralPath $script:SourceMod)) {
        throw "Source mod folder not found: $script:SourceMod"
    }

    if (Test-Path -LiteralPath $destMod) {
        $ans = $script:Form.Invoke([Func[System.Windows.Forms.DialogResult]]{
            [System.Windows.Forms.MessageBox]::Show(
                "mods\RedemptionOverhaul already exists.`nOverwrite with a fresh copy from this installer?",
                'Confirm overwrite',
                [System.Windows.Forms.MessageBoxButtons]::YesNo,
                [System.Windows.Forms.MessageBoxIcon]::Warning
            )
        })
        if ($ans -ne [System.Windows.Forms.DialogResult]::Yes) {
            Write-Log 'Install cancelled (existing folder kept).'
            return @{ Ok = $false; Cancelled = $true }
        }
        try {
            Write-Log "Removing existing: $destMod"
            Remove-Item -LiteralPath $destMod -Recurse -Force -ErrorAction Stop
        }
        catch {
            throw "Could not remove existing mod folder. Close the game or any programs using those files, then try again. ($($_.Exception.Message))"
        }
    }

    try {
        Write-Log "Copying mod to: $destMod"
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $destMod) | Out-Null
        Copy-Item -LiteralPath $script:SourceMod -Destination $destMod -Recurse -Force -ErrorAction Stop
    }
    catch {
        if (Test-Path -LiteralPath $destMod) {
            Write-Log 'Copy failed — destination may be incomplete. Review the folder before retrying.' -IsError
        }
        throw "Copy failed: $($_.Exception.Message)"
    }

    $playlistCopied = $false
    $playlistDest = $null
    $uiDir = Join-Path $pz 'media\ui'
    if (Test-Path -LiteralPath $uiDir) {
        if (Test-Path -LiteralPath $script:SourcePlaylist) {
            try {
                $playlistDest = Join-Path $uiDir 'title_background_playlist.txt'
                Copy-Item -LiteralPath $script:SourcePlaylist -Destination $playlistDest -Force -ErrorAction Stop
                $playlistCopied = $true
                Write-Log "Copied title_background_playlist.txt to media\ui"
            }
            catch {
                Write-Log "Could not copy playlist (access denied or file in use): $($_.Exception.Message)" -IsError
            }
        }
        else {
            Write-Log 'Skipped playlist: source title_background_playlist.txt not found in repo.'
        }
    }
    else {
        Write-Log 'Skipped playlist: media\ui not found under game root.'
    }

    try {
        Write-InstallMarker -PzRoot $pz -PlaylistCopied $playlistCopied -PlaylistPath $playlistDest
        Write-Log 'Wrote install marker (.redemption_installed.json).'
    }
    catch {
        Write-Log "Warning: could not write install marker: $($_.Exception.Message)" -IsError
    }

    Write-Log 'SUCCESS — Restart Project Zomboid. Enable Redemption Overhaul under Mods on the main menu.'
    return @{ Ok = $true; Cancelled = $false }
}

function Invoke-UninstallOperation {
    param([string]$PzRoot)
    $pz = $PzRoot.Trim().TrimEnd('\')
    $destMod = Get-DestModPath $pz
    $marker = Read-InstallMarker -PzRoot $pz

    if (-not $marker -and -not (Test-Path -LiteralPath $destMod)) {
        Write-Log 'Nothing to remove: mod folder and install marker are not present.'
        return @{ Ok = $false; Cancelled = $true }
    }

    if (-not $marker) {
        $ans = $script:Form.Invoke([Func[System.Windows.Forms.DialogResult]]{
            [System.Windows.Forms.MessageBox]::Show(
                "No install marker found at mods\RedemptionOverhaul.`nRemove that folder anyway? (Only choose Yes if this installer put it there.)",
                'Confirm uninstall',
                [System.Windows.Forms.MessageBoxButtons]::YesNo,
                [System.Windows.Forms.MessageBoxIcon]::Warning
            )
        })
        if ($ans -ne [System.Windows.Forms.DialogResult]::Yes) {
            Write-Log 'Uninstall cancelled.'
            return @{ Ok = $false; Cancelled = $true }
        }
    }

    if (Test-Path -LiteralPath $destMod) {
        try {
            Write-Log "Removing mod folder: $destMod"
            Remove-Item -LiteralPath $destMod -Recurse -Force -ErrorAction Stop
        }
        catch {
            throw "Could not remove mod folder: $($_.Exception.Message)"
        }
    }
    else {
        Write-Log 'Mod folder already absent.'
    }

    if ($marker -and $marker.playlistCopied -eq $true -and $marker.playlistPath) {
        $pl = [string]$marker.playlistPath
        if (Test-Path -LiteralPath $pl) {
            try {
                Remove-Item -LiteralPath $pl -Force -ErrorAction Stop
                Write-Log "Removed playlist copy: $pl"
            }
            catch {
                Write-Log "Could not remove playlist copy (may be in use): $($_.Exception.Message)" -IsError
            }
        }
    }

    Write-Log 'Uninstall complete. No other files under your game root were changed by this step.'
    return @{ Ok = $true; Cancelled = $false }
}

# --- GUI ---
$script:Form = New-Object System.Windows.Forms.Form
$Form.Text = 'Project REDEMPTION Installer'
$Form.Size = New-Object System.Drawing.Size(640, 520)
$Form.MinimumSize = New-Object System.Drawing.Size(640, 520)
$Form.StartPosition = 'CenterScreen'
$Form.BackColor = [System.Drawing.Color]::FromArgb(30, 30, 30)
$Form.ForeColor = [System.Drawing.Color]::Gainsboro
$Form.Font = New-Object System.Drawing.Font('Segoe UI', 9)

$LblWelcome = New-Object System.Windows.Forms.Label
$LblWelcome.Text = 'Project REDEMPTION — install or remove the Redemption Overhaul mod in your local mods folder.'
$LblWelcome.AutoSize = $false
$LblWelcome.SetBounds(16, 12, 592, 40)
$LblWelcome.ForeColor = [System.Drawing.Color]::White
$Form.Controls.Add($LblWelcome)

$LblPath = New-Object System.Windows.Forms.Label
$LblPath.Text = 'Project Zomboid game root:'
$LblPath.SetBounds(16, 58, 200, 20)
$Form.Controls.Add($LblPath)

$script:PathBox = New-Object System.Windows.Forms.TextBox
$PathBox.SetBounds(16, 80, 488, 24)
$PathBox.Text = $script:DefaultPzHint
$PathBox.BackColor = [System.Drawing.Color]::FromArgb(45, 45, 48)
$PathBox.ForeColor = [System.Drawing.Color]::White
$PathBox.BorderStyle = 'FixedSingle'
$Form.Controls.Add($PathBox)

$script:BtnBrowse = New-Object System.Windows.Forms.Button
$BtnBrowse.Text = 'Browse…'
$BtnBrowse.SetBounds(512, 78, 96, 28)
$BtnBrowse.FlatStyle = 'Flat'
$BtnBrowse.BackColor = [System.Drawing.Color]::FromArgb(62, 62, 66)
$BtnBrowse.ForeColor = [System.Drawing.Color]::White
$BtnBrowse.Add_Click({
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = 'Select Project Zomboid install folder'
    if (Test-Path -LiteralPath $PathBox.Text.Trim()) { $dlg.SelectedPath = $PathBox.Text.Trim() }
    if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $PathBox.Text = $dlg.SelectedPath
    }
})
$Form.Controls.Add($BtnBrowse)

$LblHint = New-Object System.Windows.Forms.Label
$LblHint.Text = "Example: $script:DefaultPzHint"
$LblHint.SetBounds(16, 108, 592, 18)
$LblHint.ForeColor = [System.Drawing.Color]::Gray
$Form.Controls.Add($LblHint)

$script:BtnInstall = New-Object System.Windows.Forms.Button
$BtnInstall.Text = 'Install'
$BtnInstall.SetBounds(16, 138, 120, 36)
$BtnInstall.BackColor = [System.Drawing.Color]::FromArgb(0, 122, 204)
$BtnInstall.ForeColor = [System.Drawing.Color]::White
$BtnInstall.FlatStyle = 'Flat'
$Form.Controls.Add($BtnInstall)

$script:BtnUninstall = New-Object System.Windows.Forms.Button
$BtnUninstall.Text = 'Uninstall'
$BtnUninstall.SetBounds(144, 138, 120, 36)
$BtnUninstall.BackColor = [System.Drawing.Color]::FromArgb(180, 60, 60)
$BtnUninstall.ForeColor = [System.Drawing.Color]::White
$BtnUninstall.FlatStyle = 'Flat'
$Form.Controls.Add($BtnUninstall)

if ($Install) {
    $BtnUninstall.Visible = $false
    $LblWelcome.Text = 'Install Redemption Overhaul into your local mods folder.'
    $Form.Text = 'Project REDEMPTION — Install'
}
elseif ($Uninstall) {
    $BtnInstall.Visible = $false
    $LblWelcome.Text = 'Remove Redemption Overhaul from your local mods folder.'
    $Form.Text = 'Project REDEMPTION — Uninstall'
}

$script:Progress = New-Object System.Windows.Forms.ProgressBar
$Progress.SetBounds(16, 184, 592, 22)
$Progress.Style = 'Blocks'
$Form.Controls.Add($Progress)

$LblLog = New-Object System.Windows.Forms.Label
$LblLog.Text = 'Status'
$LblLog.SetBounds(16, 214, 80, 20)
$Form.Controls.Add($LblLog)

$script:LogBox = New-Object System.Windows.Forms.TextBox
$LogBox.SetBounds(16, 236, 592, 220)
$LogBox.Multiline = $true
$LogBox.ReadOnly = $true
$LogBox.ScrollBars = 'Vertical'
$LogBox.BackColor = [System.Drawing.Color]::FromArgb(20, 20, 20)
$LogBox.ForeColor = [System.Drawing.Color]::FromArgb(200, 200, 200)
$LogBox.Font = New-Object System.Drawing.Font('Consolas', 9)
$LogBox.BorderStyle = 'FixedSingle'
$Form.Controls.Add($LogBox)

$worker = New-Object System.ComponentModel.BackgroundWorker
$worker.WorkerSupportsCancellation = $false

$worker.Add_DoWork({
    param($sender, $e)
    $args = $e.Argument
    try {
        if ($script:LockedMode -and $args.Mode -ne $script:LockedMode) {
            throw "This launcher is locked to $($script:LockedMode) only."
        }
        if (-not (Test-PzGameRoot $args.PzRoot)) {
            throw 'That folder is not a valid Project Zomboid install. Pick the folder that contains ProjectZomboid64.exe (or media and mods).'
        }
        if ($args.Mode -eq 'Install') {
            $e.Result = @{ Type = 'Install'; Data = (Invoke-InstallOperation -PzRoot $args.PzRoot) }
        }
        else {
            $e.Result = @{ Type = 'Uninstall'; Data = (Invoke-UninstallOperation -PzRoot $args.PzRoot) }
        }
    }
    catch {
        $e.Result = @{ Type = $args.Mode; Error = $_.Exception.Message }
    }
})

$worker.Add_RunWorkerCompleted({
    param($sender, $e)
    Set-UiBusy -Busy $false
    $res = $e.Result
    if ($res.Error) {
        $script:ProcessExitCode = 1
        Write-Log $res.Error -IsError
        Send-RedemptionNotify -Body "Failed: $($res.Type) Redemption Overhaul`n$($res.Error)"
        [System.Windows.Forms.MessageBox]::Show($res.Error, 'Operation failed', 'OK', 'Error') | Out-Null
        return
    }
    $data = $res.Data
    if ($data.Cancelled) {
        Send-RedemptionNotify -Body "Cancelled: $($res.Type) Redemption Overhaul"
        return
    }
    if ($data.Ok) {
        if ($res.Type -eq 'Install') {
            Send-RedemptionNotify -Body "Done: Installed Redemption Overhaul`n• Mod copied to mods folder`n• Restart game and enable under Mods"
        }
        else {
            Send-RedemptionNotify -Body "Done: Uninstalled Redemption Overhaul`n• Removed mods folder`n• Removed installer playlist copy if present"
        }
        [System.Windows.Forms.MessageBox]::Show(
            $(if ($res.Type -eq 'Install') { 'Install finished. Restart Project Zomboid and enable the mod on the main menu.' } else { 'Uninstall finished. Only installer-managed files were removed.' }),
            'Project REDEMPTION',
            'OK',
            'Information'
        ) | Out-Null
    }
})

function Start-Operation {
    param([string]$Mode)
    if ($script:LockedMode -and $Mode -ne $script:LockedMode) {
        Write-Log "Blocked: this session only allows $($script:LockedMode)." -IsError
        [System.Windows.Forms.MessageBox]::Show(
            "This launcher is for $($script:LockedMode) only.",
            'Wrong operation',
            'OK',
            'Warning'
        ) | Out-Null
        return
    }
    $pz = $PathBox.Text.Trim()
    if ([string]::IsNullOrWhiteSpace($pz)) {
        [System.Windows.Forms.MessageBox]::Show('Enter or browse to your Project Zomboid folder.', 'Path required', 'OK', 'Warning') | Out-Null
        return
    }
    if ($worker.IsBusy) { return }
    Set-UiBusy -Busy $true
    Write-Log "Starting $Mode…"
    $worker.RunWorkerAsync(@{ Mode = $Mode; PzRoot = $pz })
}

$BtnInstall.Add_Click({ Start-Operation -Mode 'Install' })
$BtnUninstall.Add_Click({ Start-Operation -Mode 'Uninstall' })

if ($script:LockedMode) {
    Write-Log "Ready — $($script:LockedMode) only (locked mode)."
}
else {
    Write-Log 'Ready. Choose Install or Uninstall.'
}

if ($Uninstall) {
    $Form.Add_Shown({
        Start-Operation -Mode 'Uninstall'
    })
}

try {
    [System.Windows.Forms.Application]::EnableVisualStyles()
    Write-BootLog 'Showing installer UI'
    [void]$Form.ShowDialog()
}
catch {
    $script:ProcessExitCode = 1
    Write-BootLog "Installer UI failed: $($_.Exception.Message)"
    Write-Host "Redemption installer failed to start GUI: $($_.Exception.Message)"
    Write-Host "Log: $script:LogPath"
    try {
        [System.Windows.Forms.MessageBox]::Show($_.Exception.Message, 'Installer failed to start', 'OK', 'Error') | Out-Null
    }
    catch {
        Write-Host 'Tip: Run INSTALL.bat again; it now uses PowerShell -Sta for WinForms.'
    }
    if ([Environment]::UserInteractive) {
        Read-Host 'Press Enter to close'
    }
}

Write-BootLog "Exit code $($script:ProcessExitCode)"
exit $script:ProcessExitCode