param(
  [string]$BaseUrl = "http://localhost:3000",
  [string]$ApiKey = $env:SHECARE_ADMIN_API_KEY
)

$headers = @{ "Content-Type" = "application/json" }
if ($ApiKey -and $ApiKey.Trim().Length -gt 0) {
  $headers["x-api-key"] = $ApiKey
}

function Invoke-ProfileValidate([hashtable]$body, [string]$label) {
  Write-Host "\n=== $label ===" -ForegroundColor Cyan
  $json = ($body | ConvertTo-Json -Depth 5)

  try {
    $res = Invoke-RestMethod -Method Post -Uri "$BaseUrl/api/profile/validate" -Headers $headers -Body $json
    Write-Host "Status: 200 OK" -ForegroundColor Green
    $res | ConvertTo-Json -Depth 10
  } catch {
    $status = $_.Exception.Response.StatusCode.value__
    Write-Host "Status: $status" -ForegroundColor Yellow

    try {
      $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
      $raw = $reader.ReadToEnd()
      $reader.Close()
      if ($raw) {
        $raw
      } else {
        $_.Exception.Message
      }
    } catch {
      $_.Exception.Message
    }
  }
}

# 1) Valid payload
Invoke-ProfileValidate -label "Valid" -body @{
  displayName = "Asha Sharma"
  email = "asha@example.com"
  dateOfBirth = "2001-04-18T00:00:00.000Z"
}

# 2) Invalid payload (missing name + bad email)
Invoke-ProfileValidate -label "Invalid (missing name, bad email)" -body @{
  displayName = ""
  email = "not-an-email"
  dateOfBirth = "2001-04-18T00:00:00.000Z"
}

# 3) Invalid payload (underage)
Invoke-ProfileValidate -label "Invalid (underage)" -body @{
  displayName = "Test User"
  email = "test@example.com"
  dateOfBirth = "2018-01-01T00:00:00.000Z"
}
