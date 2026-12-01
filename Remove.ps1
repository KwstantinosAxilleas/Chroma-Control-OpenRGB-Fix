$ErrorActionPreference = 'Stop'
$task = 'ChromaControl Elevated Startup'
if (Get-ScheduledTask -TaskName $task -ErrorAction SilentlyContinue) {
 Stop-ScheduledTask -TaskName $task -ErrorAction SilentlyContinue
 Unregister-ScheduledTask -TaskName $task -Confirm:$false
}
Get-Process -Name 'ChromaControl.App','ChromaControl.Service','OpenRGB' -ErrorAction SilentlyContinue | Where-Object { $_.Path -like 'C:\Program Files\Chroma Control\*' -or ($_.Name -eq 'OpenRGB' -and (Get-CimInstance Win32_Process -Filter "ProcessId=$($_.Id)").CommandLine -like '*ChromaControl\config*') } | Stop-Process -Force
