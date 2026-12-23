# Runs every test of tigr_f2fs from a clean checkout.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File tests\run_tests.ps1 [-Daomai PATH] [-Modules DIR]
# The test needs tigr_fs and tigr_win32 (native build). -Modules points at a folder that already has
# tigr_fs and tigr_win32 sources; without it they are installed into a scratch project.
param([string]$Daomai = 'daomai', [string]$Modules = '')
$root = Split-Path $PSScriptRoot -Parent
$out = Join-Path $root ('work\run-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force $out | Out-Null
$failed = 0
Push-Location $out
try {
    if ($Modules -eq '') {
        foreach ($m in 'tigr_fs','tigr_win32') {
            & $Daomai install $m
            if ($LASTEXITCODE -ne 0) { & $Daomai install ($m + '-0.2.2') }
            if ($LASTEXITCODE -ne 0) { Write-Host ('FAILED installing ' + $m); $failed++ }
        }
        $Modules = Join-Path $out 'modules'
    }
    if ($failed -eq 0) {
        foreach ($t in 'test_dentry_hash','test_f2fs','test_writer') {
            $exe = Join-Path $out ($t + '.exe')
            & $Daomai build (Join-Path $PSScriptRoot ($t + '.tg')) --path $root --path (Join-Path $Modules 'tigr_fs') --path (Join-Path $Modules 'tigr_win32') --target=windows -o $exe
            if ($LASTEXITCODE -ne 0) { Write-Host "FAILED $t (build)"; $failed++ }
            else {
                if ($t -eq 'test_dentry_hash') { & $exe (Join-Path $PSScriptRoot 'dentry_hash_vectors.tsv') } else { & $exe }
                if ($LASTEXITCODE -ne 0) { Write-Host "FAILED $t (exit $LASTEXITCODE)"; $failed++ }
            }
        }
    }
} finally { Pop-Location }
Remove-Item -Recurse -Force $out
if ($failed -gt 0) { Write-Host "FAILED: $failed step(s)"; exit 1 }
Write-Host 'ALL TEST FILES PASSED'
exit 0