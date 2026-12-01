$ErrorActionPreference = 'Stop'

$current = [System.Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object System.Security.Principal.WindowsPrincipal($current)

if (-not $principal.IsInRole(
    [System.Security.Principal.WindowsBuiltInRole]::Administrator
)) {
    Write-Error 'Administrator privileges are required.'
    exit 1
}

$sessionId = (Get-Process -Id $PID).SessionId

$explorers = @(Get-CimInstance Win32_Process -Filter "Name='explorer.exe'" |
    Where-Object { $_.SessionId -eq $sessionId })

$matched = $false

foreach ($explorer in $explorers) {
    $owner = Invoke-CimMethod -InputObject $explorer -MethodName GetOwnerSid

    if ($owner.ReturnValue -eq 0 -and $owner.Sid -eq $current.User.Value) {
        $matched = $true
        break
    }
}

if (-not $matched) {
    Write-Error 'Run Setup from your own administrator account.'
    exit 2
}

Write-Host 'User validation successful.'
exit 0