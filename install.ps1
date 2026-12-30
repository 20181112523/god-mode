# Interactive multi-agent installer for god-mode (Windows PowerShell)
# One-click remote install:
#   irm https://raw.githubusercontent.com/20181112523/god-mode/main/install.ps1 | iex
# Local install:
#   .\install.ps1
# Non-interactive example:
#   $env:GOD_MODE_TARGETS="1,2,3,4"; .\install.ps1

$ErrorActionPreference = 'Stop'

$Repo = if ($env:GOD_MODE_REPO) { $env:GOD_MODE_REPO } else { '20181112523/god-mode' }
$Branch = if ($env:GOD_MODE_BRANCH) { $env:GOD_MODE_BRANCH } else { 'main' }
$SkillNames = @('god-mode', 'gm-god', 'gm-blunt', 'gm-proof', 'gm-rival', 'gm-simple', 'gm-done')

# --- 1. Detect installed Agents ---
$HasAntigravity = (Test-Path (Join-Path $HOME '.gemini\config')) -or (Test-Path (Join-Path $HOME '.gemini'))
$HasCodex       = (Test-Path (Join-Path $HOME '.codex')) -or (Test-Path (Join-Path $HOME '.agents')) -or [bool](Get-Command codex -ErrorAction SilentlyContinue)
$HasClaude      = (Test-Path (Join-Path $HOME '.claude')) -or [bool](Get-Command claude -ErrorAction SilentlyContinue)
$HasCursor      = (Test-Path (Join-Path $HOME '.cursor')) -or [bool](Get-Command cursor -ErrorAction SilentlyContinue)

function Format-Status([bool]$Detected) {
  if ($Detected) { return '[已检测到]' } else { return '[未检测到]' }
}

Write-Host ""
Write-Host "=== god-mode 多 Agent 插件安装向导 ===" -ForegroundColor Cyan
Write-Host "本机 Agent 检测结果："
Write-Host ("  1) Antigravity   " + (Format-Status $HasAntigravity) + "  -> %USERPROFILE%\.gemini\config\plugins\god-mode")
Write-Host ("  2) Codex         " + (Format-Status $HasCodex)       + "  -> %USERPROFILE%\.agents\skills\<skill>")
Write-Host ("  3) Claude Code   " + (Format-Status $HasClaude)      + "  -> %USERPROFILE%\.claude\skills\<skill>")
Write-Host ("  4) Cursor        " + (Format-Status $HasCursor)      + "  -> %USERPROFILE%\.cursor\skills\<skill>")
Write-Host ""

# --- 2. Select targets ---
$Selected = $env:GOD_MODE_TARGETS
if (-not $Selected) {
  $Defaults = @()
  if ($HasAntigravity) { $Defaults += '1' }
  if ($HasCodex)       { $Defaults += '2' }
  if ($HasClaude)      { $Defaults += '3' }
  if ($HasCursor)      { $Defaults += '4' }
  if ($Defaults.Count -eq 0) { $Defaults += '1' }
  $DefaultStr = $Defaults -join ','

  $UserInput = Read-Host "请输入要安装的编号（逗号分隔，如 1,3,4；输入 all 安装全部；直接回车使用默认: $DefaultStr）"
  $Selected = if ([string]::IsNullOrWhiteSpace($UserInput)) { $DefaultStr } else { $UserInput }
}

$Targets = @{
  antigravity = $false
  codex       = $false
  claude      = $false
  cursor      = $false
}

$Normalized = $Selected.ToLowerInvariant().Replace(' ', '')
if ($Normalized -eq 'all') {
  foreach ($k in @($Targets.Keys)) { $Targets[$k] = $true }
} else {
  foreach ($part in ($Normalized -split ',')) {
    switch ($part) {
      '1'           { $Targets.antigravity = $true }
      'antigravity' { $Targets.antigravity = $true }
      '2'           { $Targets.codex = $true }
      'codex'       { $Targets.codex = $true }
      '3'           { $Targets.claude = $true }
      'claude'      { $Targets.claude = $true }
      'claudecode'  { $Targets.claude = $true }
      '4'           { $Targets.cursor = $true }
      'cursor'      { $Targets.cursor = $true }
      ''            { }
      default       { Write-Host "[警告] 忽略未知选项: $part" -ForegroundColor Yellow }
    }
  }
}

if (-not ($Targets.Values -contains $true)) {
  Write-Host "未选择任何安装目标，已退出。" -ForegroundColor Yellow
  return
}

# --- 3. Resolve local source or download from GitHub ---
$LocalSource = $null
if ($PSScriptRoot -and (Test-Path (Join-Path $PSScriptRoot 'plugin.json')) -and (Test-Path (Join-Path $PSScriptRoot 'skills'))) {
  $LocalSource = $PSScriptRoot
}

