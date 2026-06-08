
Param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("Install", "Uninstall")]
    [String[]]
    $Mode
)
# Author: Warren Sherwen
# Verison: 1.0

# Defines the log file location.
$Logfile = "$env:windir\Temp\Logs\enableapplocker.log"

# LogWrite Function.
Function LogWrite {
	   Param ([string]$logstring)
	   Add-content $Logfile -value $logstring
	   write-output $logstring
}

function Get-TimeStamp {
    return "[{0:dd/MM/yy} {0:HH:mm:ss}]" -f (Get-Date)
}

if (!(Test-Path "$env:windir\Temp\Logs\")) {
	   mkdir $env:windir\Temp\Logs
	   LogWrite "$(Get-TimeStamp): App Locker script has started."
	   LogWrite "$(Get-TimeStamp): Log directory created."
}
else {
    LogWrite "$(Get-TimeStamp): App Locker script has started."
    LogWrite "$(Get-TimeStamp): Log directory exists."
}

If ($Mode -eq "Install") {
    LogWrite "$(Get-TimeStamp): Install Mode."

    try {
        LogWrite "$(Get-TimeStamp): Setting AppIDSvc to Auto."
        sc.exe config AppIDSvc start= auto
        if ($LASTEXITCODE -ne 0) { throw "Failed to set AppIDSvc to Auto." }

        LogWrite "$(Get-TimeStamp): Starting AppIDSvc."
        sc.exe start AppIDSvc
        if ($LASTEXITCODE -ne 0) { throw "Failed to start AppIDSvc." }

        LogWrite "$(Get-TimeStamp): Completed exiting."
        exit 0
    }
    catch {
        LogWrite "$(Get-TimeStamp): Install failed."
        LogWrite "$(Get-TimeStamp): Error: $($_.Exception.Message)"
        exit 1
    }
}

If ($Mode -eq "Uninstall") {
    LogWrite "$(Get-TimeStamp): Uninstall Mode."

    try {
        LogWrite "$(Get-TimeStamp): Disabling AppIDSvc via registry."
        reg.exe add "HKLM\SYSTEM\CurrentControlSet\Services\AppIDSvc" /v Start /t REG_DWORD /d 4 /f | Out-Null
        if ($LASTEXITCODE -ne 0) {
            throw "Failed to set AppIDSvc Start value to Disabled."
        }
        LogWrite "$(Get-TimeStamp): Attempting to stop AppIDSvc."
        sc.exe stop AppIDSvc | Out-Null
        if ($LASTEXITCODE -ne 0 -and $LASTEXITCODE -ne 1062) {
            LogWrite "$(Get-TimeStamp): Could not stop AppIDSvc now. It should be disabled after reboot."
        }
        LogWrite "$(Get-TimeStamp): AppIDSvc disabled. Reboot required."
        exit 0
    }
    catch {
        LogWrite "$(Get-TimeStamp): Uninstall failed."
        LogWrite "$(Get-TimeStamp): Error: $($_.Exception.Message)"
        exit 1
    }
}








