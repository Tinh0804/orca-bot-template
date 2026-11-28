# ==============================================================================
# Script Cài đặt & Chuẩn bị Môi trường Windows (WSL2)
# Repository: setup-agy-and-bot-orca
# Chạy với quyền Administrator trong PowerShell
# ==============================================================================

Write-Host "======================================================" -ForegroundColor Green
Write-Host "   Khởi tạo Môi trường AGY & Orca Bot trên Windows    " -ForegroundColor Green
Write-Host "======================================================" -ForegroundColor Green

# 1. Kiểm tra Quyền Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Warning "Vui lòng mở PowerShell bằng quyền 'Run as Administrator' để cài đặt WSL2."
}

# 2. Tạo file cấu hình tối ưu phần cứng .wslconfig
$wslConfigPath = "$env:USERPROFILE\.wslconfig"
$wslConfigContent = @"
[wsl2]
memory=12GB
processors=8
swap=4GB
autoMemoryReclaim=gradual
networkingMode=mirrored
dnsTunneling=true
firewall=true
autoProxy=true
"@

Write-Host "[1/4] Đang thiết lập cấu hình tối ưu phần cứng tại $wslConfigPath..." -ForegroundColor Cyan
Set-Content -Path $wslConfigPath -Value $wslConfigContent -Encoding UTF8
Write-Host "  -> Đã tạo .wslconfig thành công." -ForegroundColor Green

# 3. Kích hoạt tính năng WSL & Virtual Machine Platform
Write-Host "[2/4] Kiểm tra trạng thái WSL2..." -ForegroundColor Cyan
try {
    wsl --status
} catch {
    Write-Host "Kích hoạt tính năng Windows Subsystem for Linux..." -ForegroundColor Yellow
    dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart
    dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart
}

# 4. Hướng dẫn cài đặt Ubuntu 24.04
Write-Host "[3/4] Cài đặt Ubuntu 24.04 LTS..." -ForegroundColor Cyan
Write-Host "Nếu chưa cài đặt bản phân phối, vui lòng chạy lệnh sau:" -ForegroundColor Yellow
Write-Host "  wsl --install -d Ubuntu-24.04" -ForegroundColor White

# 5. Hướng dẫn Bước tiếp theo
Write-Host "`n======================================================" -ForegroundColor Green
Write-Host "   BƯỚC TIẾP THEO TRONG UBUNTU WSL2                  " -ForegroundColor Green
Write-Host "======================================================" -ForegroundColor Green
Write-Host "1. Mở terminal Ubuntu-24.04."
Write-Host "2. Clone repository này vào thư mục Linux (vi du: ~/3.Repo/setup-agy-and-bot-orca)."
Write-Host "   LƯU Ý: Không chạy trong /mnt/c/ de dam bao hieu nang cao nhat."
Write-Host "3. Chay script cai dat tu dong:"
Write-Host "   bash scripts/install-ubuntu.sh" -ForegroundColor Yellow
Write-Host "4. Chay kiem tra he thong:"
Write-Host "   bash scripts/check-health.sh" -ForegroundColor Yellow