$TempDir = $null
try {
  $SourceRoot = $LocalSource
  if (-not $SourceRoot) {
    $TempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("god-mode-" + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $TempDir -Force | Out-Null
    $ZipPath = Join-Path $TempDir 'god-mode.zip'
    $ArchiveUrl = "https://github.com/$Repo/archive/refs/heads/$Branch.zip"
    Write-Host "正在下载 $ArchiveUrl ..."
    Invoke-WebRequest -Uri $ArchiveUrl -OutFile $ZipPath
    Expand-Archive -Path $ZipPath -DestinationPath $TempDir -Force
    $Extracted = Get-ChildItem -Path $TempDir -Directory | Select-Object -First 1
    if (-not $Extracted) {
      throw '解压插件包失败，未找到目录。'
    }
    $SourceRoot = $Extracted.FullName
  }

  function Copy-SkillsTo([string]$DestSkillsRoot) {
    New-Item -ItemType Directory -Path $DestSkillsRoot -Force | Out-Null
    foreach ($skill in $SkillNames) {
      $src = Join-Path $SourceRoot "skills\$skill"
      $dst = Join-Path $DestSkillsRoot $skill
      if (Test-Path $dst) {
        Remove-Item -Path $dst -Recurse -Force
      }
      Copy-Item -Path $src -Destination $dst -Recurse -Force
    }
  }

  # --- 4. Apply installations ---
  if ($Targets.antigravity) {
    $AgyDir = Join-Path $HOME '.gemini\config\plugins\god-mode'
    New-Item -ItemType Directory -Path $AgyDir -Force | Out-Null
    Copy-Item -Path (Join-Path $SourceRoot 'plugin.json') -Destination (Join-Path $AgyDir 'plugin.json') -Force
    Copy-Item -Path (Join-Path $SourceRoot 'README.md') -Destination (Join-Path $AgyDir 'README.md') -Force
    if (Test-Path (Join-Path $AgyDir 'assets')) { Remove-Item -Path (Join-Path $AgyDir 'assets') -Recurse -Force }
    Copy-Item -Path (Join-Path $SourceRoot 'assets') -Destination (Join-Path $AgyDir 'assets') -Recurse -Force
    if (Test-Path (Join-Path $AgyDir 'prompts')) { Remove-Item -Path (Join-Path $AgyDir 'prompts') -Recurse -Force }
    Copy-Item -Path (Join-Path $SourceRoot 'prompts') -Destination (Join-Path $AgyDir 'prompts') -Recurse -Force
    if (Test-Path (Join-Path $AgyDir 'skills')) { Remove-Item -Path (Join-Path $AgyDir 'skills') -Recurse -Force }
    Copy-SkillsTo (Join-Path $AgyDir 'skills')
    Write-Host "[完成] Antigravity 插件已安装到: $AgyDir" -ForegroundColor Green
  }

  if ($Targets.codex) {
    $CodexSkills = Join-Path $HOME '.agents\skills'
    Copy-SkillsTo $CodexSkills
    Write-Host "[完成] Codex 技能（含 agents/openai.yaml 手动策略）已安装到: $CodexSkills" -ForegroundColor Green
    Write-Host "       Codex 调用方式：`$god-mode / `$gm-blunt / `$gm-god ..."
  }

  if ($Targets.claude) {
    $ClaudeSkills = Join-Path $HOME '.claude\skills'
    Copy-SkillsTo $ClaudeSkills
    Write-Host "[完成] Claude Code 技能（disable-model-invocation: true）已安装到: $ClaudeSkills" -ForegroundColor Green
    Write-Host "       Claude Code 调用方式：/god-mode / /gm-blunt / /gm-god ..."
  }

  if ($Targets.cursor) {
    $CursorSkills = Join-Path $HOME '.cursor\skills'
    Copy-SkillsTo $CursorSkills
    Write-Host "[完成] Cursor 技能（disable-model-invocation: true）已安装到: $CursorSkills" -ForegroundColor Green
    Write-Host "       Cursor 调用方式：/god-mode / /gm-blunt / /gm-god ..."
  }
}
finally {
  if ($TempDir -and (Test-Path $TempDir)) {
    Remove-Item -Path $TempDir -Recurse -Force -ErrorAction SilentlyContinue
  }
}

Write-Host ""
Write-Host "=== 安装完成 ===" -ForegroundColor Cyan
Write-Host "输入 /gm（Codex 输入 `$gm）即可在补全菜单中查看全部 6 个开关。"
Write-Host "不支持插件的 Agent（如 Web 版 Gemini / ChatGPT / Cline）请直接复制 prompts/ 下的提示词。"
