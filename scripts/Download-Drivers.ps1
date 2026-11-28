param(
    [Parameter(Mandatory = $true)]
    [string]$OutDir
)

$ErrorActionPreference = "Continue"
New-Item -ItemType Directory -Path $OutDir -Force | Out-Null

# Driver yang diunduh otomatis dari sumber resmi.
# Driver MediaTek VCOM, Qualcomm HS-USB, Unisoc: taruh manual di folder drivers/
# (vendor tidak menyediakan link langsung yang stabil).
$downloads = @(
    @{ Name = "GoogleUSB"; Type = "zip"; Url = "https://dl.google.com/android/repository/latest_usb_driver_windows.zip" },
    @{ Name = "SamsungUSB"; Type = "exe"; Url = "https://downloadcenter.samsung.com/content/SW/201912/20191226154629976/SAMSUNG_USB_Driver_for_Mobile_Phones.exe" }
)

foreach ($d in $downloads) {
    $dest = Join-Path $OutDir $d.Name
    New-Item -ItemType Directory -Path $dest -Force | Out-Null
    try {
        Write-Host "Unduh $($d.Name) ..."
        if ($d.Type -eq "zip") {
            $zip = Join-Path $OutDir "$($d.Name).zip"
            Invoke-WebRequest -Uri $d.Url -OutFile $zip -UseBasicParsing
            Expand-Archive -Path $zip -DestinationPath $dest -Force
            Remove-Item $zip -Force
        } else {
            # Installer .exe: simpan, lalu ekstrak isinya dengan 7-Zip agar file .inf terbaca DISM
            $exe = Join-Path $OutDir "$($d.Name).exe"
            Invoke-WebRequest -Uri $d.Url -OutFile $exe -UseBasicParsing
            $sevenZip = "C:\Program Files\7-Zip\7z.exe"
            if (Test-Path $sevenZip) {
                & $sevenZip x $exe "-o$dest" -y | Out-Null
            } else {
                Write-Host "7-Zip tidak ditemukan, $($d.Name) hanya disimpan sebagai installer."
                Copy-Item $exe $dest -Force
            }
            Remove-Item $exe -Force -ErrorAction SilentlyContinue
        }
        Write-Host "OK: $($d.Name)"
    } catch {
        Write-Host "GAGAL unduh $($d.Name): $_"
    }
}

# Pindahkan hasil ke drivers/ agar ikut disuntik oleh Debloat-Image.ps1
$repoDrivers = Join-Path (Split-Path $OutDir -Parent) ""
Write-Host "Driver terunduh ada di $OutDir"
