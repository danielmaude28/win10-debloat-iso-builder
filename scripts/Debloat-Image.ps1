param(
    [Parameter(Mandatory = $true)]
    [string]$MountDir
)

$ErrorActionPreference = "Continue"
Write-Host "=== Debloat image di $MountDir ==="

# 1. Hapus aplikasi bawaan (provisioned appx) yang tidak perlu
$removePatterns = @(
    "Microsoft.XboxApp", "Microsoft.XboxGameOverlay", "Microsoft.XboxGamingOverlay",
    "Microsoft.XboxIdentityProvider", "Microsoft.XboxSpeechToTextOverlay", "Microsoft.Xbox.TCUI",
    "Microsoft.MicrosoftSolitaireCollection", "Microsoft.SkypeApp", "Microsoft.YourPhone",
    "Microsoft.549981C3F5F10",
    "Microsoft.BingNews", "Microsoft.BingWeather", "Microsoft.BingFinance", "Microsoft.BingSports",
    "Microsoft.GetHelp", "Microsoft.Getstarted", "Microsoft.WindowsFeedbackHub",
    "Microsoft.MixedReality.Portal", "Microsoft.Microsoft3DViewer", "Microsoft.Print3D",
    "Microsoft.MicrosoftOfficeHub", "Microsoft.Office.OneNote", "Microsoft.People",
    "Microsoft.WindowsMaps", "Microsoft.ZuneMusic", "Microsoft.ZuneVideo",
    "Microsoft.WindowsCommunicationsApps", "Microsoft.MicrosoftStickyNotes",
    "Microsoft.Todos", "Microsoft.PowerAutomateDesktop", "Microsoft.OneConnect",
    "Microsoft.Wallet", "Microsoft.MSPaint",
    "king.com.CandyCrush", "SpotifyAB", "Disney", "Netflix", "Facebook", "Twitter", "TikTok"
)

$provisioned = Get-AppxProvisionedPackage -Path $MountDir
foreach ($pkg in $provisioned) {
    foreach ($pattern in $removePatterns) {
        if ($pkg.DisplayName -like "*$pattern*") {
            Write-Host "Hapus appx: $($pkg.DisplayName)"
            Remove-AppxProvisionedPackage -Path $MountDir -PackageName $pkg.PackageName | Out-Null
            break
        }
    }
}

# 2. Load registry offline
$softHive = Join-Path $MountDir "Windows\System32\config\SOFTWARE"
$sysHive  = Join-Path $MountDir "Windows\System32\config\SYSTEM"
$userHive = Join-Path $MountDir "Users\Default\NTUSER.DAT"

reg load HKLM\OFF_SOFT $softHive | Out-Null
reg load HKLM\OFF_SYS  $sysHive  | Out-Null
reg load HKLM\OFF_USER $userHive | Out-Null

function Set-Reg($path, $name, $value, $type = "REG_DWORD") {
    reg add $path /v $name /t $type /d $value /f | Out-Null
}

# 3. Matikan telemetri
Set-Reg "HKLM\OFF_SOFT\Policies\Microsoft\Windows\DataCollection" "AllowTelemetry" 0
Set-Reg "HKLM\OFF_SOFT\Policies\Microsoft\Windows\DataCollection" "DoNotShowFeedbackNotifications" 1
Set-Reg "HKLM\OFF_SOFT\Policies\Microsoft\Windows\AdvertisingInfo" "DisabledByGroupPolicy" 1
Set-Reg "HKLM\OFF_SYS\ControlSet001\Services\DiagTrack" "Start" 4
Set-Reg "HKLM\OFF_SYS\ControlSet001\Services\dmwappushservice" "Start" 4

# 4. Matikan OneDrive, Cortana, iklan & saran di Start
Set-Reg "HKLM\OFF_SOFT\Policies\Microsoft\Windows\OneDrive" "DisableFileSyncNGSC" 1
Set-Reg "HKLM\OFF_SOFT\Policies\Microsoft\Windows\Windows Search" "AllowCortana" 0
Set-Reg "HKLM\OFF_SOFT\Policies\Microsoft\Windows\CloudContent" "DisableWindowsConsumerFeatures" 1
Set-Reg "HKLM\OFF_SOFT\Policies\Microsoft\Windows\CloudContent" "DisableSoftLanding" 1
Set-Reg "HKLM\OFF_USER\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "SilentInstalledAppsEnabled" 0
Set-Reg "HKLM\OFF_USER\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "SubscribedContent-338388Enabled" 0
Set-Reg "HKLM\OFF_USER\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "SubscribedContent-338389Enabled" 0
Set-Reg "HKLM\OFF_USER\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "SystemPaneSuggestionsEnabled" 0
Set-Reg "HKLM\OFF_USER\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "OemPreInstalledAppsEnabled" 0
Set-Reg "HKLM\OFF_USER\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "PreInstalledAppsEnabled" 0

