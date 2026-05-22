Write-Host "`n[1] Direct backend health check"
Invoke-RestMethod http://localhost:8001/health | ConvertTo-Json
Invoke-RestMethod http://localhost:8002/health | ConvertTo-Json

Write-Host "`n[2] Gateway route: Service A"
Invoke-RestMethod http://localhost:9080/service-a/health | ConvertTo-Json
Invoke-RestMethod http://localhost:9080/service-a/items | ConvertTo-Json -Depth 5

Write-Host "`n[3] Gateway route: Service B without API key, expected to fail"
try {
    Invoke-RestMethod http://localhost:9080/service-b/health
} catch {
    Write-Host $_.Exception.Message
}

Write-Host "`n[4] Gateway route: Service B with API key"
$headers = @{ "apikey" = "demo-key" }
Invoke-RestMethod http://localhost:9080/service-b/health -Headers $headers | ConvertTo-Json
Invoke-RestMethod http://localhost:9080/service-b/records -Headers $headers | ConvertTo-Json -Depth 5

Write-Host "`n[5] Rate limit test for Service A, 4 quick requests"
1..4 | ForEach-Object {
    Write-Host "Request $_"
    try {
        Invoke-RestMethod http://localhost:9080/service-a/health | ConvertTo-Json
    } catch {
        Write-Host $_.Exception.Message
    }
}
