# Sun Type 6 USB: implementação

Nada residente foi acrescentado. Cada tecla é atendida por quem já a recebe:
o kernel (lua), o compositor ou o Window Maker (atalhos).

```mermaid
flowchart LR
  K[teclado 0430:0005] --> U["hwdb: lua = KEY_COFFEE"]
  U --> W["wlmaker: KeyBindings"]
  U --> X["Window Maker: CommandKeys"]
  W -->|AppKey| R[app-keys.conf]
  X -->|big-wm-app-key| R
  W & X --> M["big-wm-media<br/>volume, brilho, aviso"]
  W & X --> L[big-wm-lock]
```

## Peças

| Arquivo | Pacote | Papel |
|---|---|---|
| `data/udev/61-big-wm-sun-type6.hwdb` | big-wm-session | `70066` vira `coffee`, só no `b0003v0430p0005` |
| `pkgbuild/big-wm-session.install` | big-wm-session | Relê só os eventos do `0430:0005` já conectado, para valer sem reiniciar |
| `data/xorg/61-big-wm-sun-type6.conf` | big-wm-session | X11: `compose:menu,eurosign:4` só neste teclado |
| `data/app-keys.conf` | big-wm-session | O que cada tecla faz em cada aplicativo, nas duas sessões |
| `session/bin/big-wm-app-key` | big-wm-session | X11: digita o atalho da regra (xdotool) |
| `session/bin/big-wm-media` | big-wm-session | Volume, mudo e brilho com o valor confirmado |
| `session/bin/big-wm-keyboard` | big-wm-session | Perfil do usuário: estado, pôr, tirar, migrar |
| `session/bin/big-wm-lock` | big-wm-session | Um bloqueio só por vez e aviso quando falha |
| `session/lib/big-wm-keyboard.sh` | big-wm-session | O `setxkbmap` global só quando o servidor está com outro layout |
| `wlmaker` 0234, 0235 | packages | Ações e opções novas do compositor |
| `windowmaker` 0039 | packages | `CommandKeys` |

## wlmaker

- **`AppKey`** (`"XF86Copy" = (AppKey, Copy);`) procura a regra do aplicativo
  em foco e envia as teclas pelo próprio assento. Funciona igual para clientes
  Wayland e XWayland, sem xdotool e sem processo novo. `native` entrega a
  tecla ao aplicativo e `none` não faz nada. Os modificadores saem pelas
  teclas que o mapa tem para eles (com `ctrl:swapcaps`, o Ctrl é o Caps), e
  uma letra que o layout em uso não tem (russo, grego) vem de outro layout.
- **`WindowRaiseLower`**, e `WindowRaise` e `WindowLower`, que não faziam nada.
- **`Repeat`** como terceiro item de um atalho: no máximo dez execuções por
  segundo, e para ao soltar. Só o teclado que segura a tecla repete.
- **`Keyboard.Devices`**: opções, modelo, layout ou variante de um teclado só,
  pelo `fabricante:produto` ou pelo nome. `AddOptions` soma às do sistema.
- **`Keyboard.AcuteCedilla`**: `Chromium`, `Always` ou `Never` (o padrão do
  wlmaker). Segura o acento agudo até a tecla seguinte; se for c, entrega
  `ccedilla`; se não, entrega o acento e a tecla como vieram. Reconhece o
  Chromium também em Flatpak e Snap. Se o foco muda, o acento guardado é
  descartado, como o aplicativo faria.
- **Tela bloqueada**: só volume, mudo, brilho, troca de console e o próprio
  bloqueio continuam valendo.

## Window Maker

`CommandKeys` em `~/GNUstep/Defaults/WindowMaker`: tecla = comando, com
`Repeat` (volume e brilho) ou `Release` (executa ao soltar, para a tecla
digitada não se misturar com a que está apertada). Uma janela com "Não ligar
teclas" nos atributos continua recebendo todas.

## Regras por aplicativo

`/usr/share/big-wm/app-keys.conf` é comentado. O usuário cria
`~/.config/big-wm/app-keys.conf` só com o que muda:

```ini
[terminal]
Copy = Ctrl+Insert

[meu-editor]
match = gedit, org.gnome.TextEditor
Find = Ctrl+Shift+F
```

Uma seção com o nome de uma do sistema soma à dela: as teclas do usuário vêm
antes, e um `match` nela acrescenta padrões. `;` depois de um espaço começa um
comentário. As duas sessões leem o arquivo do mesmo jeito.

No Wayland, `big-wm-keyboard reload` relê. No X11 vale na tecla seguinte.

## Volume e brilho

Volume por `wpctl` (ou `pactl`), sempre na saída padrão do momento. O brilho
é o do monitor da janela em foco: `brightnessctl` num painel interno e
`ddcutil` (DDC/CI) num externo.

Num monitor VGA real, o `ddcutil` levava 8 s por chamada e perdia uma
gravação de vez em quando. Por isso o script pula as verificações iniciais,
grava até ler o valor de volta e junta numa ordem só os passos que chegam
enquanto ele trabalha. Cada passo ficou em cerca de 0,3 s.

O aviso é uma notificação transitória que se atualiza no lugar. Sem suporte,
avisa uma vez por sessão.

## Bloqueio

`big-wm-lock` usa uma trava de arquivo (`flock`) enquanto o bloqueador abre:
toques repetidos dão um bloqueio só. Sem `XDG_RUNTIME_DIR` não há trava, mas
o bloqueador abre do mesmo jeito. Se nenhum bloqueador abre, sai com erro e
mostra "A tela não foi bloqueada". O i3lock encerrado com a sessão não conta
como falha.

## Perfil existente

O `big-wm-firstrun` chama `big-wm-keyboard migrate` a cada login. Ele age uma
vez por conta:

1. Só entram teclas que o usuário não usa. As de volume e brilho só mudam se
   ainda são as do padrão anterior.
2. O arquivo é gravado num temporário e trocado de uma vez, depois de uma
   cópia `*.bak-<data>`. Comentários, formatação e permissões ficam.
3. Um wlmaker sem `AppKey` recusaria a configuração inteira: com ele, as
   teclas não entram, e saem se o pacote for rebaixado.
4. O `~/.XCompose` só é criado em português e se não existir.

A sincronização do WPrefs não mexe nestas teclas.

## Desfazer

| O quê | Como |
|---|---|
| Na conta | `big-wm-keyboard undo` (tira só o que foi posto) |
| A lua, no sistema | `sudo ln -s /dev/null /etc/udev/hwdb.d/61-big-wm-sun-type6.hwdb && sudo systemd-hwdb update` e reconectar o teclado. **A tecla volta a desligar o computador.** |
| Compose no X11 | `/etc/X11/xorg.conf.d` com uma `InputClass` para `0430:0005` e `XkbOptions ""` |

## Limites conhecidos

- **VSCodium:** com o foco no terminal embutido, a tecla Undo suspende o
  programa (`Ctrl+Z`). De fora, o terminal e o editor são a mesma janela.
- **Compose, ´, c** (com o acento morto depois do Compose) dá "c" nos
  programas do Chromium. Compose, vírgula, c e ´, c dão ç.
- **X11 sem layout no `localectl`:** a tecla Compose só neste teclado precisa
  do `xorg-xinput`.
- **X11 nas máquinas virtuais e jogos:** a tecla é entregue à janela por um
  evento sintético, que alguns programas ignoram. No Wayland ela passa de
  verdade.
