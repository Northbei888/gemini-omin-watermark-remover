param(
    [ValidateSet("cpu", "gpu", "preview")]
    [string]$Mode = "gpu",
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$Files
)

$ErrorActionPreference = "Stop"
$ProjectDir = Split-Path -Parent $MyInvocation.MyCommand.Path

if (-not $Files -or $Files.Count -eq 0) {
    Write-Host "Drag one or more 1280x720 or 720x1280 video files onto the BAT file."
    Write-Host "Supported sizes: 1280x720 and 720x1280."
    exit 1
}

$python = if ($Mode -eq "gpu") {
    Join-Path $ProjectDir ".venv-gpu\Scripts\python.exe"
} else {
    $cpu = Join-Path $ProjectDir ".venv-cpu\Scripts\python.exe"
    if (Test-Path $cpu) { $cpu } else { Join-Path $ProjectDir ".venv-gpu\Scripts\python.exe" }
}

if (-not (Test-Path $python)) {
    if ($Mode -eq "gpu") {
        Write-Host "GPU environment was not found. Run setup_gpu_nvidia.bat first."
    } else {
        Write-Host "CPU/GPU environment was not found. Run setup_cpu.bat or setup_gpu_nvidia.bat first."
    }
    exit 1
}

$env:PATH = (Join-Path $ProjectDir "node_modules\ffmpeg-static") + ";" +
            (Join-Path $ProjectDir "node_modules\ffprobe-static\bin\win32\x64") + ";" +
            $env:PATH
$env:PYTHONIOENCODING = "utf-8"

foreach ($file in $Files) {
    $inputPath = (Resolve-Path -LiteralPath $file).Path

    if ($Mode -eq "preview") {
        Write-Host ""
        Write-Host "Previewing:"
        Write-Host $inputPath
        & $python (Join-Path $ProjectDir "dewatermark.py") $inputPath --omni-box --preview
    } else {
        $dir = Split-Path -Parent $inputPath
        $name = [IO.Path]::GetFileNameWithoutExtension($inputPath)
        $output = Join-Path $dir ($name + "_clean.mp4")

        Write-Host ""
        Write-Host "Processing on $($Mode.ToUpper()):"
        Write-Host $inputPath
        Write-Host ""
        Write-Host "Output:"
        Write-Host $output
        Write-Host ""

        $args = @((Join-Path $ProjectDir "dewatermark.py"), $inputPath, "--omni-box", "-o", $output)
        if ($Mode -eq "gpu") {
            $args = @((Join-Path $ProjectDir "dewatermark.py"), $inputPath, "--omni-box", "--device", "cuda", "-o", $output)
        }

        & $python @args
    }

    if ($LASTEXITCODE -ne 0) {
        throw "Failed: $inputPath"
    }
}

Write-Host ""
Write-Host "All done."
