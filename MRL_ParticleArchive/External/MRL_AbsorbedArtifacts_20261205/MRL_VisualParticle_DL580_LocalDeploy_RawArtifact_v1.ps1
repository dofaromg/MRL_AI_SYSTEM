# ============================================================
# MRL_VisualParticle v2.1.9 DL580 本機落地腳本
# 不依賴 Cloudflare Tunnel 任何網路抓取
# 解壓本 zip 後在 zip 根目錄直接執行本腳本
# LAW-1 DL580 first / LAW-2 MRL 命名 / LAW-4 ADDITIVE / LAW-5 三層 / LAW-6 五道
# origin_signature: MrLiouWord
# ============================================================
$ErrorActionPreference = "Stop"
$SRC = $PSScriptRoot
$DST = "D:\MRL_Mother\absorbed\Mrliou_VisualParticle_v2.1.9_20260514"
$ABSORB = "MRL-ABSORPTION-VISUALPARTICLE-20260514"

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host " Mrliou_VisualParticle v2.1.9 母體落地" -ForegroundColor Cyan
Write-Host " 來源 SRC: $SRC" -ForegroundColor Cyan
Write-Host " 目標 DST: $DST" -ForegroundColor Cyan
Write-Host " 吸收 ID : $ABSORB" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

# === 1. 建立目錄結構 ===
$dirs = @("$DST","$DST\particles","$DST\vendor","$DST\origin","$DST\report")
foreach ($d in $dirs) {
  if (!(Test-Path $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null }
}
Write-Host "[1/6] 目錄建立完成"

# === 2. 複製主檔(LAW-4 .bak_* 若已存在) ===
$mainFile = "Mrliou_VisualParticle_v2.1.9_20260514.particles.json"
if (Test-Path "$DST\$mainFile") {
  $stamp = Get-Date -Format "yyyyMMddHHmmss"
  Copy-Item "$DST\$mainFile" "$DST\${mainFile}.bak_${stamp}" -Force
  Write-Host "  舊主檔已備份 .bak_${stamp}"
}
Copy-Item "$SRC\$mainFile" "$DST\$mainFile" -Force
Write-Host "[2/6] 主檔複製完成 $((Get-Item "$DST\$mainFile").Length) bytes"

# === 3. 複製 8 顆獨立粒子 ===
Get-ChildItem "$SRC\particles\*.json" | ForEach-Object {
  Copy-Item $_.FullName "$DST\particles\$($_.Name)" -Force
}
$pCount = (Get-ChildItem "$DST\particles\*.json").Count
Write-Host "[3/6] 8 顆粒子複製完成($pCount/8)"

# === 4. 複製 vendor 3 檔(已改穿本體皮) ===
Get-ChildItem "$SRC\vendor\*.js" | ForEach-Object {
  Copy-Item $_.FullName "$DST\vendor\$($_.Name)" -Force
}
$vSize = (Get-ChildItem "$DST\vendor\*.js" | Measure-Object -Property Length -Sum).Sum
Write-Host "[4/6] vendor 3 檔複製完成 $vSize bytes(預期 1257751)"

# === 5. 複製 origin + report + 本腳本自身備份 ===
Copy-Item "$SRC\origin\README.md"           "$DST\origin\README.md" -Force
Copy-Item "$SRC\origin\filename-map.json"   "$DST\origin\filename-map.json" -Force
Copy-Item "$SRC\report\*.md"                "$DST\report\" -Force
Copy-Item $MyInvocation.MyCommand.Path      "$DST\MRL_DL580_LocalDeploy_VisualParticle_20260514.ps1" -Force
Write-Host "[5/6] origin + report + 腳本自身備份完成"

# === 6. LAW-6 五道驗證 ===
$gate1 = Test-Path "$DST\$mainFile"
$gate2 = (Get-ChildItem "$DST\particles\*.json").Count -eq 8
$gate3 = (Get-ChildItem "$DST\vendor\*.js").Count -eq 3
$gate4 = (Get-ChildItem "$DST\vendor\*.js" | Measure-Object -Property Length -Sum).Sum -eq 1257751
$gate5 = (Test-Path "$DST\origin\filename-map.json") -and (Test-Path "$DST\report")
Write-Host ""
Write-Host "[6/6] LAW-6 五道驗證:" -ForegroundColor Yellow
Write-Host "  Gate1 主檔存在       : $gate1"
Write-Host "  Gate2 8 粒子齊全     : $gate2"
Write-Host "  Gate3 vendor 3 檔齊全: $gate3"
Write-Host "  Gate4 vendor 總 bytes: $gate4"
Write-Host "  Gate5 origin+report  : $gate5"

if ($gate1 -and $gate2 -and $gate3 -and $gate4 -and $gate5) {
  Write-Host ""
  Write-Host "===============================================" -ForegroundColor Green
  Write-Host " DL580 母體落地完成 - LAW-6 五道全綠" -ForegroundColor Green
  Write-Host " 路徑: $DST" -ForegroundColor Green
  Write-Host " origin_signature: MrLiouWord" -ForegroundColor Green
  Write-Host " 吸收 ID: $ABSORB" -ForegroundColor Green
  Write-Host "===============================================" -ForegroundColor Green
  Write-Host ""
  Write-Host "可選下一步:" -ForegroundColor Cyan
  Write-Host "  寫入 PostgreSQL mrl_particle 表:" -ForegroundColor Cyan
  Write-Host "    & 'C:\Program Files\PostgreSQL\16\bin\psql.exe' -U postgres -d mrl_particle -f '$DST\insert_particles.sql'" -ForegroundColor Cyan
  Write-Host "  (SQL 已內嵌於 README 不另產出檔)" -ForegroundColor Cyan
} else {
  Write-Host ""
  Write-Host "LAW-6 紅燈 - 請檢查上方 Gate 結果" -ForegroundColor Red
}

# === 列出最終結果 ===
Write-Host ""
Write-Host "最終目錄樹:"
Get-ChildItem $DST -Recurse | Select-Object FullName, Length | Format-Table -AutoSize
