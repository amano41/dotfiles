$ErrorActionPreference = "Stop"

$regFile = Join-Path $HOME ".local/share/asr/asr.reg"
$regKey = "HKCU\Software\AMA_Soft\ASR"

New-Item -ItemType Directory -Force -Path (Split-Path $regFile) | Out-Null

reg.exe export $regKey $regFile /y

if ($LASTEXITCODE -ne 0) {
	throw "Registry export failed (exit code $LASTEXITCODE)."
}

chezmoi add --encrypt $regFile

if ($LASTEXITCODE -ne 0) {
	throw "chezmoi add failed (exit code $LASTEXITCODE)."
}
