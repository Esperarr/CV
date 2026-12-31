param(
    [ValidateSet("all", "en", "zh", "systems", "nlp", "huadb", "uw")]
    [string]$Target = "all"
)

$ErrorActionPreference = "Stop"
$repoRoot = $PSScriptRoot
$sourceDir = Join-Path $repoRoot "cv\current"
$buildDir = Join-Path $sourceDir "build"
$webCvDir = Join-Path $repoRoot "docs\assets\cv"
$toolTempDir = Join-Path $buildDir "tmp"
$texConfigDir = Join-Path $buildDir "miktex-config"
$texDataDir = Join-Path $buildDir "miktex-data"

New-Item -ItemType Directory -Force -Path `
    $buildDir, $webCvDir, $toolTempDir, $texConfigDir, $texDataDir | Out-Null

# Keep MiKTeX temporary and log data off the often-full system drive.
$env:TMP = $toolTempDir
$env:TEMP = $toolTempDir
$env:TMPDIR = $toolTempDir
$env:MIKTEX_USERCONFIG = $texConfigDir
$env:MIKTEX_USERDATA = $texDataDir

Push-Location $sourceDir

try {
    if ($Target -in @("all", "en")) {
        latexmk -pdf -interaction=nonstopmode -halt-on-error -file-line-error `
            -outdir=build CV_en.tex
        Copy-Item -LiteralPath (Join-Path $buildDir "CV_en.pdf") `
            -Destination (Join-Path $sourceDir "CV_en.pdf") -Force
        Copy-Item -LiteralPath (Join-Path $sourceDir "CV_en.pdf") `
            -Destination (Join-Path $webCvDir "CV_en.pdf") -Force
    }

    if ($Target -in @("all", "zh")) {
        latexmk -xelatex -interaction=nonstopmode -halt-on-error -file-line-error `
            -outdir=build CV_zh.tex
        Copy-Item -LiteralPath (Join-Path $buildDir "CV_zh.pdf") `
            -Destination (Join-Path $sourceDir "CV_zh.pdf") -Force
        Copy-Item -LiteralPath (Join-Path $sourceDir "CV_zh.pdf") `
            -Destination (Join-Path $webCvDir "CV_zh.pdf") -Force
    }

    if ($Target -in @("uw")) {
        latexmk -pdf -interaction=nonstopmode -halt-on-error -file-line-error `
            -outdir=build CV_uw_msece_pmp.tex
        if ($LASTEXITCODE -ne 0) {
            throw "Compilation failed for CV_uw_msece_pmp.tex"
        }
        Copy-Item -LiteralPath (Join-Path $buildDir "CV_uw_msece_pmp.pdf") `
            -Destination (Join-Path $sourceDir "CV_uw_msece_pmp.pdf") -Force
    }

    if ($Target -in @("all", "systems")) {
        pdflatex -interaction=nonstopmode -halt-on-error -file-line-error `
            -output-directory=build CV_systems.tex
        if ($LASTEXITCODE -ne 0) {
            throw "Compilation failed for CV_systems.tex"
        }
        pdflatex -interaction=nonstopmode -halt-on-error -file-line-error `
            -output-directory=build CV_systems.tex
        if ($LASTEXITCODE -ne 0) {
            throw "Second compilation failed for CV_systems.tex"
        }
        Copy-Item -LiteralPath (Join-Path $buildDir "CV_systems.pdf") `
            -Destination (Join-Path $sourceDir "CV_systems.pdf") -Force
    }

    if ($Target -in @("all", "nlp")) {
        pdflatex -interaction=nonstopmode -halt-on-error -file-line-error `
            -output-directory=build CV_nlp.tex
        if ($LASTEXITCODE -ne 0) {
            throw "Compilation failed for CV_nlp.tex"
        }
        pdflatex -interaction=nonstopmode -halt-on-error -file-line-error `
            -output-directory=build CV_nlp.tex
        if ($LASTEXITCODE -ne 0) {
            throw "Second compilation failed for CV_nlp.tex"
        }
        Copy-Item -LiteralPath (Join-Path $buildDir "CV_nlp.pdf") `
            -Destination (Join-Path $sourceDir "CV_nlp.pdf") -Force
    }

    if ($Target -in @("all", "huadb")) {
        latexmk -pdf -interaction=nonstopmode -halt-on-error -file-line-error `
            -outdir=build CV_huadb.tex
        if ($LASTEXITCODE -ne 0) {
            throw "Compilation failed for CV_huadb.tex"
        }
        Copy-Item -LiteralPath (Join-Path $buildDir "CV_huadb.pdf") `
            -Destination (Join-Path $sourceDir "CV_huadb.pdf") -Force
    }

    Write-Host "CV build complete ($Target): $sourceDir"
    Write-Host "Build artifacts: $buildDir"
}
finally {
    Pop-Location
}
