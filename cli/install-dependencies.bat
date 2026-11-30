@echo off
setlocal
set "redist_arch=%~1"
if not defined redist_arch set "redist_arch=x64"
if /i not "%redist_arch%"=="x64" if /i not "%redist_arch%"=="arm64" (
    echo Usage: %~nx0 [x64^|arm64] 1>&2
    exit /b 2
)

set "redist_exe=%~dp0vc_redist.%redist_arch%.exe"
if not exist "%redist_exe%" (
    echo Place Microsoft's vc_redist.%redist_arch%.exe beside this script and retry. 1>&2
    exit /b 2
)

powershell.exe -NoProfile -Command "$ErrorActionPreference = 'Stop'; $required = [version] (Get-Item -LiteralPath $env:redist_exe).VersionInfo.FileVersion; $base = [Microsoft.Win32.RegistryKey]::OpenBaseKey('LocalMachine', 'Registry64'); $key = $base.OpenSubKey('SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\' + $env:redist_arch); if ($key -and $key.GetValue('Installed') -eq 1 -and [version] $key.GetValue('Version').TrimStart('v') -ge $required) { exit 0 }; exit 1"
if not errorlevel 1 (
    echo A sufficient Visual C++ Redistributable is already installed.
    exit /b 0
)

set "redist_log=%TEMP%\tesseract-rs-vc-redist-%redist_arch%.log"
start "" /wait "%redist_exe%" /install /passive /norestart /log "%redist_log%"
set "result=%ERRORLEVEL%"
if "%result%"=="3010" echo The Visual C++ Redistributable requires a restart.
if not "%result%"=="0" echo Visual C++ Redistributable exit code %result%. Log: "%redist_log%"
exit /b %result%
