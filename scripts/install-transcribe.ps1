
param(
    [Parameter(Position=0)]
    [ValidateSet("tiny", "base", "small", "medium", "large")]
    [string]$ModelName = "tiny",
    [string]$Lang = ""
)

$ErrorActionPreference = "Stop"

$InstallDir = if ($env:DB_INSTALL_DIR) { $env:DB_INSTALL_DIR } else { "$env:LOCALAPPDATA\db" }
$ModelDir = "$InstallDir\stt-model\whisper"
$EnvFile = "$InstallDir\.env"

$ModelSizes = @{
    "tiny"   = "75MB"
    "base"   = "145MB"
    "small"  = "480MB"
    "medium" = "1.5GB"
    "large"  = "3.0GB"
}

$GgmlFile = if ($ModelName -eq "large") { "ggml-large-v3.bin" } else { "ggml-$ModelName.bin" }
$ModelUrl = "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/$GgmlFile"
$ModelFile = "$ModelDir\$GgmlFile"
$ModelSize = $ModelSizes[$ModelName]

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "  DigitalBase 文字起こしモデル インストーラー" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "選択モデル: $ModelName ($ModelSize)" -ForegroundColor White
Write-Host ""

if (Test-Path $ModelFile) {
    Write-Host "[OK] モデルは既にインストールされています: $ModelFile" -ForegroundColor Green
    Write-Host ""
    Write-Host "再インストールする場合は、まず以下を削除してください:"
    Write-Host "  Remove-Item -Recurse -Force `"$ModelDir`""
    exit 0
}

if (-not (Test-Path $InstallDir)) {
    Write-Host "[ERROR] DigitalBase がインストールされていません: $InstallDir" -ForegroundColor Red
    Write-Host "   先に DigitalBase をインストールしてください (別の場所なら `$env:DB_INSTALL_DIR で指定)"
    exit 1
}

$StageDir = "$ModelDir.new"
if (Test-Path $StageDir) { Remove-Item -Recurse -Force $StageDir }
New-Item -ItemType Directory -Force -Path $StageDir | Out-Null
$FinalFile = $ModelFile
$ModelFile = Join-Path $StageDir (Split-Path $FinalFile -Leaf)

Write-Host "Whisper ${ModelName}モデルをダウンロード中..." -ForegroundColor Yellow
Write-Host "   URL: $ModelUrl"
Write-Host "   サイズ: 約$ModelSize"
Write-Host ""

try {
    $ProgressPreference = 'SilentlyContinue'
    Invoke-WebRequest -Uri $ModelUrl -OutFile $ModelFile -UseBasicParsing
} catch {
    Write-Host "[ERROR] ダウンロードに失敗しました (既存のモデルはそのまま): $_" -ForegroundColor Red
    Remove-Item -Recurse -Force $StageDir -ErrorAction SilentlyContinue
    exit 1
} finally {
    $ProgressPreference = 'Continue'
}

try {
    if (Test-Path $ModelDir) {
        Write-Host "以前のモデルを削除..."
        Remove-Item -Recurse -Force $ModelDir
    }
    Move-Item $StageDir $ModelDir
} catch {
    Write-Host "[ERROR] モデルの入れ替えに失敗しました: $_" -ForegroundColor Red
    Write-Host "   DigitalBase を停止してから再実行してください (取得済みのファイルは $StageDir に残しています)"
    exit 1
}
$ModelFile = $FinalFile

function Set-EnvValue([string]$Key, [string]$Value) {
    if (-not (Test-Path $EnvFile)) { return }
    $envContent = Get-Content $EnvFile -Raw
    if ($envContent -match "(?m)^$Key=") {
        $envContent = $envContent -replace "(?m)^$Key=.*", "$Key=$Value"
    } else {
        $envContent = $envContent.TrimEnd() + "`n$Key=$Value"
    }
    Set-Content -Path $EnvFile -Value ($envContent.TrimEnd() + "`n") -NoNewline -Encoding UTF8
    Write-Host ".envを更新: $Key=$Value"
}
Set-EnvValue "WHISPER_MODEL" $ModelName
if ($Lang) { Set-EnvValue "WHISPER_LANGUAGE" $Lang }

$Size = (Get-Item $ModelFile).Length / 1MB
$SizeStr = "{0:N1} MB" -f $Size
Write-Host ""
Write-Host "[OK] インストール完了!" -ForegroundColor Green
Write-Host "   モデル: $ModelName (whisper.cpp)"
Write-Host "   ファイル: $ModelFile"
Write-Host "   サイズ: $SizeStr"
Write-Host ""
Write-Host "[WARN] DigitalBase の再起動が必須です（再起動しないと旧モデルがキャッシュされ 503 になります）" -ForegroundColor Yellow
Write-Host "   再起動後、管理画面 → ライセンス → 文字起こし で確認できます" -ForegroundColor Cyan
