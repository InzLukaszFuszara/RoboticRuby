# Builds RoboticRuby-<version>-windows-x86_64.exe from the robotic_ruby gem with OCRAN.
# Needs RubyInstaller Ruby 3.3 with the MSYS2 DevKit and the Rust x86_64-pc-windows-gnu toolchain.
#   pwsh packaging/windows/build-exe.ps1 [-OutputDir dist]
param([string]$OutputDir = 'dist')
$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '../..')
$version = ruby -e "load ARGV[0]; print RoboticRuby::VERSION" (Join-Path $root 'lib/robotic_ruby/version.rb')
New-Item -ItemType Directory -Force $OutputDir | Out-Null
$output = Join-Path (Resolve-Path $OutputDir) "RoboticRuby-$version-windows-x86_64.exe"
$gem = Join-Path $env:RUNNER_TEMP 'robotic_ruby.gem'
if (-not $env:RUNNER_TEMP) { $gem = Join-Path ([IO.Path]::GetTempPath()) 'robotic_ruby.gem' }

Push-Location $root
try {
  gem build robotic_ruby.gemspec --output $gem
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
} finally { Pop-Location }
gem install --no-document $gem
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
gem install --no-document ocran -v 1.5.1
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

# OCRAN runs the entry point once (printing the usage) to record the loaded files.
ocran (Join-Path $root 'packaging/windows/roboticruby.rb') --console --gem-full=robotic_ruby --output $output
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Write-Output $output
