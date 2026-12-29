$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot 'runtime'
New-Item -ItemType Directory -Force -Path $root | Out-Null
function Get-VerifiedAsset([string]$file,[string]$sha,[string[]]$urls) {
    $target = Join-Path $root $file
    if ((Test-Path -LiteralPath $target) -and (Get-FileHash -LiteralPath $target).Hash -eq $sha) { return }
    foreach ($url in $urls) {
        Write-Host "Downloading $file"
        curl.exe -fSL --connect-timeout 20 --speed-limit 10000 --speed-time 90 --output "$target.part" $url
        if ($LASTEXITCODE -eq 0 -and (Get-FileHash -LiteralPath "$target.part").Hash -eq $sha) {
            Move-Item -LiteralPath "$target.part" -Destination $target -Force
            return
        }
    }
    throw "Unable to verify $file. Check the connection and retry."
}
Get-VerifiedAsset 'llama.zip' 'e99a7a8c4a5e202fc4e6f50c5aee971fbec8d798e76e8627b721b955b195ed08' @('https://github.com/ggml-org/llama.cpp/releases/download/b13793/llama-b13793-bin-win-cpu-x64.zip')
Get-VerifiedAsset 'model.gguf' '6a1a2eb6d15622bf3c96857206351ba97e1af16c30d7a74ee38970e434e9407e' @(
  'https://huggingface.co/Qwen/Qwen2.5-1.5B-Instruct-GGUF/resolve/main/qwen2.5-1.5b-instruct-q4_k_m.gguf',
  'https://modelscope.cn/models/Qwen/Qwen2.5-1.5B-Instruct-GGUF/resolve/master/qwen2.5-1.5b-instruct-q4_k_m.gguf'
)
Expand-Archive -LiteralPath (Join-Path $root 'llama.zip') -DestinationPath (Join-Path $root 'llama') -Force
Write-Host 'Setup complete. Run Start.cmd with Node.js 22+ installed.'
