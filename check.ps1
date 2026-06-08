$StartValue = Get-ItemPropertyValue `
    -Path "HKLM:\SYSTEM\CurrentControlSet\Services\AppIDSvc" `
    -Name "Start" `
    -ErrorAction SilentlyContinue

$Service = Get-Service AppIDSvc -ErrorAction SilentlyContinue

if ($StartValue -eq 2 -and $Service.Status -eq "Running") {
    Write-Output "Detected: AppIDSvc is Automatic and Running"
    exit 0
}

exit 1