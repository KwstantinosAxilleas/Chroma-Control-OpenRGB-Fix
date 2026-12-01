$ErrorActionPreference = 'Stop'
$dir = 'C:\Program Files\Chroma Control'
$task = 'ChromaControl Elevated Startup'
if (!(Test-Path 'C:\Program Files\OpenRGB\OpenRGB.exe')) { throw 'OpenRGB missing from expected path.' }
if (!(Get-CimInstance Win32_SystemDriver | Where-Object Name -eq 'PawnIO')) { throw 'PawnIO driver not found.' }
$user = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
$action = New-ScheduledTaskAction -Execute "$dir\ChromaControl.Service.exe" -WorkingDirectory $dir
$trigger = New-ScheduledTaskTrigger -AtLogOn -User $user
$principal = New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Highest
$settings = New-ScheduledTaskSettingsSet -ExecutionTimeLimit ([TimeSpan]::Zero) -MultipleInstances IgnoreNew
Register-ScheduledTask -TaskName $task -Action $action -Trigger $trigger -Principal $principal -Settings $settings -ErrorAction Stop | Out-Null
Start-ScheduledTask -TaskName $task
