param(
    [Parameter(Mandatory = $true)]
    [string]$OutDir
)

$ErrorActionPreference = "Continue"
New-Item -ItemType Directory -Path $OutDir -Force | Out-Null

# Daftar driver yang diunduh otomatis dari sumber resmi.
# Driver lain (MediaTek VCOM, Qualcomm HS-USB, dll) taruh manual di folder drivers/
# karena vendor tidak menyediakan link langsung yang stabil.
$downloads = @(
    @{ Name = "GoogleUSB";  Url = "https://dl.google.com/android/repository/latest_usb_driver_windows.zip" }
)

foreach ($d in $downloads) {
    $zip = Join-Path $OutDir "$($d.Name).zip"
    $dest = Join-Path $OutDir $d.Name
    try {
        Write-Host "Unduh $($d.Name) ..."
        Invoke-WebRequest -Uri $d.Url -OutFile $zip -UseBasicParsing
        Expand-Archive -Path $zip -DestinationPath $dest -Force
        Remove-Item $zip -Force
        Write-Host "OK: $($d.Name)"
    } catch {
        Write-Host "GAGAL unduh $($d.Name): $_"
    }
}

# Salin ke drivers/ supaya ikut disuntik oleh Debloat-Image.ps1
$target = Join-Path (Split-Path $OutDir -Parent) ""
Write-Host "Driver terunduh ada di $OutDir"
