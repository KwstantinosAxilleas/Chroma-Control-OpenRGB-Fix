$ErrorActionPreference = 'Stop'
$task = 'ChromaControl Elevated Startup'
$serviceExe = 'C:\Program Files\Chroma Control\ChromaControl.Service.exe'
$registered = Get-ScheduledTask -TaskPath '\' -ErrorAction Stop |
    Where-Object TaskName -eq $task
if ($registered -and $registered.Actions.Count -eq 1 -and $registered.Actions.Execute -eq $serviceExe) {
    Stop-ScheduledTask -TaskPath '\' -TaskName $task -ErrorAction SilentlyContinue
    Unregister-ScheduledTask -TaskPath '\' -TaskName $task -Confirm:$false
}
Get-Process -Name 'ChromaControl.App','ChromaControl.Service','OpenRGB' -ErrorAction SilentlyContinue | Where-Object { $_.Path -like 'C:\Program Files\Chroma Control\*' -or ($_.Name -eq 'OpenRGB' -and (Get-CimInstance Win32_Process -Filter "ProcessId=$($_.Id)").CommandLine -like '*ChromaControl\config*') } | Stop-Process -Force
