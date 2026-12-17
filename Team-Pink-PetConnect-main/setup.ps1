$ErrorActionPreference = 'Stop'

Set-Location $PSScriptRoot

$expected = ((Get-Content .ruby-version -Raw).Trim() -replace '^ruby-', '')

if (-not (Get-Command ruby -ErrorAction SilentlyContinue)) {
  Write-Error "setup: ruby not found. Please install Ruby $expected first."
  exit 1
}

$actual = (ruby -e 'print RUBY_VERSION')
if ($actual -ne ($expected -split '-')[0]) {
  Write-Warning "setup: Ruby $actual found, but .ruby-version expected is $expected"
}

ruby bin/setup @args
exit $LASTEXITCODE
