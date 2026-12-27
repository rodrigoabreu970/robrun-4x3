# Põe o ecrã em 4:3 enquanto o ROB RUN está aberto e repõe a resolução normal quando fecha.
# As definições estão em config.json. O que acontece fica escrito em registo.txt.

param([switch]$Listar)   # -Listar mostra as resoluções 4:3 disponíveis e sai

$Log = Join-Path $PSScriptRoot 'registo.txt'

function Escrever-Registo($Texto) {
    # Recomeça o registo quando passa de 200 KB
    if ((Test-Path $Log) -and (Get-Item $Log).Length -gt 200KB) { Remove-Item $Log -Force }
    Add-Content -Path $Log -Encoding UTF8 -Value ('{0:yyyy-MM-dd HH:mm:ss}  {1}' -f (Get-Date), $Texto)
}

# --- Funções do Windows para ler e mudar a resolução ---

Add-Type @"
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;

public class Modo {
  public int Largura; public int Altura; public int Hz;
}

public class Ecra {
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Ansi)]
  public struct DEVMODE {
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmDeviceName;
    public short dmSpecVersion; public short dmDriverVersion; public short dmSize; public short dmDriverExtra;
    public int dmFields;
    public int dmPositionX; public int dmPositionY; public int dmDisplayOrientation; public int dmDisplayFixedOutput;
    public short dmColor; public short dmDuplex; public short dmYResolution; public short dmTTOption; public short dmCollate;
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmFormName;
    public short dmLogPixels; public int dmBitsPerPel; public int dmPelsWidth; public int dmPelsHeight;
    public int dmDisplayFlags; public int dmDisplayFrequency;
    public int dmICMMethod; public int dmICMIntent; public int dmMediaType; public int dmDitherType;
    public int dmReserved1; public int dmReserved2; public int dmPanningWidth; public int dmPanningHeight;
  }

  [DllImport("user32.dll", CharSet = CharSet.Ansi)]
  static extern bool EnumDisplaySettings(string dev, int mode, ref DEVMODE dm);
  [DllImport("user32.dll", CharSet = CharSet.Ansi)]
  static extern int ChangeDisplaySettings(ref DEVMODE dm, int flags);
  [DllImport("user32.dll", EntryPoint = "ChangeDisplaySettingsA")]
  static extern int ChangeDisplaySettingsNull(IntPtr dm, int flags);

  static DEVMODE Novo() {
    DEVMODE dm = new DEVMODE();
    dm.dmSize = (short)Marshal.SizeOf(typeof(DEVMODE));
    return dm;
  }

  static Modo Ler(DEVMODE dm) {
    Modo m = new Modo();
    m.Largura = dm.dmPelsWidth; m.Altura = dm.dmPelsHeight; m.Hz = dm.dmDisplayFrequency;
    return m;
  }

  // Resolução guardada no Windows (-2 = ENUM_REGISTRY_SETTINGS)
  public static Modo Normal() {
    DEVMODE dm = Novo();
    EnumDisplaySettings(null, -2, ref dm);
    return Ler(dm);
  }

  // Todos os modos que o monitor principal aceita
  public static Modo[] Disponiveis() {
    List<Modo> lista = new List<Modo>();
    DEVMODE dm = Novo();
    for (int i = 0; EnumDisplaySettings(null, i, ref dm); i++) lista.Add(Ler(dm));
    return lista.ToArray();
  }

  // Muda só nesta sessão: nada fica gravado no Windows
  public static int Mudar(int w, int h, int hz) {
    DEVMODE dm = Novo();
    EnumDisplaySettings(null, -1, ref dm);
    dm.dmPelsWidth = w; dm.dmPelsHeight = h; dm.dmDisplayFrequency = hz;
    dm.dmFields = 0x80000 | 0x100000 | 0x400000;   // largura | altura | Hz
    int r = ChangeDisplaySettings(ref dm, 0);
    if (r != 0) {                                  // se os Hz falharem, tenta sem eles
      dm.dmFields = 0x80000 | 0x100000;
      r = ChangeDisplaySettings(ref dm, 0);
    }
    return r;
  }

  // Volta à resolução guardada no Windows
  public static int Repor() { return ChangeDisplaySettingsNull(IntPtr.Zero, 0); }
}
"@

