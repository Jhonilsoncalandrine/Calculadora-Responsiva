# Servidor HTTP simples em PowerShell
$port = 8000
$path = Get-Location

# Criar listener HTTP
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
$listener.Start()
Write-Host "Servidor rodando em http://localhost:$port" -ForegroundColor Green
Write-Host "Acesse de um celular usando: http://<seu-ip>:$port" -ForegroundColor Cyan
Write-Host "Pressione CTRL+C para parar" -ForegroundColor Yellow

# Obter IP local
$ipAddress = ([System.Net.Dns]::GetHostAddresses([System.Net.Dns]::GetHostName()) | Where-Object { $_.AddressFamily -eq 'InterNetwork' }).IPAddressToString
Write-Host "Seu IP local: $ipAddress" -ForegroundColor Cyan
Write-Host ""

try {
    while ($true) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response

        # Extrair caminho do arquivo
        $filePath = $request.Url.LocalPath
        if ($filePath -eq "/") {
            $filePath = "/index.html"
        }

        $fullPath = Join-Path $path $filePath.TrimStart("/")

        # Servir o arquivo
        if (Test-Path $fullPath) {
            $content = [System.IO.File]::ReadAllBytes($fullPath)
            $response.ContentLength64 = $content.Length

            # Definir tipo de conteúdo
            if ($fullPath.EndsWith(".html")) {
                $response.ContentType = "text/html; charset=utf-8"
            } elseif ($fullPath.EndsWith(".css")) {
                $response.ContentType = "text/css"
            } elseif ($fullPath.EndsWith(".js")) {
                $response.ContentType = "application/javascript"
            } else {
                $response.ContentType = "text/plain"
            }

            $response.OutputStream.Write($content, 0, $content.Length)
        } else {
            $response.StatusCode = 404
            $notFound = [System.Text.Encoding]::UTF8.GetBytes("404 - Arquivo não encontrado")
            $response.OutputStream.Write($notFound, 0, $notFound.Length)
        }

        $response.OutputStream.Close()
    }
} finally {
    $listener.Stop()
    Write-Host "Servidor parado." -ForegroundColor Red
}
