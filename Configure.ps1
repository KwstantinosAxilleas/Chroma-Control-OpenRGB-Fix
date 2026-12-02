$ErrorActionPreference = 'Stop'
$dir = 'C:\Program Files\Chroma Control'
$task = 'ChromaControl Elevated Startup'
if (!(Test-Path 'C:\Program Files\OpenRGB\OpenRGB.exe')) { throw 'OpenRGB missing from expected path.' }
if (!(Get-CimInstance Win32_SystemDriver | Where-Object Name -eq 'PawnIO')) { throw 'PawnIO driver not found.' }
$identity = [System.Security.Principal.WindowsIdentity]::GetCurrent()
$user = $identity.Name
function Test-CurrentUser([string]$account) {
    return $account -eq $user -or $account -eq $identity.User.Value
}

$existing = Get-ScheduledTask -TaskPath '\' | Where-Object TaskName -eq $task
if ($existing) {
    $existingAction = @($existing.Actions)
    $existingTrigger = @($existing.Triggers)
    if ($existingAction.Count -ne 1 -or
        $existingAction[0].Execute -ne "$dir\ChromaControl.Service.exe" -or
        $existingAction[0].WorkingDirectory -ne $dir -or
        $existingAction[0].Arguments -or
        $existingTrigger.Count -ne 1 -or
        $existingTrigger[0].CimClass.CimClassName -ne 'MSFT_TaskLogonTrigger' -or
        -not $existingTrigger[0].Enabled -or
        -not (Test-CurrentUser $existingTrigger[0].UserId) -or
        -not (Test-CurrentUser $existing.Principal.UserId) -or
        $existing.Principal.LogonType -ne 'Interactive' -or
        $existing.Principal.RunLevel -ne 'Highest' -or
        -not $existing.Settings.Enabled) {
        throw "The task '$task' already exists with different settings. Review it in Task Scheduler."
    }
    if ($existingTrigger[0].Delay -ne 'PT30S') {
        $existingTrigger[0].Delay = 'PT30S'
        Set-ScheduledTask -TaskPath '\' -TaskName $task -Trigger $existingTrigger | Out-Null
    }
    if ($existing.State -ne 'Running') {
        Start-ScheduledTask -TaskPath '\' -TaskName $task
    }
    return
}
$action = New-ScheduledTaskAction -Execute "$dir\ChromaControl.Service.exe" -WorkingDirectory $dir
$trigger = New-ScheduledTaskTrigger -AtLogOn -User $user
$trigger.Delay = 'PT30S'
$principal = New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Highest
$settings = New-ScheduledTaskSettingsSet -ExecutionTimeLimit ([TimeSpan]::Zero) -MultipleInstances IgnoreNew
Register-ScheduledTask -TaskPath '\' -TaskName $task -Action $action -Trigger $trigger -Principal $principal -Settings $settings | Out-Null
try {
    Start-ScheduledTask -TaskPath '\' -TaskName $task
} catch {
    try {
        Unregister-ScheduledTask -TaskPath '\' -TaskName $task -Confirm:$false
    } catch {
        Write-Warning "Could not roll back the scheduled task: $_"
    }
    throw
}
