# RobRun 4x3

Switches your screen to 4:3 when you open ROB RUN and back to normal when you close it. For Windows, with nothing else to install.

**[Download (ZIP)](https://github.com/rodrigoabreu970/robrun-4x3/archive/refs/heads/main.zip)** · [Ler em português](README.md)

![Game closed: 1920x1080. Game open: 1440x1080, stretched to the edges](imagem.png)

## Install

1. Download the ZIP and extract it to a folder where it will stay, such as `Documents`.
2. Double-click `instalar.bat` (install). It doesn't need administrator rights.
3. Open ROB RUN.

From then on it starts with Windows. The scripts' own messages are in Portuguese.

## NVIDIA Control Panel (once)

The script changes the resolution. Your graphics card decides whether the picture is stretched or has black bars.

1. In the **NVIDIA Control Panel**, open **Adjust desktop size and position**.
2. Choose **Full-screen** to stretch, or **Aspect ratio** for black bars.
3. Set **Perform scaling on** to **GPU** and apply.

If the installer doesn't list the resolution you want (such as 1440x1080), create it under **Change resolution → Customize → Create Custom Resolution**.

## Settings

Edit `config.json`, then run `instalar.bat` again.

| Field | Meaning | When `0` |
|---|---|---|
| `jogo` | Game process name, without `.exe` | (not applicable) |
| `largura`, `altura` | Width and height | Largest 4:3 mode that fits your screen |
| `hz` | Refresh rate | Your screen's rate or, if unavailable, the next one below |

To use it with another game, change `jogo`.

## Troubleshooting

- **The screen doesn't change:** open `registo.txt`, the log.
- **Black bars:** choose **Full-screen** in the NVIDIA Control Panel.
- **Several monitors:** only the main one changes.
- **Stuck in 4:3:** run `desinstalar.bat` or restart. The change is never saved in Windows.

## How it works

Every two seconds, a PowerShell script checks whether the game is open, then asks Windows to change the resolution (`ChangeDisplaySettings`). It doesn't change the game's files or touch its memory.

## Uninstall

Run `desinstalar.bat` and delete the folder.

## License

[MIT](LICENSE). Made by [Rodrigo Abreu](https://github.com/rodrigoabreu970) with AI help (Claude). Independent project, not affiliated with the makers of ROB RUN or with NVIDIA.
