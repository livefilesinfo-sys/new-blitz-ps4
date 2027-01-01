# The double-click builder for Windows ("Build New Blitz for PS4.bat" starts it). It sets up Ubuntu inside Windows (WSL), asks
# for your ROM, and runs scripts/build_ps4.sh there, which gets the newest add-ons first. The finished package is put in the
# folder "PS4 package". Works with the PowerShell that comes with Windows 10 and 11. This file is plain ASCII on purpose.
param([switch]$Test)   # -Test: only defines the functions (used to check this file)
$ErrorActionPreference = 'Stop'
$env:WSL_UTF8 = '1'    # wsl.exe then writes text other programs can read
$Distro  = 'Ubuntu-24.04'
$Project = Split-Path -Parent $PSScriptRoot
$Repo    = 'livefilesinfo-sys/new-blitz-ps4'
$Packages = 'git make curl ca-certificates unzip zstd clang-20 lld-20 llvm-20 dotnet-runtime-8.0 python3-venv xvfb mesa-vulkan-drivers libsdl2-2.0-0 libfreetype6 libvulkan1'
# Only when the ready-made parts can't be used and everything is built on this computer (PREBUILT.md)
$MorePackages = 'cmake ninja-build clang glslang-tools dotnet-sdk-8.0 golang-go flex bison pkg-config libdrm-dev nasm'

function Say([string]$Text, [string]$Color = 'White') { Write-Host $Text -ForegroundColor $Color }
function Step([string]$Text) { Write-Host ''; Write-Host "== $Text" -ForegroundColor Cyan }
function Stop-Here([string]$Text) { Write-Host ''; Write-Host $Text -ForegroundColor Yellow; exit 1 }

# C:\Users\Me\file -> /mnt/c/Users/Me/file ('' when it isn't on a drive of this computer)
function ConvertTo-LinuxPath([string]$Path) {
    if ($Path -notmatch '^([A-Za-z]):[\\/](.*)$') { return '' }
    return '/mnt/' + $Matches[1].ToLowerInvariant() + '/' + $Matches[2].Replace('\', '/')
}
# 'text' for a shell script, whatever is in it
function ConvertTo-ShellText([string]$Text) { return "'" + $Text.Replace("'", "'\''") + "'" }

function Test-NewerVersion([string]$Here, [string]$There) {
    try { return [version]($There.TrimStart('v')) -gt [version]($Here.TrimStart('v')) } catch { return $false }
}

# The script Ubuntu runs. Only LF line ends, and a PATH without Windows' own programs in it.
function New-LinuxScript([string]$Body) {
    $file = Join-Path $env:TEMP 'newblitz-ps4-run.sh'
    $text = "export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin HOME=/root LANG=C.UTF-8`n" + $Body
    [IO.File]::WriteAllText($file, $text.Replace("`r`n", "`n"), (New-Object Text.UTF8Encoding $false))
    return $file
}
function Invoke-Linux([string]$Body) {
    $file = ConvertTo-LinuxPath (New-LinuxScript $Body)
    & wsl.exe -d $Distro -u root --cd / --exec bash $file | Out-Host
    return $LASTEXITCODE
}
function Install-Tools([string]$Names) {
    return Invoke-Linux ("export DEBIAN_FRONTEND=noninteractive`ndpkg -s $Names >/dev/null 2>&1 && { echo 'Already installed.'; exit 0; }`n" +
                         "echo 'Downloading the tools. This takes a few minutes.'`napt-get update -q >/tmp/apt.log 2>&1 && apt-get install -y -q $Names >>/tmp/apt.log 2>&1 || { tail -15 /tmp/apt.log; exit 1; }`necho Done.`n")
}
function Get-BuildScript([string]$ProjectDir, [string]$Rom, [string]$PcApp, [bool]$AddOns, [bool]$ReadyMade = $true) {
    $lines = @('cd /root')
    if (-not $AddOns) { $lines += 'export ADDONS=no' }
    if (-not $ReadyMade) { $lines += 'export PREBUILT=no' }
    if ($PcApp) { $lines += 'export PC_APP=' + (ConvertTo-ShellText (ConvertTo-LinuxPath $PcApp)) }
    $lines += 'bash ' + (ConvertTo-ShellText ((ConvertTo-LinuxPath $ProjectDir) + '/scripts/build_ps4.sh')) + ' ' + (ConvertTo-ShellText (ConvertTo-LinuxPath $Rom))
    return ($lines -join "`n") + "`n"
}

function Test-Distro {
    $old = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $names = & wsl.exe -l -q 2>$null } catch { $names = @() }
    $ErrorActionPreference = $old
    foreach ($n in @($names)) { if (("$n" -replace "`0", '').Trim() -eq $Distro) { return $true } }
    return $false
}
function Test-DistroRuns {
    $old = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $said = & wsl.exe -d $Distro -u root --cd / --exec echo newblitz-ok 2>$null } catch { $said = '' }
    $ErrorActionPreference = $old
    return ("$said" -replace "`0", '') -match 'newblitz-ok'
}