# --- Escolha da resolução ---

# Devolve o modo a usar, ou $null se não houver nenhum que sirva.
# Largura/altura a 0: a maior resolução 4:3 que caiba na altura normal do ecrã.
# Hz a 0: os Hz normais do ecrã ou, se essa resolução não os tiver, os mais altos abaixo deles.
function Escolher-Modo($Modos, $Normal, [int]$Largura, [int]$Altura, [int]$Hz) {
    if ($Largura -gt 0 -and $Altura -gt 0) {
        $candidatos = @($Modos | Where-Object { $_.Largura -eq $Largura -and $_.Altura -eq $Altura })
    }
    else {
        $candidatos = @($Modos | Where-Object {
            $_.Largura * 3 -eq $_.Altura * 4 -and $_.Altura -le $Normal.Altura -and $_.Largura -le $Normal.Largura
        })
        $maior = ($candidatos | Measure-Object -Property Altura -Maximum).Maximum
        $candidatos = @($candidatos | Where-Object { $_.Altura -eq $maior })
    }
    if ($candidatos.Count -eq 0) { return $null }

    $alvo = if ($Hz -gt 0) { $Hz } else { $Normal.Hz }
    $ate = @($candidatos | Where-Object { $_.Hz -le $alvo } | Sort-Object Hz -Descending)
    if ($ate.Count -gt 0) { return $ate[0] }
    return @($candidatos | Sort-Object Hz)[0]
}

if ($Listar) {
    [Ecra]::Disponiveis() |
        Where-Object { $_.Largura * 3 -eq $_.Altura * 4 } |
        Group-Object { '{0}x{1}' -f $_.Largura, $_.Altura } |
        Sort-Object { $_.Group[0].Altura } -Descending |
        ForEach-Object {
            $hz = ($_.Group | ForEach-Object { $_.Hz } | Sort-Object -Unique -Descending) -join ', '
            Write-Host ('  {0,-10} {1} Hz' -f $_.Name, $hz)
        }
    return
}

# --- Arranque ---

# Só uma cópia a correr de cada vez
$mutex = New-Object System.Threading.Mutex($false, 'Global\RobRun4x3')
try { $livre = $mutex.WaitOne(0) } catch [System.Threading.AbandonedMutexException] { $livre = $true }
if (-not $livre) { Escrever-Registo 'Já havia outra cópia a correr: a sair'; return }

try {
    $config = Get-Content (Join-Path $PSScriptRoot 'config.json') -Raw -Encoding UTF8 -ErrorAction Stop | ConvertFrom-Json
}
catch {
    Escrever-Registo "Não consegui ler o config.json: $($_.Exception.Message)"
    return
}

Escrever-Registo "A vigiar o processo $($config.jogo)"

# --- Vigia ---

$aberto = $false
$mudou  = $false
try {
    while ($true) {
        $processo = Get-Process -Name $config.jogo -ErrorAction SilentlyContinue
        if ($processo -and -not $aberto) {
            $aberto = $true
            $m = Escolher-Modo ([Ecra]::Disponiveis()) ([Ecra]::Normal()) $config.largura $config.altura $config.hz
            if ($m) {
                $r = [Ecra]::Mudar($m.Largura, $m.Altura, $m.Hz)
                $mudou = ($r -eq 0)
                Escrever-Registo "Jogo aberto -> $($m.Largura)x$($m.Altura) a $($m.Hz) Hz, resultado: $r (0 = ok)"
            }
            else {
                Escrever-Registo 'Jogo aberto, mas a resolução pedida não existe neste ecrã. Cria-a no painel da NVIDIA (ver README).'
            }
        }
        elseif (-not $processo -and $aberto) {
            $aberto = $false
            if ($mudou) {
                $r = [Ecra]::Repor()
                $mudou = $false
                Escrever-Registo "Jogo fechado -> resolução normal, resultado: $r (0 = ok)"
            }
        }
        Start-Sleep -Seconds 2
    }
}
finally {
    if ($mudou) { [Ecra]::Repor() | Out-Null }
}
