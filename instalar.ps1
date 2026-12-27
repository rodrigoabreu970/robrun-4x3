# Cria o atalho de arranque e começa já a vigiar o jogo.

$pasta  = $PSScriptRoot
$vbs    = Join-Path $pasta 'iniciar-oculto.vbs'
$atalho = Join-Path ([Environment]::GetFolderPath('Startup')) 'RobRun 4x3.lnk'

# O Windows marca os ficheiros descarregados e pediria confirmação em cada arranque
Get-ChildItem $pasta -File | Unblock-File

# Fecha uma versão anterior que ainda esteja a correr
Get-CimInstance Win32_Process -Filter "Name = 'powershell.exe'" |
    Where-Object { $_.CommandLine -like '*robrun-4x3.ps1*' } |
    ForEach-Object { Invoke-CimMethod -InputObject $_ -MethodName Terminate | Out-Null }

$s = (New-Object -ComObject WScript.Shell).CreateShortcut($atalho)
$s.TargetPath       = "$env:WINDIR\System32\wscript.exe"
$s.Arguments        = "`"$vbs`""
$s.WorkingDirectory = $pasta
$s.Save()

Start-Process "$env:WINDIR\System32\wscript.exe" -ArgumentList "`"$vbs`""

Write-Host ''
Write-Host 'Pronto! Já está a correr e arranca sozinho com o Windows.'
Write-Host 'Abre o ROB RUN: o ecrã passa para 4:3 e volta ao normal quando fechares o jogo.'
Write-Host ''
Write-Host 'Resoluções 4:3 disponíveis neste ecrã:'
& (Join-Path $pasta 'robrun-4x3.ps1') -Listar
Write-Host ''
Write-Host 'Não mudes esta pasta de sítio. Se mudares, corre o instalar.bat outra vez.'
