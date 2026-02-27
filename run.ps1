param(
  [ValidateSet("lint", "build", "sim", "wave", "clean", "all", "help")]
  [string]$Action = "sim",
  [string]$Top = "counter"
)

$ErrorActionPreference = "Stop"

$rtl  = "rtl/$Top.v"
$tb   = "tb/${Top}_tb.cpp"
$bin  = "obj_dir/V$Top.exe"
$wave = "wave.fst"

function Require-Command([string]$name) {
  if (-not (Get-Command $name -ErrorAction SilentlyContinue)) {
    throw "Required command not found: $name"
  }
}

function Show-Help {
  Write-Host "Usage: .\run.ps1 [-Action <lint|build|sim|wave|clean|all|help>] [-Top <name>]"
  Write-Host "Examples:"
  Write-Host "  .\run.ps1 -Action lint"
  Write-Host "  .\run.ps1 -Action sim"
  Write-Host "  .\run.ps1 -Action wave"
}

function Invoke-Lint {
  Require-Command "verilator"
  & verilator --lint-only -Wall $rtl
}

function Invoke-Build {
  Require-Command "verilator"
  & verilator -Wall --cc --exe --build --trace-fst $rtl $tb
}

function Invoke-Sim {
  Invoke-Build
  if (-not (Test-Path $bin)) {
    throw "Simulation binary not found: $bin"
  }
  & $bin
}

function Invoke-Wave {
  Invoke-Sim
  if (-not (Test-Path $wave)) {
    throw "Waveform not found: $wave"
  }

  if (Get-Command "gtkwave" -ErrorAction SilentlyContinue) {
    & gtkwave $wave
  } else {
    Write-Host "gtkwave not found. Open waveform manually: $wave"
  }
}

function Invoke-Clean {
  if (Test-Path "obj_dir") { Remove-Item -Recurse -Force "obj_dir" }
  if (Test-Path $wave) { Remove-Item -Force $wave }
}

switch ($Action) {
  "help" { Show-Help }
  "lint" { Invoke-Lint }
  "build" { Invoke-Build }
  "sim" { Invoke-Sim }
  "wave" { Invoke-Wave }
  "clean" { Invoke-Clean }
  "all" { Invoke-Sim }
}
