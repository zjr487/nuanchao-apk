# 暖巢 APK 下载二维码生成脚本
# 用法：把下面的 $REPO 改成你的 GitHub 仓库地址，然后右键「使用 PowerShell 运行」

$REPO = "YOUR_NAME/nuanchao-apk"   # 例如 zhangsan/nuanchao-apk
$BASE = "https://github.com/$REPO/releases/latest/download/"

Add-Type -AssemblyName System.Web
$qrDir = Join-Path $PSScriptRoot "qr"
New-Item -ItemType Directory -Force -Path $qrDir | Out-Null

$items = @(
  @{name="elder";     file="nuanchao-elder.apk"},
  @{name="family";    file="nuanchao-family.apk"},
  @{name="community"; file="nuanchao-community.apk"}
)

foreach ($it in $items) {
  $url = $BASE + $it.file
  $enc = [System.Web.HttpUtility]::UrlEncode($url)
  $qrUrl = "https://api.qrserver.com/v1/create-qr-code/?size=300x300&margin=10&data=$enc"
  $out = Join-Path $qrDir ($it.name + ".png")
  Invoke-WebRequest -Uri $qrUrl -OutFile $out -UseBasicParsing -TimeoutSec 30
  Write-Host "已生成 qr/$($it.name).png -> $url"
}

Write-Host "`n完成！打开 download.html 即可查看三张二维码。"
pause