function Install-Distro {
    Step 'Setting up Ubuntu inside Windows (once)'
    Say 'Windows asks for permission. Press Yes. A second window shows the download; it closes by itself.'
    $commands = "`$env:WSL_UTF8='1'; wsl.exe --update; wsl.exe --install -d $Distro --no-launch; Start-Sleep -Seconds 3"
    try { Start-Process powershell -Verb RunAs -Wait -ArgumentList '-NoProfile', '-Command', $commands }
    catch { Stop-Here 'Windows did not get permission, so nothing was installed. Open this file again and press Yes.' }
    if (-not (Test-Distro)) {
        # Some Windows versions only download it: it is registered here, without asking for a user name.
        $launcher = Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps\ubuntu2404.exe'
        if (Test-Path $launcher) { try { & $launcher install --root | Out-Host } catch { } }
    }
    if (-not (Test-Distro) -or -not (Test-DistroRuns)) {
        Stop-Here ("Ubuntu isn't ready yet. Restart the computer, then open this file again: it goes on from here.`n" +
                   "If you already restarted and still see this, turn on virtualization in the computer's BIOS (it is often called`n" +
                   "Intel VT-x, AMD-V or SVM), or run this in Terminal to see what Windows says:  wsl --install -d $Distro")
    }
}

function Select-Rom {
    $near = @(Get-ChildItem -LiteralPath $Project -File | Where-Object { $_.Extension -in '.z64', '.n64', '.v64', '.zip' -and $_.Name -notlike 'NewBlitz-PS4*' })
    if ($near.Count -eq 1) { Say "ROM: $($near[0].Name) (found in this folder)"; return $near[0].FullName }
    Say 'Choose your NFL Blitz 2000 (USA) ROM in the window that opens. (It can be behind this one.)'
    Add-Type -AssemblyName System.Windows.Forms
    $pick = New-Object System.Windows.Forms.OpenFileDialog
    $pick.Title = 'Choose your NFL Blitz 2000 (USA) ROM'
    $pick.Filter = 'N64 ROM (*.z64;*.n64;*.v64;*.zip)|*.z64;*.n64;*.v64;*.zip'
    $owner = New-Object System.Windows.Forms.Form -Property @{ TopMost = $true }
    if ($pick.ShowDialog($owner) -ne 'OK') { Stop-Here 'No ROM was chosen. Open this file again when you have it.' }
    return $pick.FileName
}

