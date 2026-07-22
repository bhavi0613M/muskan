$scriptRoot = Split-Path -Path $MyInvocation.MyCommand.Path -Parent
$webRoot = Join-Path $scriptRoot '.vscode'
if (-not (Test-Path $webRoot)) {
    Write-Error "Cannot find web root: $webRoot"
    exit 1
}
$listener = New-Object System.Net.HttpListener
$prefix = 'http://localhost:8000/'
$listener.Prefixes.Add($prefix)
$listener.Start()
Write-Output "Serving $webRoot at $prefix"

function Get-ContentType($filePath) {
    switch ([System.IO.Path]::GetExtension($filePath).ToLower()) {
        '.html' { return 'text/html; charset=utf-8' }
        '.htm'  { return 'text/html; charset=utf-8' }
        '.css'  { return 'text/css; charset=utf-8' }
        '.js'   { return 'application/javascript; charset=utf-8' }
        '.png'  { return 'image/png' }
        '.jpg'  { return 'image/jpeg' }
        '.jpeg' { return 'image/jpeg' }
        '.gif'  { return 'image/gif' }
        '.svg'  { return 'image/svg+xml' }
        '.json' { return 'application/json; charset=utf-8' }
        '.woff' { return 'font/woff' }
        '.woff2' { return 'font/woff2' }
        '.ttf'  { return 'font/ttf' }
        default { return 'application/octet-stream' }
    }
}

while ($true) {
    $context = $listener.GetContext()
    $request = $context.Request
    $response = $context.Response

    $localPath = $request.Url.LocalPath.TrimStart('/') -replace '/','\\'
    if ([string]::IsNullOrWhiteSpace($localPath)) {
        $localPath = 'index.html'
    }
    $filePath = Join-Path $webRoot $localPath

    if (Test-Path $filePath -PathType Leaf) {
        try {
            $bytes = [System.IO.File]::ReadAllBytes($filePath)
            $response.ContentType = Get-ContentType $filePath
            $response.ContentLength64 = $bytes.Length
            $response.OutputStream.Write($bytes, 0, $bytes.Length)
        } catch {
            $response.StatusCode = 500
            $errorBytes = [System.Text.Encoding]::UTF8.GetBytes("Server error")
            $response.OutputStream.Write($errorBytes, 0, $errorBytes.Length)
        }
    } else {
        $response.StatusCode = 404
        $errorBytes = [System.Text.Encoding]::UTF8.GetBytes("Not Found")
        $response.OutputStream.Write($errorBytes, 0, $errorBytes.Length)
    }
    $response.Close()
}
