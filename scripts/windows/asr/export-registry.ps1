$ErrorActionPreference = "Stop"

$regFile = Join-Path $HOME ".local/share/asr/asr.reg"
$regKeyRoot = "HKCU\Software\AMA_Soft\ASR"
$workspace = "HKCU:\Software\AMA_Soft\ASR\Workspace"

# 本体の設定
$regKeys = @("$regKeyRoot\Main001")

# ツールバーの設定
if (Test-Path -LiteralPath $workspace) {
    $regKeys += Get-ChildItem -LiteralPath $workspace |
        Where-Object { $_.PSChildName -like "MFCToolBar-*" } |
        Sort-Object PSChildName |
        ForEach-Object { $_.Name }
}

New-Item -ItemType Directory -Force -Path (Split-Path $regFile) | Out-Null

$tempFile = New-TemporaryFile

try {
    $sections = foreach ($regKey in $regKeys) {

        reg.exe export $regKey $tempFile.FullName /y | Out-Null

        if ($LASTEXITCODE -ne 0) {
            throw "Registry export failed: $regKey"
        }

        (Get-Content -LiteralPath $tempFile.FullName -Raw) `
            -replace '\AWindows Registry Editor Version 5\.00\r?\n', ''
    }

    $content = "Windows Registry Editor Version 5.00`r`n" +
        ($sections -join "`r`n")

    Set-Content -LiteralPath $regFile -Value $content -Encoding Unicode
}
finally {
    Remove-Item -LiteralPath $tempFile.FullName -Force
}

chezmoi add --encrypt $regFile

if ($LASTEXITCODE -ne 0) {
    throw "chezmoi add failed (exit code $LASTEXITCODE)."
}
