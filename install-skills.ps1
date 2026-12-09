# Instala globalmente (~\.claude) as skills deste repositório, o bloco handoff-ultra no
# CLAUDE.md global e o hook SessionStart em settings.json.
# Uso: powershell -ExecutionPolicy Bypass -File .\install-skills.ps1 [-Force] [-NoHook] [-NoClaudeMd] [-DryRun]
# O hook usa 'bash' (Git Bash ou WSL no PATH). Sem bash, use -NoHook.
param([switch]$Force, [switch]$NoHook, [switch]$NoClaudeMd, [switch]$DryRun)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$src = Join-Path $root '.claude\skills'
$claudeHome = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $env:USERPROFILE '.claude' }
$dst = Join-Path $claudeHome 'skills'
if (-not (Test-Path $src)) { throw "Pasta de origem não encontrada: $src" }
if (-not $DryRun) { New-Item -ItemType Directory -Force -Path $dst | Out-Null }
$ok = 0; $skip = 0
foreach ($d in Get-ChildItem $src -Directory) {
  if (-not (Test-Path (Join-Path $d.FullName 'SKILL.md'))) { continue }
  $t = Join-Path $dst $d.Name
  if ((Test-Path $t) -and -not $Force) { $skip++; continue }
  if (-not $DryRun) {
    if (Test-Path $t) { Remove-Item -Recurse -Force -LiteralPath $t }
    Copy-Item -Recurse -LiteralPath $d.FullName -Destination $t
  } else { Write-Host "[dry-run] copiaria $($d.Name)" }
  $ok++
}
Write-Host "Skills: $ok instaladas, $skip já existentes (use -Force para sobrescrever)."

$utf8 = New-Object System.Text.UTF8Encoding($false)
$cm = Join-Path $root 'CLAUDE.md'
if (-not $NoClaudeMd -and (Test-Path $cm)) {
  $txt = [IO.File]::ReadAllText($cm, $utf8)
  $m = [regex]::Match($txt, '(?s)<!-- handoff-ultra:start -->.*?<!-- handoff-ultra:end -->')
  $target = Join-Path $claudeHome 'CLAUDE.md'
  if ($m.Success) {
    if ((Test-Path $target) -and ([IO.File]::ReadAllText($target, $utf8) -match 'handoff-ultra:start')) { Write-Host 'CLAUDE.md: bloco já presente.' }
    elseif ($DryRun) { Write-Host "[dry-run] adicionaria bloco em $target" }
    else { [IO.File]::AppendAllText($target, "`n" + $m.Value + "`n", $utf8); Write-Host "CLAUDE.md: bloco adicionado em $target" }
  }
}

if (-not $NoHook -and (Test-Path (Join-Path $dst 'handoff-ultra\scripts\session-start.sh'))) {
  $s = Join-Path $claudeHome 'settings.json'
  $cmd = 'bash "$HOME/.claude/skills/handoff-ultra/scripts/session-start.sh"'
  if ($DryRun) { Write-Host "[dry-run] mesclaria hook em $s" }
  else {
    $o = if ((Test-Path $s) -and (Get-Item $s).Length -gt 0) {
      Copy-Item $s "$s.bak.$([DateTimeOffset]::Now.ToUnixTimeSeconds())"
      [IO.File]::ReadAllText($s, $utf8) | ConvertFrom-Json
    } else { [pscustomobject]@{} }
    if (-not $o.PSObject.Properties['hooks']) { $o | Add-Member hooks ([pscustomobject]@{}) }
    if (-not $o.hooks.PSObject.Properties['SessionStart']) { $o.hooks | Add-Member SessionStart @() }
    $has = $o.hooks.SessionStart | Where-Object { $_.hooks | Where-Object { $_.command -like '*handoff-ultra*' } }
    if ($has) { Write-Host 'settings.json: hook já presente.' }
    else {
      $entry = [pscustomobject]@{ hooks = @([pscustomobject]@{ type = 'command'; command = $cmd }) }
      $o.hooks.SessionStart = @($o.hooks.SessionStart) + $entry
      [IO.File]::WriteAllText($s, ($o | ConvertTo-Json -Depth 20), $utf8)
      Write-Host "settings.json: hook SessionStart adicionado em $s"
    }
  }
}
Write-Host 'Pronto. Abra uma nova sessão do Claude Code e rode /skills para conferir.'
