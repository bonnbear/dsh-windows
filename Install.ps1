[CmdletBinding()]
param([switch]$SkipSearch, [switch]$TestInstall)
$ErrorActionPreference = 'Stop'
$expected = '7c958eaca7f116af43b3a22cfefa0f432dbddcbb7db39c7ac277cfe906792a24'
$installer = Join-Path $PSScriptRoot 'DSH.exe'
if (!$env:LOCALAPPDATA -or ![Environment]::Is64BitOperatingSystem) { throw 'Requires Windows x64.' }
if ($TestInstall -and $env:GITHUB_ACTIONS -ne 'true') { throw 'Test mode requires GitHub Actions.' }
function Get-DesktopPath {
    $key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*'
    $items = Get-ItemProperty $key -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -like 'DeepSeek Harness*' }
    foreach ($item in $items) {
        if ($item.InstallLocation) { return $item.InstallLocation }
    }
}
function Confirm-Signature($file) {
    $sig = Get-AuthenticodeSignature -LiteralPath $file
    Write-Host "$($sig.Status) $($sig.SignerCertificate.Subject)"
    if ($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notmatch 'O="Hangzhou DeepSeek Artificial Intelligence Co\., Ltd\."') { throw "Cannot verify DeepSeek signature: $file" }
}
$root = Get-DesktopPath
if (!$root) {
    if (!(Test-Path -LiteralPath $installer)) {
        Write-Host 'Downloading DeepSeek Harness x64...'
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest 'https://download.deepseek.com/desktop/dsh-latest-windows-x64.exe' -UseBasicParsing -OutFile $installer
    }
    if ((Get-FileHash -LiteralPath $installer).Hash -ne $expected) { throw 'Installer SHA256 mismatch. Use the ZIP from GitHub Releases.' }
    Confirm-Signature $installer
    $setup = Start-Process -FilePath $installer -ArgumentList '/S' -PassThru
    if (!$setup.WaitForExit(180000) -or $setup.ExitCode -ne 0) { throw "Installer did not complete. Exit code $($setup.ExitCode)" }
    $root = Get-DesktopPath
    if (!$root) { throw 'Missing DeepSeek Harness installation record.' }
}
$app = Join-Path $root 'DeepSeek Harness.exe'
$cli = Join-Path $root 'resources\runtime\cli\bin\dsh.cmd'
Confirm-Signature $app
$version = & $cli --version
Write-Host "Desktop runtime $version"
if ($LASTEXITCODE -ne 0 -or "$version" -notmatch '0\.4\.0-rc\.1\b') { throw 'Expected DSH 0.4.0-rc.1. Existing installation left intact.' }
$base = if ($env:DSH_HOME) { $env:DSH_HOME } else { Join-Path $HOME '.dsh' }
$folder = Join-Path $base 'profiles\desktop'
$manifest = Join-Path $folder 'package.json'
if (!(Test-Path -LiteralPath $manifest)) {
    Write-Host 'Initializing Desktop. When the welcome window appears, fully quit DSH using its menu (Ctrl+Q).'
    $proc = Start-Process -FilePath $app -PassThru
    if ($TestInstall) {
        for ($i=0; $i -lt 60 -and !(Test-Path -LiteralPath $manifest); $i++) { Start-Sleep 1 }
        Start-Sleep 6
        $proc.Refresh()
        Write-Host "Init window: $($proc.MainWindowTitle)"
        if (!$proc.HasExited) { Stop-Process -Id $proc.Id -Force; Start-Sleep 3 }
    } else {
        $proc.WaitForExit()
        Start-Sleep 2
    }
}
if (!(Test-Path -LiteralPath $manifest)) { throw "Missing $manifest. Launch Desktop once, quit it and try again." }
if (Get-Process -Name 'DeepSeek Harness' -ErrorAction SilentlyContinue) { throw 'Quit DeepSeek Harness completely (Ctrl+Q) and retry.' }
$plugins = [ordered]@{'dsh-better-sidebar'='0.37.0'; 'dsh-context'='0.101.3'}
if (!$SkipSearch) { $plugins['dsh-free-search']='1.7.2' }
$before = Get-Content -LiteralPath $manifest -Raw -Encoding UTF8 | ConvertFrom-Json
$specs = @()
foreach ($name in $plugins.Keys) {
    $v = $plugins[$name]
    if ($before.dependencies.$name -and $before.dependencies.$name.TrimStart('^','~') -ne $v) { throw "Existing $name version differs. No plugin changes made." }
    $specs += "$name@$v"
}
$settingsPath = Join-Path $folder 'cordis.patch.yml'
if (Test-Path -LiteralPath $settingsPath -PathType Leaf) {
    $backupFile = Join-Path $folder ("cordis.patch.yml.bak-" + (Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
    [IO.File]::Copy($settingsPath, $backupFile, $false)
    if ((Get-FileHash -LiteralPath $settingsPath).Hash -ne (Get-FileHash -LiteralPath $backupFile).Hash) { throw 'Backup verification failed.' }
    Write-Host "Profile settings backup: $backupFile"
}
Write-Host "Installing $specs"
& $cli plugin --profile desktop add @specs
if ($LASTEXITCODE -ne 0) { throw "Plugin install failed ($LASTEXITCODE)." }
$profileData = Get-Content -LiteralPath $manifest -Raw -Encoding UTF8 | ConvertFrom-Json
foreach ($name in $plugins.Keys) {
    $pkg = Join-Path $folder "node_modules\$name\package.json"
    $actual = (Get-Content -LiteralPath $pkg -Raw -Encoding UTF8 | ConvertFrom-Json).version
    if ($actual -ne $plugins[$name] -or ($profileData.dsh.profile.bundles | ConvertTo-Json -Depth 12) -notmatch [regex]::Escape($name)) { throw "Check plugin $name" }
    Write-Host "Registered $name $actual"
}
$desktop = Start-Process -FilePath $app -PassThru
if ($TestInstall) {
    Start-Sleep 15
    $desktop.Refresh()
    if ($desktop.HasExited -or !$desktop.MainWindowHandle -or !$desktop.Responding) { throw 'Desktop failed to reopen.' }
    Write-Host "Reopened: $($desktop.MainWindowTitle)"
    if ($desktop.MainWindowTitle -notlike '*DeepSeek Harness*') { throw 'Unexpected window title' }
}
