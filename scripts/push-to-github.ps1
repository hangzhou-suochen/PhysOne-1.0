<#
  PhysOne -> https://github.com/hangzhou-suochen/PhysOne-1.0.git

  用法（在本机、项目根目录下）：
    powershell -ExecutionPolicy Bypass -File .\scripts\push-to-github.ps1
    powershell -ExecutionPolicy Bypass -File .\scripts\push-to-github.ps1 -Force

  -Force：远端已有提交（例如 GitHub 建仓时勾了 README/LICENSE）时，
          用 --force-with-lease 覆盖远端，让本地项目成为 main 的内容。
#>
[CmdletBinding()]
param(
    [string]$RemoteUrl = "https://github.com/hangzhou-suochen/PhysOne-1.0.git",
    [string]$Branch    = "main",
    [switch]$Force
)

$ErrorActionPreference = "Stop"

function Step($msg) { Write-Host "`n==> $msg" -ForegroundColor Cyan }
function Warn($msg) { Write-Host "    ! $msg" -ForegroundColor Yellow }

# 0) 必须在 git 仓库根目录或将成为仓库根的目录
if (-not (Test-Path ".git")) {
    Step "git init"
    git init | Out-Host
} else {
    Step "已存在 .git，跳过 git init"
}

# 1) README：已有内容就绝不追加，避免破坏现有页面
Step "检查 README.md"
if (Test-Path "README.md") {
    $len = (Get-Item "README.md").Length
    Write-Host "    README.md 已存在（$len bytes），保持原样，不追加标题"
} else {
    Set-Content -Path "README.md" -Value "# PhysOne" -Encoding utf8
    Write-Host "    已创建 README.md"
}

# 2) .gitignore：避免把构建产物/大文件/密钥推上去
Step "准备 .gitignore"
$gitignore = @'
# ---- OS / Editor ----
.DS_Store
Thumbs.db
desktop.ini
.vscode/*
!.vscode/extensions.json
.idea/
*.swp

# ---- Secrets ----
.env
.env.*
!.env.example
*.pem
*.key
secrets.json

# ---- Node ----
node_modules/
dist/
build/
.next/
.nuxt/
coverage/
*.log
npm-debug.log*

# ---- Python ----
__pycache__/
*.py[cod]
.venv/
venv/
.pytest_cache/
.mypy_cache/
.ruff_cache/
.ipynb_checkpoints/

# ---- C/C++ / CMake ----
cmake-build-*/
CMakeFiles/
CMakeCache.txt
*.o
*.obj
*.so
*.dll
*.exe
*.pdb

# ---- Java / Gradle / Maven ----
*.class
.gradle/
target/

# ---- Go / Rust ----
*.test
target/

# ---- Flutter / Dart ----
.dart_tool/
.flutter-plugins
.packages
build/
*.iml

# ---- Unity / Unreal ----
Library/
Temp/
Obj/
Binaries/
Intermediate/
Saved/
DerivedDataCache/

# ---- Data / models (大文件别进 git) ----
*.pt
*.pth
*.onnx
*.ckpt
*.h5
*.safetensors
*.bag
*.pcd
*.mp4
*.zip
*.7z
'@
$marker = "# ==== PhysOne baseline ===="
if (-not (Test-Path ".gitignore")) {
    Set-Content -Path ".gitignore" -Value "$marker`r`n$gitignore" -Encoding utf8
    Write-Host "    已创建 .gitignore"
} elseif (-not (Select-String -Path ".gitignore" -Pattern ([regex]::Escape($marker)) -Quiet)) {
    Add-Content -Path ".gitignore" -Value "`r`n$marker`r`n$gitignore" -Encoding utf8
    Write-Host "    已在现有 .gitignore 追加基线规则"
} else {
    Warn ".gitignore 已含基线规则，跳过"
}

# 3) 身份（本仓库局部配置，不改全局）
Step "检查 user.name / user.email"
if (-not (git config user.name))  { git config user.name  "PhysOne" | Out-Host }
if (-not (git config user.email)) { git config user.email "physone@users.noreply.github.com" | Out-Host }
"    name  = $(git config user.name)"
"    email = $(git config user.email)"

# 4) 大文件体检（GitHub 单文件硬上限 100MB）
Step "检查是否有超过 50MB 的文件"
$big = Get-ChildItem -Recurse -File -Force |
       Where-Object { $_.FullName -notmatch '[\\/]\.git[\\/]' -and $_.Length -gt 50MB }
if ($big) {
    Warn "以下文件较大，建议移出版本库或改用 Git LFS："
    $big | ForEach-Object { "      {0,8:N1} MB  {1}" -f ($_.Length / 1MB), $_.FullName.Replace((Get-Location).Path + '\','') }
}

# 5) 暂存全部内容
Step "git add -A"
git add -A | Out-Host
$staged = (git diff --cached --name-only | Measure-Object -Line).Lines
Write-Host "    暂存文件数: $staged"
if ($staged -eq 0) { Warn "没有可提交的变更，继续执行推送分支操作" }

# 6) 提交
Step "git commit"
if ($staged -gt 0) {
    git commit -m "first commit" | Out-Host
} else {
    Warn "跳过 commit（无变更）"
}

# 7) 分支名
Step "确保当前分支为 $Branch"
$cur = (git rev-parse --abbrev-ref HEAD).Trim()
if ($cur -ne $Branch) {
    git branch -M $Branch | Out-Host
}
"    当前分支: $((git rev-parse --abbrev-ref HEAD).Trim())"

# 8) 远程 origin
Step "配置远程 origin -> $RemoteUrl"
$existing = (git remote) -split "`n" | ForEach-Object { $_.Trim() }
if ($existing -contains "origin") {
    git remote set-url origin $RemoteUrl | Out-Host
    Warn "origin 已存在，已更新为 $RemoteUrl"
} else {
    git remote add origin $RemoteUrl | Out-Host
}
git remote -v | Out-Host

# 9) 推送
Step "git push -u origin $Branch"
git push -u origin $Branch 2>&1 | Out-Host
$code = $LASTEXITCODE

if ($code -ne 0) {
    if ($Force) {
        Step "推送被拒 -> --force-with-lease 覆盖远端"
        git push --force-with-lease origin $Branch 2>&1 | Out-Host
        $code = $LASTEXITCODE
    } else {
        Warn "推送被拒绝（远端 main 已存在提交，例如建仓时生成了 README/License）"
        Warn "二选一："
        Warn "  1) 合并远端历史：  git pull --rebase origin $Branch  ;  git push -u origin $Branch"
        Warn "  2) 以本地为准：    powershell -ExecutionPolicy Bypass -File .\scripts\push-to-github.ps1 -Force"
    }
}

if ($code -eq 0) {
    Write-Host "`n[OK] 已推送到 https://github.com/hangzhou-suochen/PhysOne-1.0 (branch: $Branch)" -ForegroundColor Green
    git log --oneline -n 5 | Out-Host
} else {
    Write-Host "`n[FAIL] 推送未完成，退出码 $code" -ForegroundColor Red
    exit $code
}