# 5. Matikan semua animasi dan transparansi (performa maksimal)
Set-Reg "HKLM\OFF_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" "VisualFXSetting" 2
Set-Reg "HKLM\OFF_USER\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "EnableTransparency" 0
Set-Reg "HKLM\OFF_USER\Control Panel\Desktop\WindowMetrics" "MinAnimate" "0" "REG_SZ"
Set-Reg "HKLM\OFF_USER\Control Panel\Desktop" "MenuShowDelay" "0" "REG_SZ"
Set-Reg "HKLM\OFF_USER\Control Panel\Desktop" "DragFullWindows" "0" "REG_SZ"
Set-Reg "HKLM\OFF_USER\Control Panel\Desktop" "FontSmoothing" "0" "REG_SZ"
Set-Reg "HKLM\OFF_USER\Control Panel\Desktop" "UserPreferencesMask" "9012038010000000" "REG_BINARY"
Set-Reg "HKLM\OFF_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarAnimations" 0
Set-Reg "HKLM\OFF_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "ListviewAlphaSelect" 0
Set-Reg "HKLM\OFF_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "ListviewShadow" 0
Set-Reg "HKLM\OFF_USER\Software\Microsoft\Windows\DWM" "EnableAeroPeek" 0
Set-Reg "HKLM\OFF_SOFT\Policies\Microsoft\Windows\System" "EnableFirstLogonAnimation" 0
Set-Reg "HKLM\OFF_SOFT\Microsoft\Windows\CurrentVersion\Policies\System" "EnableFirstLogonAnimation" 0

# 6. Tweak performa ringan (tanpa merusak fungsi sistem)
Set-Reg "HKLM\OFF_SYS\ControlSet001\Control\Session Manager\Memory Management" "DisablePagingExecutive" 1
Set-Reg "HKLM\OFF_USER\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" "GlobalUserDisabled" 1

# 7. Matikan Windows Defender total (lewat kebijakan + service disabled)
Set-Reg "HKLM\OFF_SOFT\Policies\Microsoft\Windows Defender" "DisableAntiSpyware" 1
Set-Reg "HKLM\OFF_SOFT\Policies\Microsoft\Windows Defender" "DisableAntiVirus" 1
Set-Reg "HKLM\OFF_SOFT\Policies\Microsoft\Windows Defender\Real-Time Protection" "DisableRealtimeMonitoring" 1
Set-Reg "HKLM\OFF_SOFT\Policies\Microsoft\Windows Defender\Real-Time Protection" "DisableBehaviorMonitoring" 1
Set-Reg "HKLM\OFF_SOFT\Policies\Microsoft\Windows Defender\Real-Time Protection" "DisableOnAccessProtection" 1
Set-Reg "HKLM\OFF_SOFT\Policies\Microsoft\Windows Defender\Real-Time Protection" "DisableScanOnRealtimeEnable" 1
Set-Reg "HKLM\OFF_SOFT\Policies\Microsoft\Windows Defender\SpyNet" "SpyNetReporting" 0
Set-Reg "HKLM\OFF_SOFT\Policies\Microsoft\Windows Defender\SpyNet" "SubmitSamplesConsent" 2
Set-Reg "HKLM\OFF_SOFT\Microsoft\Windows Defender" "DisableAntiSpyware" 1
Set-Reg "HKLM\OFF_SYS\ControlSet001\Services\WinDefend" "Start" 4
Set-Reg "HKLM\OFF_SYS\ControlSet001\Services\WdNisSvc" "Start" 4
Set-Reg "HKLM\OFF_SYS\ControlSet001\Services\WdNisDrv" "Start" 4
Set-Reg "HKLM\OFF_SYS\ControlSet001\Services\WdFilter" "Start" 4
Set-Reg "HKLM\OFF_SYS\ControlSet001\Services\Sense" "Start" 4
# SmartScreen & notifikasi Security Center
Set-Reg "HKLM\OFF_SOFT\Policies\Microsoft\Windows\System" "EnableSmartScreen" 0
Set-Reg "HKLM\OFF_USER\Software\Microsoft\Windows\CurrentVersion\Explorer" "SmartScreenEnabled" "Off" "REG_SZ"
Set-Reg "HKLM\OFF_SYS\ControlSet001\Services\SecurityHealthService" "Start" 4

# 8. Matikan Windows Update total
Set-Reg "HKLM\OFF_SOFT\Policies\Microsoft\Windows\WindowsUpdate\AU" "NoAutoUpdate" 1
Set-Reg "HKLM\OFF_SOFT\Policies\Microsoft\Windows\WindowsUpdate\AU" "AUOptions" 1
Set-Reg "HKLM\OFF_SYS\ControlSet001\Services\wuauserv" "Start" 4
Set-Reg "HKLM\OFF_SYS\ControlSet001\Services\UsoSvc" "Start" 4
Set-Reg "HKLM\OFF_SYS\ControlSet001\Services\WaaSMedicSvc" "Start" 4
Set-Reg "HKLM\OFF_SYS\ControlSet001\Services\BITS" "Start" 4
Set-Reg "HKLM\OFF_SYS\ControlSet001\Services\DoSvc" "Start" 4

# 9. Unload registry (wajib sebelum commit WIM)
[gc]::Collect()
Start-Sleep -Seconds 2
reg unload HKLM\OFF_SOFT | Out-Null
reg unload HKLM\OFF_SYS  | Out-Null
reg unload HKLM\OFF_USER | Out-Null

# 10. Tambah driver dari folder drivers/ (untuk servis HP & Unlock Tool)
$driverRoot = Join-Path $PSScriptRoot "..\drivers"
if (Test-Path $driverRoot) {
    $infCount = (Get-ChildItem -Path $driverRoot -Recurse -Filter *.inf -ErrorAction SilentlyContinue).Count
    if ($infCount -gt 0) {
        Write-Host "Menambahkan $infCount driver dari $driverRoot ..."
        dism /Image:"$MountDir" /Add-Driver /Driver:"$driverRoot" /Recurse /ForceUnsigned
    } else {
        Write-Host "Folder drivers ada tapi belum ada file .inf, dilewati."
    }
} else {
    Write-Host "Folder drivers tidak ditemukan, dilewati."
}

Write-Host "=== Debloat selesai (Defender & Windows Update dimatikan) ==="
