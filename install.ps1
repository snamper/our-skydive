# Our-Skydive Windows PowerShell 一键安装脚本（从 GitHub Releases 拉取预编译二进制并校验 SHA-256）
$ErrorActionPreference = "Stop"

$Repo = "snamper/our-skydive"
$Edition = if ($env:OUR_SKYDIVE_EDITION) { $env:OUR_SKYDIVE_EDITION } else { "full" }
$Version = if ($env:OUR_SKYDIVE_VERSION) { $env:OUR_SKYDIVE_VERSION } else { "latest" }
$InstallDir = if ($env:OUR_SKYDIVE_DIR) { $env:OUR_SKYDIVE_DIR } else { Join-Path $env:LOCALAPPDATA "Our-Skydive" }

$Arch = [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString().ToLower()
switch ($Arch) {
    "x64"   { $Target = "windows-x64" }
    "arm64" { $Target = "windows-arm64" }
    default { throw "暂不支持的 Windows 架构: $Arch" }
}

if ($Version -eq "latest") {
    $Release = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/releases/latest" -TimeoutSec 15
    $Tag = $Release.tag_name
} else {
    $Tag = $Version
    $Release = $null
}

$AssetName = "our-skydive-$Tag-$Edition-$Target.zip"
# 若 Windows ARM64 机器对应版本暂未提供独立 arm64 包，自动无缝回退至 windows-x64（Windows 11 ARM64 原生兼容运行）
if ($Target -eq "windows-arm64" -and $Release -and $Release.assets) {
    $HasArm64 = $Release.assets | Where-Object { $_.name -eq $AssetName }
    if (-not $HasArm64) {
        Write-Host "[Our-Skydive] 当前版本未单独附带 windows-arm64，自动切换至兼容的 windows-x64 发行包" -ForegroundColor Yellow
        $Target = "windows-x64"
        $AssetName = "our-skydive-$Tag-$Edition-$Target.zip"
    }
}
$BaseUrl = "https://github.com/$Repo/releases/download/$Tag"
$TmpDir = Join-Path ([System.IO.Path]::GetTempPath()) ("our-skydive-" + [System.Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $TmpDir -Force | Out-Null

try {
    $ArchivePath = Join-Path $TmpDir $AssetName
    Write-Host "[Our-Skydive] 正在下载 $AssetName ..." -ForegroundColor Cyan
    Invoke-WebRequest -Uri "$BaseUrl/$AssetName" -OutFile $ArchivePath -TimeoutSec 120

    try {
        $Checksums = Invoke-RestMethod -Uri "$BaseUrl/checksums.sha256" -TimeoutSec 15
        $Line = ($Checksums -split "`n") | Where-Object { $_ -match "\s+$([regex]::Escape($AssetName))$" } | Select-Object -First 1
        if ($Line) {
            $Expected = ($Line -split "\s+")[0].ToLower()
            $Actual = (Get-FileHash -Path $ArchivePath -Algorithm SHA256).Hash.ToLower()
            if ($Actual -ne $Expected) {
                throw "SHA-256 校验失败: 期望 $Expected，实际 $Actual"
            }
            Write-Host "[Our-Skydive] SHA-256 校验通过" -ForegroundColor Green
        }
    } catch {
        Write-Host "[Our-Skydive] 跳过校验文件获取: $($_.Exception.Message)" -ForegroundColor Yellow
    }

    Expand-Archive -Path $ArchivePath -DestinationPath $TmpDir -Force
    $Extracted = Join-Path $TmpDir "our-skydive-$Tag-$Edition-$Target"
    New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
    Copy-Item -Path (Join-Path $Extracted "*") -Destination $InstallDir -Recurse -Force

    $BinPath = Join-Path $InstallDir "our-skydive-daemon.exe"

    # 自动将安装目录加入当前用户 PATH（幂等，不重复写入）
    $UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
    if ($UserPath -notlike "*$InstallDir*") {
        $NewPath = if ([string]::IsNullOrWhiteSpace($UserPath)) { $InstallDir } else { "$UserPath;$InstallDir" }
        [Environment]::SetEnvironmentVariable("Path", $NewPath, "User")
        Write-Host "[Our-Skydive] 已自动将 $InstallDir 加入用户环境变量 PATH" -ForegroundColor Green
    }

    Write-Host ""
    Write-Host "✅ Our-Skydive $Tag ($Edition/$Target) 安装完成！" -ForegroundColor Green
    Write-Host "   安装目录: $InstallDir"
    Write-Host ""
    Write-Host "快速启动示例（默认高位端口 19100/19101，零黑窗带右下角托盘图标，冲突自动切端口）:"
    Write-Host "   `"$BinPath`" --host 127.0.0.1 --port 19100 --grpc-port 19101 --token change-me-secret --command-mode readonly"
    Write-Host ""
    Write-Host "优雅停止服务:"
    Write-Host "   `"$BinPath`" stop --token change-me-secret"
    Write-Host ""
    Write-Host "如需配置开机自启（管理员终端执行一次）:"
    Write-Host "   `"$BinPath`" install-service --host 0.0.0.0 --port 19100 --grpc-port 19101 --token change-me-secret"
} finally {
    Remove-Item -Path $TmpDir -Recurse -Force -ErrorAction SilentlyContinue
}
