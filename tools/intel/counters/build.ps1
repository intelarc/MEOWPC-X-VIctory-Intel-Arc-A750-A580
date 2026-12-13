# Builds oaprobe.exe beside its source (Visual Studio 2022 C++ tools). The exe stays out of git.
$ErrorActionPreference = 'Stop'
$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$vs = if (Test-Path $vswhere) { & $vswhere -latest -products * -property installationPath }
if (-not $vs) { $vs = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\2022\BuildTools" }
$vars = "$vs\VC\Auxiliary\Build\vcvars64.bat"
if (-not (Test-Path $vars)) { throw 'no Visual Studio C++ tools found' }
Push-Location $PSScriptRoot
try { cmd /c "`"$vars`" >nul 2>nul && cl /nologo /O2 /EHsc /std:c++17 /DNOMINMAX /D_CRT_SECURE_NO_WARNINGS oaprobe.cpp /Fe:oaprobe.exe && del oaprobe.obj"; if ($LASTEXITCODE) { throw 'build failed' } } finally { Pop-Location }