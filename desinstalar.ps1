# Remove o atalho de arranque, para o script e repõe a resolução normal.

$atalho = Join-Path ([Environment]::GetFolderPath('Startup')) 'RobRun 4x3.lnk'
if (Test-Path $atalho) { Remove-Item $atalho -Force }

Get-CimInstance Win32_Process -Filter "Name = 'powershell.exe'" |
    Where-Object { $_.CommandLine -like '*robrun-4x3.ps1*' } |
    ForEach-Object { Invoke-CimMethod -InputObject $_ -MethodName Terminate | Out-Null }

Add-Type @"
using System;
using System.Runtime.InteropServices;
public class Repor {
  [DllImport("user32.dll", EntryPoint = "ChangeDisplaySettingsA")]
  public static extern int Ecra(IntPtr dm, int flags);
}
"@
[Repor]::Ecra([IntPtr]::Zero, 0) | Out-Null

Write-Host ''
Write-Host 'Removido. O ecrã fica na resolução normal e já podes apagar esta pasta.'
