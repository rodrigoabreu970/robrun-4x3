# RobRun 4x3

Põe o ecrã em 4:3 quando abres o ROB RUN e volta à resolução normal quando fechas o jogo. Para Windows, sem programas extra.

**[Descarregar (ZIP)](https://github.com/rodrigoabreu970/robrun-4x3/archive/refs/heads/main.zip)** · [Read in English](README.en.md)

![Com o jogo fechado o ecrã está a 1920x1080; com o jogo aberto passa a 1440x1080, esticado até às margens](imagem.png)

## Instalar

1. Descarrega o ZIP e extrai-o para uma pasta onde vá ficar, por exemplo `Documentos`.
2. Faz duplo clique em `instalar.bat`. Não precisa de administrador.
3. Abre o ROB RUN.

A partir daí arranca sozinho com o Windows. Se o Windows avisar que o ficheiro veio da Internet, podes ler o código antes de o correr: são scripts curtos.

## Painel da NVIDIA (só uma vez)

O script muda a resolução. É a placa gráfica que decide se a imagem fica esticada ou com barras pretas.

1. Abre o **Painel de Controlo NVIDIA** e vai a **Ajustar o tamanho e a posição do ambiente de trabalho**.
2. Escolhe **Ecrã inteiro** para esticar a imagem, ou **Proporção** para ficar com barras pretas.
3. Em **Efetuar o dimensionamento em**, escolhe **GPU** e aplica.

Se o instalador não mostrar a resolução que queres (por exemplo 1440x1080), cria-a em **Alterar resolução → Personalizar → Criar resolução personalizada**.

Os nomes dos menus podem variar com a versão do painel.

## Definições

Edita o `config.json` e corre o `instalar.bat` outra vez.

| Campo | O que faz | Com `0` |
|---|---|---|
| `jogo` | Nome do processo do jogo, sem `.exe` | (não se aplica) |
| `largura` e `altura` | Resolução a usar | A maior 4:3 que caiba no teu ecrã |
| `hz` | Taxa de atualização | A do teu ecrã ou, se não der, a mais próxima abaixo |

Exemplo para 1280x960 a 144 Hz:

```json
{
  "jogo": "ROB RUN",
  "largura": 1280,
  "altura": 960,
  "hz": 144
}
```

Para usar com outro jogo, muda o campo `jogo`. O nome do processo está no Gestor de Tarefas, no separador Detalhes.

## Se algo não funcionar

- **O ecrã não muda:** abre o `registo.txt`, que diz o que aconteceu de cada vez que o jogo abriu.
- **Ficou com barras pretas:** falta escolher **Ecrã inteiro** no painel da NVIDIA.
- **Tens vários monitores:** só muda o monitor principal.
- **O ecrã ficou em 4:3:** corre o `desinstalar.bat` ou reinicia o PC. A mudança nunca fica gravada no Windows.

## Como funciona

De dois em dois segundos, um script em PowerShell verifica se o jogo está aberto. Quando está, pede ao Windows para mudar a resolução do ecrã (`ChangeDisplaySettings`). Não altera ficheiros do jogo nem mexe na memória dele.

| Ficheiro | Função |
|---|---|
| `robrun-4x3.ps1` | Vigia o jogo e muda a resolução |
| `config.json` | Definições |
| `instalar.bat`, `instalar.ps1` | Criam o atalho de arranque |
| `desinstalar.bat`, `desinstalar.ps1` | Removem tudo e repõem a resolução |
| `iniciar-oculto.vbs` | Arranca o script sem abrir janela |

## Desinstalar

Corre o `desinstalar.bat` e apaga a pasta.

## Licença

[MIT](LICENSE): podes usar, alterar e partilhar.

Desenvolvido por [Rodrigo Abreu](https://github.com/rodrigoabreu970) com apoio de IA (Claude). Projeto independente, sem ligação aos criadores do ROB RUN nem à NVIDIA.
