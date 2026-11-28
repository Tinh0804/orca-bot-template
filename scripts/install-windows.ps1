# ==============================================================================
# Script Cấu hình WSL2 Cho AGY & Orca (Windows PowerShell)
# ==============================================================================

Write-Host "======================================================" -ForegroundColor Green
Write-Host "   Thiết lập Môi trường AGY & Orca trên Windows/WSL2  " -ForegroundColor Green
Write-Host "======================================================" -ForegroundColor Green

# 1. Tạo file cấu hình tối ưu phần cứng .wslconfig tại profile người dùng Windows hiện tại
$wslConfigPath = "$env:USERPROFILE\.wslconfig"
$wslConfigContent = @"
[wsl2]
memory=12GB
processors=8
swap=4GB
autoMemoryReclaim=gradual
"@

Write-Host "[1/2] Đang tạo cấu hình tối ưu phần cứng tại $wslConfigPath..." -ForegroundColor Cyan
Set-Content -Path $wslConfigPath -Value $wslConfigContent -Encoding UTF8
Write-Host "  -> Đã tạo .wslconfig thành công cho người dùng $env:USERNAME." -ForegroundColor Green

# 2. Hướng dẫn bước tiếp theo
Write-Host "`n[2/2] BƯỚC TIẾP THEO TRONG UBUNTU WSL2:" -ForegroundColor Cyan
Write-Host "1. Mở terminal Ubuntu-24.04."
Write-Host "2. Di chuyển vào thư mục repo vừa clone (ví dụ: cd setup-agy-and-bot-orca):"
Write-Host "   cd setup-agy-and-bot-orca" -ForegroundColor Yellow
Write-Host "3. Chạy script cài đặt AGY & Orca:"
Write-Host "   bash scripts/install-ubuntu.sh" -ForegroundColor Yellow
Write-Host "4. Chạy kiểm tra hệ thống:"
Write-Host "   bash scripts/check-health.sh" -ForegroundColor Yellow
