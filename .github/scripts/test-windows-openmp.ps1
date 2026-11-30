param(
    [Parameter(Mandatory)][string] $Payload,
    [Parameter(Mandatory)][ValidateSet('x64', 'arm64')][string] $Architecture,
    [switch] $InstallRedistributable
)

$ErrorActionPreference = 'Stop'
$stage = Join-Path $env:TEMP ([guid]::NewGuid().ToString())
New-Item -ItemType Directory $stage | Out-Null
Copy-Item -Path "$Payload\*" -Destination $stage -Recurse
Push-Location $stage
try {
    if ($InstallRedistributable) {
        & .\install-dependencies.bat $Architecture
        if ($LASTEXITCODE -ne 0) {
            $log = Join-Path $env:TEMP "tesseract-rs-vc-redist-$Architecture.log"
            if (Test-Path $log) { Get-Content $log }
            throw "VC++ Redistributable installer exited with $LASTEXITCODE."
        }
    }

    $dll = if ($Architecture -eq 'x64') { 'libomp140.x86_64.dll' } else { 'libomp140.aarch64.dll' }
    Move-Item -LiteralPath $dll -Destination "$dll.saved"
    if (-not $InstallRedistributable) {
        # An invalid app-local DLL must block startup even if the runner has a
        # usable toolset copy. A successful run would mean the file was ignored.
        Copy-Item -LiteralPath .\tesseract-rs.exe -Destination $dll
    }

    Add-Type -Namespace Native -Name ErrorMode -MemberDefinition @'
[System.Runtime.InteropServices.DllImport("kernel32.dll")]
public static extern uint SetErrorMode(uint mode);
'@
    $oldMode = [Native.ErrorMode]::SetErrorMode(0x8003)
    try {
        $probe = Start-Process .\tesseract-rs.exe -ArgumentList '--version' -NoNewWindow -Wait -PassThru
    } finally {
        [void] [Native.ErrorMode]::SetErrorMode($oldMode)
    }
    $expected = if ($InstallRedistributable) { 'C0000135' } else { 'C000007B' }
    $actual = '{0:X8}' -f $probe.ExitCode
    if ($actual -ne $expected) {
        throw "Expected loader status $expected for $dll, got $actual."
    }
    Move-Item -LiteralPath "$dll.saved" -Destination $dll -Force

    $text = & .\tesseract-rs.exe --tessdata .\tessdata --psm 7 .\digits.png
    if ($LASTEXITCODE -ne 0 -or ($text -join "`n").Trim() -ne '1234567890') {
        throw "OCR exited with $LASTEXITCODE and returned '$text'."
    }
    Write-Host "OCR passed with the app-local $dll."
} finally {
    Pop-Location
}