function Main {
    Say 'New Blitz for PS4' 'Green'
    Say 'This makes your own PS4 package from your own ROM. The first time takes about 5 to 15 minutes, mostly downloads. You can use the computer meanwhile.'
    if (-not [Environment]::Is64BitOperatingSystem -or [Environment]::OSVersion.Version.Build -lt 19041) { Stop-Here 'This needs a 64-bit Windows 10 (version 2004 or newer) or Windows 11.' }
    if (-not (ConvertTo-LinuxPath $Project)) { Stop-Here 'This folder is on a network drive. Move it to your Downloads folder or Desktop first.' }

    # A newer version of this project?
    $version = (Get-Content -LiteralPath (Join-Path $Project 'VERSION') -TotalCount 1).Trim()
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        $latest = (Invoke-RestMethod "https://api.github.com/repos/$Repo/releases/latest" -TimeoutSec 15).tag_name
        if (Test-NewerVersion $version $latest) {
            Say "There is a newer version of this builder: $latest (this is $version)." 'Yellow'
            if ((Read-Host 'Open its download page instead? (Y/N)') -match '^[Yy]') { Start-Process "https://github.com/$Repo/releases/latest"; return }
        }
    } catch { Say 'Could not check for a newer version of this builder. Going on with this one.' }

    $rom = Select-Rom
    if (-not (ConvertTo-LinuxPath $rom)) { Stop-Here 'The ROM is on a network drive. Copy it to this folder first, then open this file again.' }

    $ready = (Get-Command wsl.exe -ErrorAction SilentlyContinue) -and (Test-Distro) -and (Test-DistroRuns)
    if (-not $ready) {
        $free = (Get-PSDrive ($env:SystemDrive.TrimEnd(':'))).Free
        if ($free -lt 8GB) { Stop-Here ('Drive {0} has {1:N0} GB free. Building needs about 8 GB.' -f $env:SystemDrive, ($free / 1GB)) }
        Install-Distro
    }

    # Windows would go to sleep in the middle of a long build.
    try {
        Add-Type -Namespace NewBlitz -Name Power -MemberDefinition '[DllImport("kernel32.dll")] public static extern uint SetThreadExecutionState(uint flags);'
        [void][NewBlitz.Power]::SetThreadExecutionState([uint32]2147483649)
    } catch { }

    Step 'Tools'
    $code = Install-Tools $Packages
    if ($code -ne 0) { Stop-Here 'The tools could not be installed. Check the internet connection and open this file again.' }

    # Extra add-ons and mods you put into New Blitz on this computer come along too.
    $pcApp = Join-Path $env:LOCALAPPDATA 'Blitz2026Recompiled'
    if (-not (Test-Path -LiteralPath $pcApp) -or -not (ConvertTo-LinuxPath $pcApp)) { $pcApp = '' }
    $addOns = $true; $readyMade = $true
    $code = Invoke-Linux (Get-BuildScript $Project $rom $pcApp $addOns $readyMade)
    if ($code -eq 4) {
        if ((Read-Host 'The newest add-ons are not complete. Build without downloaded add-ons? (Y/N)') -notmatch '^[Yy]') { Stop-Here 'Stopped. Open this file again later: it goes on from here.' }
        $addOns = $false
        $code = Invoke-Linux (Get-BuildScript $Project $rom $pcApp $addOns $readyMade)
    }
    if ($code -eq 5) {
        if ((Read-Host 'Build everything on this computer instead? It takes 30 minutes to two hours and about 15 GB. (Y/N)') -notmatch '^[Yy]') { Stop-Here 'Stopped. Open this file again later: it goes on from here.' }
        $readyMade = $false
        if ((Install-Tools "$Packages $MorePackages") -ne 0) { Stop-Here 'The tools could not be installed. Check the internet connection and open this file again.' }
        $code = Invoke-Linux (Get-BuildScript $Project $rom $pcApp $addOns $readyMade)
    }
    if ($code -ne 0) { Stop-Here "It stopped before the end (see above). Open this file again: it goes on where it stopped.`nIf it stops in the same place twice, open an issue at https://github.com/$Repo/issues and attach problem.txt from this folder." }

    $package = Get-ChildItem -LiteralPath (Join-Path $Project 'out') -Filter '*.pkg' | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    $folder = Join-Path $Project 'PS4 package'
    [void](New-Item -ItemType Directory -Force -Path $folder)
    $final = Join-Path $folder $package.Name
    Move-Item -LiteralPath $package.FullName -Destination $final -Force
    Write-Host ''
    Say "Finished: $final" 'Green'
    Say 'Put it on the PS4 with a USB stick (exFAT, not inside a folder) or over FTP (into /data/pkg). Then on the PS4: GoldHEN, Package Installer.'
    Say 'Your ROM and add-ons are already in it. The readme has the steps.'
    Say 'Keep this file for yourself: it has code made from your ROM in it.'
    Start-Process explorer.exe "/select,`"$final`""
}

if (-not $Test) {
    try { Main } catch { Write-Host ''; Write-Host "Something went wrong: $($_.Exception.Message)" -ForegroundColor Yellow; exit 1 }
}
