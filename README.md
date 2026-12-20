<h1 align="center">⌨️ Teclado Sun Microsystems Type 6 USB</h1>

<p align="center">
  <b>O teclado Sun Type 6 USB (<code>0430:0005</code>) inteiro no Linux: a lua bloqueia a tela em vez de desligar o computador, Copy, Paste, Undo, Help e as outras teclas fazem o que está escrito nelas, e ´ + c dá ç em todo programa.</b><br>
  X11 (Window Maker) e Wayland (wlmaker). Parte do <a href="https://github.com/big-windowmaker">Big WindowMaker</a>.
</p>

<p align="center">
  <a href="https://github.com/big-windowmaker/keyboard-sun-microsystem-model-type-6/actions/workflows/ci.yml"><img src="https://github.com/big-windowmaker/keyboard-sun-microsystem-model-type-6/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <a href="https://github.com/big-windowmaker/keyboard-sun-microsystem-model-type-6/releases/tag/v1.0.1"><img src="https://img.shields.io/badge/vers%C3%A3o-1.0.1-informational" alt="Versão 1.0.1"></a>
  <img src="https://img.shields.io/badge/licen%C3%A7a-GPL--2.0--or--later-blue" alt="Licença GPL-2.0-or-later">
  <img src="https://img.shields.io/badge/USB-0430%3A0005-555" alt="USB 0430:0005">
  <img src="https://img.shields.io/badge/X11-Window%20Maker-2d85c6" alt="X11 (Window Maker)">
  <img src="https://img.shields.io/badge/Wayland-wlmaker-2d85c6" alt="Wayland (wlmaker)">
  <img src="https://img.shields.io/badge/Arch%20%7C%20Manjaro-pacote-1793d1" alt="Pacote para Arch e Manjaro">
</p>

<p align="center">
  <img src="docs/images/teclas.svg" width="100%" alt="Esquema das teclas especiais do Sun Type 6 USB. Bloco da esquerda: Help (F1 e atalhos), Stop (Esc), Again (refazer), Props (propriedades), Undo (desfazer), Front (frente ou fundo), Copy (copiar), Open (abrir), Paste (colar), Find (localizar) e Cut (recortar). Canto superior direito: mudo, volume menos e mais em passos de 5%, e a lua, que agora bloqueia a tela: antes, o código HID 0x70066 virava KEY_POWER e o logind desligava o computador; agora uma regra de hwdb só para o 0430:0005 o troca por KEY_COFFEE. Compose, vírgula e c fazem ç; AltGr+4 faz €; ´ e c fazem ç também nos programas do Chromium">
</p>
<p align="center"><sub>O que cada tecla especial faz no Big WindowMaker. Esquema fora de escala.</sub></p>

## 📑 Sumário

- [O que é](#-o-que-é) · [Capturas](#-capturas) · [Os problemas e as correções](#-os-problemas-e-as-correções)
- [O que cada tecla faz](#-o-que-cada-tecla-faz) · [Como funciona](#-como-funciona) · [Dados técnicos](#-dados-técnicos)
- [Instalar](#-instalar): [o pacote](#o-pacote-big-wm-sun-type6) · [as teclas no Big WindowMaker](#as-teclas-no-big-windowmaker) · [outras distribuições](#outras-distribuições)
- [Tutorial passo a passo](#-tutorial-passo-a-passo) · [Problemas comuns](#-problemas-comuns)
- [Conteúdo do repositório](#-conteúdo-do-repositório) · [Conferir e compilar](#-conferir-e-compilar) · [Desfazer](#-desfazer) · [Limites conhecidos](#-limites-conhecidos)
- [Documentação](#-documentação) · [Créditos](#-créditos) · [Licença](#-licença) · [In English](#-in-english)

## ✨ O que é

O Sun Type 6 USB é o teclado das estações Sun dos anos 1990 e 2000. Ele tem
onze teclas de função à esquerda (Help, Stop, Again, Props, Undo, Front, Copy,
Open, Paste, Find, Cut), uma tecla Compose, volume e mudo, e uma tecla com uma
**lua** que, no Linux, **desliga o computador** na hora, sem perguntar.

Este repositório faz o teclado inteiro funcionar, sem nenhum processo
residente: cada tecla é atendida por quem já a recebe, seja o kernel (a lua),
o compositor Wayland ou o Window Maker. São três partes:

| Parte | Onde vale | O que traz |
|---|---|---|
| **Pacote `big-wm-sun-type6`** (este repositório) | Qualquer Arch ou Manjaro, com ou sem o Big WindowMaker | A lua deixa de desligar o computador; Compose e € no X11; o modelo do `~/.XCompose` com a cedilha |
| **Patch do [big-wm](https://github.com/big-windowmaker/big-wm)** | Sessões do Big WindowMaker | O que cada tecla faz em cada programa (`app-keys.conf`), volume e brilho com aviso na tela, bloqueio, o `big-wm-keyboard`, e o aviso que oferece o pacote quando o teclado é conectado |
| **Patches do [packages](https://github.com/big-windowmaker/packages)** | wlmaker e Window Maker | `AppKey`, `AcuteCedilla` e opções por teclado no wlmaker; `CommandKeys` no Window Maker |

O pacote **não vem instalado com o Big WindowMaker**: só quem tem o teclado
precisa dele. Quando um Sun Type 6 USB é conectado (ou já está conectado no
login) e o pacote falta, a sessão mostra um aviso com o botão **Instalar**.

Os patches já entraram no big-wm
([#102](https://github.com/big-windowmaker/big-wm/pull/102)) e no packages
([#81](https://github.com/big-windowmaker/packages/pull/81)). Eles continuam
aqui, prontos para `git am` sobre as revisões de `patches/BASE`, com um CI que
os aplica, roda os testes e compila os pacotes.

## 📸 Capturas

<p align="center">
  <img src="docs/images/x11-status-volume.png" width="100%" alt="Window Maker do Big WindowMaker com um terminal. lsusb -d 0430:0005 mostra o Type 6 Keyboard; big-wm-keyboard status diz Sun Type 6 USB: event2, Tecla da lua: bloqueia a tela, wlmaker: tem as teclas especiais, Wayland e X11: teclas especiais no seu perfil, ~/.XCompose do Big WindowMaker; udevadm info e systemd-hwdb query dão KEYBOARD_KEY_70066=coffee. No canto superior direito, o aviso de Volume com a barra em 65%">
  <br><sub>A sessão X11 com o teclado conectado: o estado do perfil, a lua protegida no hwdb e o aviso da tecla de volume.</sub>
</p>

<table>
  <tr>
    <td width="52%"><img src="docs/images/help-atalhos.png" alt="Boas-vindas do Big WindowMaker com o diálogo Atalhos aberto: trocar de janela Alt+Tab, Terminal Ctrl+Alt+T, Arquivos Super+E, Buscar programas Alt+Space, histórico da área de transferência Super+V, Bloquear a tela Super+L, Fechar a janela Alt+F4, Minimizar Alt+M, Captura de tela Print, Próxima área de trabalho Ctrl+Alt+Right"></td>
    <td>
      <b>Help na área de trabalho</b><br>
      Com nenhum programa em foco, a tecla Help abre os atalhos do Big
      WindowMaker (<code>big-wm-welcome --shortcuts</code>). Num programa,
      ela é o F1 dele.<br><br>
      <b>Como foram feitas</b><br>
      As capturas são do Window Maker do Big WindowMaker, num X aninhado
      (Xwayland dentro de um wlmaker sem monitor) e numa conta de teste com
      o perfil aplicado, nesta máquina, com o teclado conectado. O aviso de
      volume é o <code>big-wm-media</code> de verdade; só o
      <code>wpctl</code> foi trocado por um de teste, para não mexer no som.
    </td>
  </tr>
</table>

## 🩺 Os problemas e as correções

| Problema | Causa | Correção |
|---|---|---|
| A lua desliga o computador | O kernel entrega o código HID `0x70066` como `KEY_POWER`, e o logind trata como o botão de energia | Regra de hwdb só para o `0430:0005`: a lua vira `KEY_COFFEE` (bloquear a tela) |
| ´ e c dão **ć** no VSCodium, navegadores e Electron | O Chromium compõe acentos com uma tabela própria, sem a exceção do português | O wlmaker entrega o `ç` pronto a esses programas (`Keyboard.AcuteCedilla`) |
| Compose, ' e c dão **ć** | A tabela Compose do pt_BR só troca `dead_acute` + c | `~/.XCompose` com seis sequências, se a conta ainda não tem um |
| Copy, Paste, Undo, Front... não fazem nada | Chegam com o keysym certo, mas quase nenhum programa os atende | Ação por aplicativo nas duas sessões (`app-keys.conf`) |
| Volume e brilho não fazem nada no X11 | Nenhum programa da sessão X11 atendia as teclas multimídia | `CommandKeys` no Window Maker |

O diagnóstico completo, com os códigos lidos do teclado, está em
[docs/01-diagnostico.md](docs/01-diagnostico.md). Duas revisões do código,
antes e depois da publicação, acharam e corrigiram falhas do próprio trabalho
(bloqueio sem `XDG_RUNTIME_DIR`, regras do usuário que apagavam as do
sistema, um hwdb que escondia as atualizações do sistema, uma tecla que o
Window Maker pegava de volta sem fim, atalhos que valiam com a tela
bloqueada, entre outras); a lista está em
[docs/03-validacao.md](docs/03-validacao.md#revisão).

## 🎹 O que cada tecla faz

| Tecla | No programa em foco | Na área de trabalho |
|---|---|---|
| **Help** | F1 | Atalhos do Big WindowMaker (com o `big-wm-welcome`) |
| **Stop** | Esc | |
| **Again** | Refazer (Ctrl+Shift+Z; Ctrl+Y no LibreOffice, GIMP...) | |
| **Props** | Propriedades do item no gerenciador de arquivos; nos outros programas, as preferências | Preferências |
| **Undo** | Desfazer | |
| **Front** | Põe a janela na frente ou no fundo | |
| **Copy**, **Cut**, **Paste** | Copiar, recortar, colar. Nos terminais conhecidos (foot, kitty, Konsole, GNOME Terminal e outros), Copy e Paste usam Ctrl+Shift e **não interrompem o programa** | |
| **Open** | Abrir | Pasta pessoal |
| **Find** | Localizar | |
| **Compose** | Compose, vírgula, c = ç; AltGr+4 = € | |
| **Volume**, **mudo** | Saída de som em uso, 5% por passo, com o valor na tela | |
| **Shift + volume** | Brilho do monitor em foco (notebook ou DDC/CI) | |
| **Shift + mudo** | Configurações > Monitores | |
| **Lua** | Bloqueia a tela, como Super+L | |

Num terminal, Undo, Again, Cut e Open não fazem nada, para não suspender nem
apagar o que está rodando. Para mudar o que uma tecla faz num programa, crie
`~/.config/big-wm/app-keys.conf` só com o que muda:

```ini
[meu-editor]
match = gedit, org.gnome.TextEditor
Find = Ctrl+Shift+F
```

Uma seção com o nome de uma do padrão, como `[terminal]`, soma à dela: as
teclas que você puser valem antes, e um `match` acrescenta programas sem tirar
os que já estavam. O padrão, comentado, fica em
`/usr/share/big-wm/app-keys.conf`. Os valores possíveis: uma combinação
(`Ctrl+Shift+F`), `exec: comando` (roda um programa), `native` (entrega a
tecla como veio) ou `none` (não faz nada).

## 🧩 Como funciona

```mermaid
flowchart LR
  T["Sun Type 6 USB<br/>0430:0005"] -->|"lua: HID 0x70066"| H["kernel + hwdb<br/>61-big-wm-sun-type6.hwdb"]
  H -->|KEY_COFFEE| B["big-wm-lock<br/>bloqueia a tela"]
  H -. "sem o pacote: KEY_POWER" .-> P["logind<br/>desliga o computador"]
  T -->|"Copy, Paste, Undo..."| C{sessão}
  C -->|Wayland| W["wlmaker<br/>AppKey"]
  C -->|X11| X["Window Maker<br/>CommandKeys → big-wm-app-key"]
  W --> R["app-keys.conf<br/>ação no programa em foco"]
  X --> R
  T -->|"volume, mudo, Shift"| M["big-wm-media<br/>volume, brilho, aviso"]
```

- **A lua** é resolvida no kernel, antes de qualquer sessão: o logind lê o
  teclado por conta própria (o udev marca o teclado como `power-switch`), e
  um atalho no compositor não o impediria de desligar. A regra vale só para o
  `0430:0005`: o botão do gabinete, a tampa do notebook e os outros teclados
  não mudam.
- **As teclas de função** chegam às sessões com o keysym certo (`XF86Copy`,
  `Undo`, `SunProps`...). O wlmaker (ação `AppKey`) e o Window Maker
  (`CommandKeys` + `big-wm-app-key`) procuram a regra do programa em foco no
  `app-keys.conf` e mandam a combinação dele.
- **A cedilha:** no X11, o `~/.XCompose`; nos programas do Chromium, que
  ignoram esse arquivo, o wlmaker entrega o `ç` pronto
  (`Keyboard.AcuteCedilla`).

Os detalhes de cada peça estão em [docs/02-implementacao.md](docs/02-implementacao.md).

## 📐 Dados técnicos

### O teclado

| | |
|---|---|
| Modelo | Sun Microsystems Type 6 USB (`lsusb`: *Fujitsu Component Limited Type 6 Keyboard*) |
| USB | `0430:0005`, uma interface HID de teclado (`03/01/01`), um só dispositivo de evento |
| Marca do udev | `power-switch`: o logind ouve as teclas de energia dele |
| Mouse Sun (`0430:0100`) | Outro dispositivo; não é tocado |
| Layout testado | `us(intl)` com `LANG=pt_BR.UTF-8`, kernel 6.18 |

### Os códigos das teclas

Lidos do mapa do kernel (`EVIOCGKEYCODE_V2`) e conferidos apertando cada
tecla com o teclado tomado por um programa de captura.

| Tecla | Código HID | Tecla do kernel | Keysym |
|---|---|---|---|
| Help | `70075` | `KEY_HELP` | `Help` |
| Stop | `70078` | `KEY_STOP` | `Cancel` |
| Again | `70079` | `KEY_AGAIN` | `Redo` |
| Props | `70076` | `KEY_PROPS` | `SunProps` |
| Undo | `7007a` | `KEY_UNDO` | `Undo` |
| Front | `70077` | `KEY_FRONT` | `SunFront` |
| Copy | `7007c` | `KEY_COPY` | `XF86Copy` |
| Open | `70074` | `KEY_OPEN` | `XF86Open` |
| Paste | `7007d` | `KEY_PASTE` | `XF86Paste` |
| Find | `7007e` | `KEY_FIND` | `Find` |
| Cut | `7007b` | `KEY_CUT` | `XF86Cut` |
| Mudo, Volume −, Volume + | `7007f`, `70081`, `70080` | `KEY_MUTE`, `KEY_VOLUMEDOWN`, `KEY_VOLUMEUP` | `XF86AudioMute`, `XF86AudioLowerVolume`, `XF86AudioRaiseVolume` |
| Compose | `70065` | `KEY_COMPOSE` | `Menu`; `Multi_key` com `compose:menu` |
| Lua, sem o pacote | `70066` | `KEY_POWER` | `XF86PowerOff` |
| **Lua, com o pacote** | `70066` | **`KEY_COFFEE`** | **`XF86ScreenSaver`** |

### O pacote big-wm-sun-type6

| | |
|---|---|
| Versão | `1.0.1` (`pkgbuild/PKGBUILD`, a mesma do `Makefile`) |
| Arquitetura | `any` (só arquivos de configuração) |
| Depende de | `systemd` (o udev e o `systemd-hwdb`) |
| Compilar | `git`; testes: `xkeyboard-config` e `shellcheck` |
| Opcionais | `xorg-server`, `big-wm-session`, `wlmaker` (`1:0.8.r96.g5576886-29` ou mais novo), `windowmaker` (`1:0.96.0.r130.g558e67f-29` ou mais novo) |
| No Big WindowMaker | Opcional do `big-wm-session`, não dependência: a sessão o sugere só com o teclado conectado (`big-wm-keyboard suggest`) |
| Testes no `check()` | 26: o hwdb compilado muda só a lua do `0430:0005`, as opções do Xorg existem no `xkeyboard-config`, o `XCompose`, o `.install` com um `/sys` de mentira, o `make install` e o ShellCheck |
| Ao instalar ou atualizar | Recompila o hwdb (`systemd-hwdb --usr update`) e relê só os eventos do Sun conectado: a lua vale na hora |
| Ao remover | Faz o mesmo e avisa que a lua volta a desligar o computador |

| Arquivo instalado | Conteúdo |
|---|---|
| `/usr/lib/udev/hwdb.d/61-big-wm-sun-type6.hwdb` | `evdev:input:b0003v0430p0005*` → `KEYBOARD_KEY_70066=coffee` |
| `/usr/share/X11/xorg.conf.d/61-big-wm-sun-type6.conf` | `InputClass` com `MatchUSBID "0430:0005"` e `XkbOptions "compose:menu,eurosign:4"` |
| `/usr/share/big-wm-sun-type6/XCompose` | `include "%L"` e as seis sequências da cedilha (´ c, ´ C, Compose ´ c...) |

## 📦 Instalar

### O pacote big-wm-sun-type6

Para Arch, Manjaro e Big WindowMaker. É o primeiro passo, e o mais
importante: a lua deixa de desligar o computador.

```sh
sudo pacman -S --needed base-devel git
git clone https://github.com/big-windowmaker/keyboard-sun-microsystem-model-type-6.git
cd keyboard-sun-microsystem-model-type-6/pkgbuild
makepkg -si
```

O `makepkg -s` instala as dependências de compilação (`xkeyboard-config` e
`shellcheck`, para os testes) e compila a versão da tag (`v1.0.1`). Para
compilar a cópia local, com commits que ainda não têm tag:
`BWMSUN_SOURCE="git+file://$PWD/.." makepkg -si`.

Fora do Big WindowMaker, a lua passa a enviar `XF86ScreenSaver`, que o seu
ambiente pode ligar ao bloqueio da tela.

Se o `pacman` recusar porque os arquivos já existem no `big-wm-session`, ele é
de uma versão anterior destes patches, que ainda os instalava: instale tudo
junto, como na seção seguinte.

### As teclas no Big WindowMaker

Vêm nos pacotes `big-wm-session` (compilado do big-wm `76a0c9e` em diante),
`wlmaker` (`1:0.8.r96.g5576886-29` ou mais novo) e `windowmaker`
(`1:0.96.0.r130.g558e67f-29` ou mais novo): os patches já entraram no
[big-wm](https://github.com/big-windowmaker/big-wm/pull/102) e no
[packages](https://github.com/big-windowmaker/packages/pull/81). Quando o
repositório `[big-wm]` trouxer essas versões, basta `sudo pacman -Syu` (e o
`big-wm-sun-type6`, se você tem o teclado). Até lá, os pacotes saem daqui.
Compile os quatro e instale-os numa transação só do `pacman`: um
`big-wm-session` de uma versão anterior destes patches, que ainda tinha o
hwdb e o arquivo do Xorg, passa os dois ao `big-wm-sun-type6` sem conflito.
O `big-wm-session` novo não depende do `big-wm-sun-type6`; quem não tem o
teclado pode deixá-lo de fora do comando.

```sh
cd keyboard-sun-microsystem-model-type-6
(cd pkgbuild && makepkg -s)
tools/prepare.sh /tmp/w
(cd /tmp/w/packages/windowmaker && makepkg -s)
(cd /tmp/w/packages/wlmaker && makepkg -s)
(cd /tmp/w/big-wm/pkgbuild && makepkg -s)
sudo pacman -U $(cd pkgbuild && makepkg --packagelist) \
	$(cd /tmp/w/packages/windowmaker && makepkg --packagelist) \
	$(cd /tmp/w/packages/wlmaker && makepkg --packagelist) \
	$(cd /tmp/w/big-wm/pkgbuild && makepkg --packagelist)
```

O `makepkg -s` pede a senha para instalar as dependências de compilação; os
testes de cada pacote rodam no `check()`. O último `makepkg` gera todos os
pacotes do big-wm (sessões, temas, bloqueio, boas-vindas...); no Big
WindowMaker todos eles já estão instalados. Se o `pacman` falar em
*downgrade*, é esperado: o `big-wm-session` instalado foi compilado de uma
revisão mais nova do big-wm que a dos patches (`patches/BASE`).

Depois de instalar, saia da sessão e entre de novo, e siga o
[tutorial](#-tutorial-passo-a-passo) a partir do passo 3.

### Outras distribuições

O mais importante é impedir que a lua desligue o computador. Isto vale para
qualquer distribuição com systemd:

```sh
sudo install -Dm644 data/udev/61-big-wm-sun-type6.hwdb /etc/udev/hwdb.d/61-big-wm-sun-type6.hwdb
# Recompila onde o hwdb do sistema já está: em /usr (Arch, Manjaro), um
# /etc/udev/hwdb.bin novo esconderia as mudanças do hwdb até o boot seguinte.
if [ -e /usr/lib/udev/hwdb.bin ] && [ ! -e /etc/udev/hwdb.bin ]; then
	sudo systemd-hwdb --usr update
else
	sudo systemd-hwdb update
fi
sudo udevadm trigger --subsystem-match=input --action=change
```

Confira como no [passo 3 do tutorial](#3-confira-a-lua-sem-apertá-la)
(`KEYBOARD_KEY_70066=coffee`). No X11, para a tecla Compose compor e AltGr+4
fazer €, só neste teclado:

```sh
sudo install -Dm644 data/xorg/61-big-wm-sun-type6.conf /etc/X11/xorg.conf.d/61-big-wm-sun-type6.conf
```

O arquivo dá a este teclado só `compose:menu,eurosign:4`: as opções que o
`localectl` tem para os outros teclados (como `grp:alt_shift_toggle`) não
valem nele. Se você usa alguma, acrescente-a no `XkbOptions` do arquivo.

Para a cedilha nos programas GTK, Qt e X11, copie
[`data/XCompose`](data/XCompose) para `~/.XCompose` (ou acrescente as linhas
dele ao seu). No Big WindowMaker, o `big-wm-keyboard` faz isso.

## 🧭 Tutorial passo a passo

Do teclado na caixa até todas as teclas funcionando. **Não aperte a lua antes
do passo 4**: sem o pacote, ela desliga o computador na hora.

### 1. Conecte e identifique o teclado

```console
$ lsusb -d 0430:0005
Bus 002 Device 004: ID 0430:0005 Fujitsu Component Limited Type 6 Keyboard
```

Se não aparecer nada, o teclado não é o Type 6 USB: um teclado Sun com o
conector antigo (mini-DIN), ligado por um adaptador, aparece com o código do
adaptador, e este projeto só conhece o `0430:0005`. O mouse Sun aparece como
`0430:0100` e não é tocado.

### 2. Instale o pacote

```sh
git clone https://github.com/big-windowmaker/keyboard-sun-microsystem-model-type-6.git
cd keyboard-sun-microsystem-model-type-6/pkgbuild
makepkg -si
```

Os testes rodam durante a compilação; no fim, o `pacman` pede a senha e
instala. Não precisa reconectar o teclado nem reiniciar.

No Big WindowMaker com os patches, este passo pode começar sozinho: ao
conectar o teclado, aparece o aviso **Teclado Sun Type 6 USB conectado**.
**Instalar** abre o Adicionar/remover programas (pamac) com o
`big-wm-sun-type6`, depois que ele estiver no repositório `[big-wm]`; sem o
pamac, um terminal com `sudo pacman -S big-wm-sun-type6`. **Não avisar mais**
cala o aviso nesta conta.

### 3. Confira a lua sem apertá-la

O `eventN` do teclado está em `/proc/bus/input/devices`, no bloco com
`Vendor=0430 Product=0005`:

```console
$ grep -A5 'Vendor=0430 Product=0005' /proc/bus/input/devices | grep -o 'event[0-9]*'
event2
$ udevadm info -q property -n /dev/input/event2 | grep 70066
KEYBOARD_KEY_70066=coffee
```

No Big WindowMaker, o `big-wm-keyboard status` mostra tudo de uma vez:

```console
$ big-wm-keyboard status
Sun Type 6 USB: event2
Tecla da lua: bloqueia a tela
wlmaker: tem as teclas especiais
Wayland: teclas especiais no seu perfil
X11: teclas especiais no seu perfil
~/.XCompose: do Big WindowMaker (acento agudo e c fazem ç)
```

### 4. Aperte a lua

**Só se o passo 3 deu `KEYBOARD_KEY_70066=coffee`** (ou "Tecla da lua:
bloqueia a tela"). No Big WindowMaker, a tela bloqueia. Se o passo 3 não deu
isso, desconecte o teclado, conecte de novo e confira outra vez; se continuar,
veja [Problemas comuns](#-problemas-comuns).

### 5. Instale as teclas no Big WindowMaker

Siga [As teclas no Big WindowMaker](#as-teclas-no-big-windowmaker), saia da
sessão e entre de novo. No primeiro login de cada sessão (X11 e Wayland), o
`big-wm-firstrun` põe as teclas no seu perfil, uma vez por conta. Para pôr
nas duas agora, ou de novo depois de um `undo`:

```sh
big-wm-keyboard apply
```

### 6. Teste cada tecla

| Teste | Resultado esperado |
|---|---|
| Num editor de texto, escreva algo e aperte **Undo**, depois **Again** | Desfaz e refaz |
| Selecione um texto, **Copy**; noutro lugar, **Paste** | Cola o texto |
| No terminal, selecione um texto e aperte **Copy** | Copia, e o programa que está rodando **não** é interrompido |
| **Find** no navegador | Abre a busca da página |
| **Front** com duas janelas sobrepostas | A de trás vem para a frente; de novo, ela volta para o fundo |
| **Props** no gerenciador de arquivos, com um arquivo selecionado | Abre as propriedades dele |
| **Help** com nenhum programa em foco | Abre os atalhos do Big WindowMaker |
| **Volume +** e **Volume −** | O volume muda de 5 em 5%, com o aviso na tela |
| **Shift + Volume +** | O brilho do monitor em foco sobe |
| **´** e **c** no VSCodium ou no navegador | ç |
| **Compose**, **,** e **c** | ç |
| **AltGr + 4** | € |

O roteiro completo, tecla por tecla e sessão por sessão, está em
[docs/03-validacao.md](docs/03-validacao.md#roteiro-com-o-teclado).

### 7. Personalize

Crie `~/.config/big-wm/app-keys.conf` só com o que muda (veja
[O que cada tecla faz](#-o-que-cada-tecla-faz)) e releia sem sair da sessão:

```sh
big-wm-keyboard reload
```

Para o brilho de um monitor externo, instale o `ddcutil`. Para tirar as
teclas do seu perfil, `big-wm-keyboard undo`; para o resto, veja
[Desfazer](#-desfazer).

## 🆘 Problemas comuns

| Sintoma | O que fazer |
|---|---|
| `pacman`: *exists in filesystem (owned by big-wm-session)* | O `big-wm-session` instalado é de uma versão anterior destes patches. Instale os quatro pacotes juntos, num só `pacman -U` ([como](#as-teclas-no-big-windowmaker)). |
| O passo 3 não dá `coffee` | Desconecte e conecte o teclado. Se continuar, veja se existe um `/etc/udev/hwdb.bin` (`pacman -Qo /etc/udev/hwdb.bin` diz que é de ninguém): ele vale no lugar do hwdb do sistema. Apague-o e rode `sudo systemd-hwdb --usr update`. |
| O aviso "Teclado Sun Type 6 USB conectado" não aparece | Ele só aparece nas sessões Big WindowMaker com os patches, com a lua sem proteção e sem o pacote; e não depois de **Não avisar mais** (veja [Desfazer](#-desfazer)). `big-wm-keyboard suggest` chama de novo. |
| `big-wm-keyboard status` diz "wlmaker: não tem as teclas especiais" | O wlmaker instalado é anterior ao `-29`: instale o do passo 5. |
| Copy num terminal envia Ctrl+C | O terminal não está na lista. Acrescente-o no `match` de uma seção `[terminal]` do seu `~/.config/big-wm/app-keys.conf`. |
| Compose não compõe no X11 | Confira se o `xorg-server` está instalado e se o arquivo `/usr/share/X11/xorg.conf.d/61-big-wm-sun-type6.conf` existe; sem layout no `localectl`, a Compose só neste teclado precisa do `xorg-xinput`. Saia da sessão e entre de novo. |
| ´ e c dão ć no VSCodium (Wayland) | O `Keyboard.AcuteCedilla` do `~/.config/wlmaker/Config.plist` deve ser `"Chromium"` (o padrão em português) ou `"Always"`. |
| Brilho de monitor externo não muda | Instale o `ddcutil` e ative o DDC/CI no menu do monitor. |
| Quero a lua desligando de novo | Veja [Desfazer](#-desfazer). |

## 🗂 Conteúdo do repositório

```text
data/                   o que o pacote big-wm-sun-type6 instala
  udev/                 a regra da lua (hwdb)
  xorg/                 a Compose e o € só neste teclado (X11)
  XCompose              a cedilha, modelo do ~/.XCompose
pkgbuild/               PKGBUILD e .install do big-wm-sun-type6 (o mesmo do packages)
Makefile                make check, make install
tests/run.sh            testes do pacote (o check() do PKGBUILD)
patches/
  BASE                  commits do big-wm e do packages em que os patches aplicam
  big-wm/               o trabalho no big-wm (git am)
  packages/             as receitas: big-wm-sun-type6 nova, wlmaker e windowmaker com os patches (git am)
  wlmaker/              0234 e 0235, legíveis (os mesmos que vão no packages)
  windowmaker/          0039 e 0040, legíveis
docs/                   diagnóstico, implementação e validação
  images/               as imagens deste README
tools/prepare.sh        clona os dois repositórios e aplica os patches
tools/check.sh          confere tudo (o que o CI roda)
tools/teclas-svg.py     gera docs/images/teclas.svg
AUTHORS                 autoria e créditos
LICENSES/Apache-2.0.txt licença dos patches do wlmaker
```

## 🔧 Conferir e compilar

```sh
make check                # testes do pacote big-wm-sun-type6
tools/check.sh            # o mesmo, e os patches aplicam, testes passam, somas e cópias batem
tools/prepare.sh /tmp/w   # só prepara os clones com os patches
```

O `tools/check.sh` precisa de `git`, `bash` e `python`. O `shellcheck`, o
`msgfmt`, o `systemd-hwdb` e o `makepkg` (que confere a `.SRCINFO` inteira)
entram na conferência quando estão instalados; o que ficou de fora aparece na
última linha. Do ShellCheck, só reprova um aviso que o patch traz: os que já
existem no big-wm de base aparecem como aviso.

O CI faz o mesmo; compila o `big-wm-sun-type6` e o confere com o `namcap`,
instala-o num contêiner Manjaro, confere a lua no hwdb do sistema, remove-o e
confere que ela voltou, e testa a troca de dono dos arquivos com um
`big-wm-session` antigo e que o novo não puxa o pacote; roda a suíte inteira
do big-wm (`tests/run.sh`) com o patch e o empacota; e compila o
`windowmaker` e o `wlmaker` com os patches, com os testes de cada um, pelo
[`ci/build-package.sh`](https://github.com/big-windowmaker/packages/blob/main/ci/build-package.sh)
do packages. Para levar o trabalho aos repositórios de destino:

```sh
tools/prepare.sh /tmp/w
cd /tmp/w/big-wm && git log --oneline -1    # o commit pronto, para um PR
```

## 🔙 Desfazer

Nos comandos abaixo, "recompilar o hwdb" é o mesmo `if` de
[Outras distribuições](#outras-distribuições) (no Arch e no Manjaro,
`sudo systemd-hwdb --usr update`).

| O quê | Como |
|---|---|
| Na conta | `big-wm-keyboard undo` (tira só o que o `apply` pôs e continua como foi posto) |
| O pacote | `sudo pacman -R big-wm-sun-type6`: ele relê o teclado sozinho. **A lua volta a desligar o computador**, e no Big WindowMaker a sessão volta a sugerir o pacote enquanto o teclado estiver conectado. |
| O aviso que sugere o pacote | **Não avisar mais** no próprio aviso; para voltar a ser avisado, `rm ~/.config/big-wm/migrations/special-keys-sun-type6-suggest` |
| A lua, instalada à mão | `sudo rm /etc/udev/hwdb.d/61-big-wm-sun-type6.hwdb`, recompilar o hwdb e reconectar o teclado. **A lua volta a desligar o computador.** |
| Compose no X11, pacote | `NoExtract = usr/share/X11/xorg.conf.d/61-big-wm-sun-type6.conf` no `/etc/pacman.conf` e `sudo rm /usr/share/X11/xorg.conf.d/61-big-wm-sun-type6.conf`. Sem o arquivo, a sessão também deixa de pôr as opções. |
| Compose no X11, instalada à mão | `sudo rm /etc/X11/xorg.conf.d/61-big-wm-sun-type6.conf` |

Uma `InputClass` em `/etc/X11/xorg.conf.d` não desfaz o arquivo do pacote: o
Xorg lê o `/usr/share/X11/xorg.conf.d` depois, e ele vence.

Quem rodou `systemd-hwdb update` (sem `--usr`) no Arch ou no Manjaro tem um
`/etc/udev/hwdb.bin` que nenhum pacote instalou (`pacman -Qo
/etc/udev/hwdb.bin` diz que é de ninguém). Ele vale no lugar do
`/usr/lib/udev/hwdb.bin` e o systemd só o refaz no boot seguinte a uma
atualização: até lá, remover este hwdb não muda nada. Apague-o e recompile com
`sudo systemd-hwdb --usr update`.

## 🚧 Limites conhecidos

- **VSCodium:** com o foco no terminal embutido, Undo suspende o programa
  (`Ctrl+Z`). De fora, o terminal e o editor são a mesma janela.
- **Compose, ´, c** (o acento morto depois do Compose) dá "c" nos programas do
  Chromium. Compose, vírgula, c e ´, c dão ç.
- **X11 sem layout no `localectl`:** a tecla Compose só neste teclado precisa
  do `xorg-xinput`.
- **X11 em máquinas virtuais e jogos:** a tecla vai à janela por um evento
  sintético (`XSendEvent`), que alguns programas ignoram (o xterm, por
  padrão). No Wayland ela passa de verdade.
- **X11, Sun conectado no meio da sessão:** até o próximo login ele fica sem
  as opções do `localectl` (como `grp:alt_shift_toggle`), só com as dele.
- **Terminal que não está na lista:** Copy envia Ctrl+C. Acrescente-o num
  `match` do seu `~/.config/big-wm/app-keys.conf`.
- As ações com o teclado físico numa sessão com os pacotes instalados ainda
  dependem do [roteiro de validação](docs/03-validacao.md#roteiro-com-o-teclado).
  Os códigos de todas as teclas já foram conferidos no teclado real.

## 📚 Documentação

- [Diagnóstico](docs/01-diagnostico.md): o teclado, os códigos e as causas
- [Implementação](docs/02-implementacao.md): as peças e como se ligam
- [Validação](docs/03-validacao.md): o que foi testado, como, e o roteiro com o teclado

## 🙏 Créditos

**Autor:** Rafael Ruscher <rruscher@gmail.com>: o diagnóstico, o pacote
`big-wm-sun-type6`, os patches do big-wm, do wlmaker e do Window Maker, os
testes e a documentação.

**Mantenedores do Big WindowMaker:** Rafael Ruscher <rruscher@gmail.com> e
Barnabé Di Kartola <barnabedikartola@gmail.com>.

**Agradecimentos especiais:** Alfredo Kojima (pelo [Window Maker](https://www.windowmaker.org/)),
Philipp Kaeser (pelo [wlmaker](https://github.com/phkaeser/wlmaker)), Bruno Gonçalves (pelo
[BigLinux](https://www.biglinux.com.br/)) e Tales A. Mendonça (pela BigCommunity).

Os patches do wlmaker e do Window Maker modificam programas dos seus autores,
que continuam sendo deles. Sun e Sun Microsystems são marcas registradas da
Oracle e de suas afiliadas; este projeto não tem relação com a Oracle, e o
nome só descreve o teclado que ele faz funcionar. Veja também
[AUTHORS](AUTHORS).

## 📄 Licença

GPL-2.0-or-later, como o big-wm ([LICENSE](LICENSE)). Os patches do wlmaker
seguem a licença dele, Apache-2.0
([LICENSES/Apache-2.0.txt](LICENSES/Apache-2.0.txt)), e os do Window Maker, a
do Window Maker (GPL-2.0-or-later).

## 🌎 In English

Full support for the **Sun Microsystems Type 6 USB keyboard** (`0430:0005`)
in Big WindowMaker, on X11 (Window Maker) and Wayland (wlmaker):

- The **moon key no longer powers the computer off.** The kernel reports it
  as `KEY_POWER`, which logind obeys. A hwdb rule for this keyboard only
  remaps it to `KEY_COFFEE` (lock the screen).
- **Help, Stop, Again, Props, Undo, Front, Copy, Open, Paste, Find and Cut**
  do what their labels say in the focused application, per application
  (`app-keys.conf`). In the known terminals, Copy never sends Ctrl+C.
- **Volume, mute and brightness** with an on-screen value; Shift+volume sets
  the brightness of the focused monitor (backlight or DDC/CI).
- **Acute + c gives ç** everywhere, Chromium and Electron included.

The keyboard-only part is the **`big-wm-sun-type6`** package (version 1.0.1),
built from [`pkgbuild/PKGBUILD`](pkgbuild/PKGBUILD) on any Arch or Manjaro
(`cd pkgbuild && makepkg -si`): the hwdb rule for the moon key and the Xorg
snippet for Compose, with an `.install` that reloads a keyboard that is
already connected. **Do not press the moon key before checking** that
`udevadm info -q property -n /dev/input/eventN | grep 70066` prints
`KEYBOARD_KEY_70066=coffee`. [`data/`](data/) has the same files and an
XCompose file for other distributions (see
[Outras distribuições](#outras-distribuições) for the commands).

The package is optional in Big WindowMaker: `big-wm-session` does not depend
on it. When a Sun Type 6 USB keyboard is connected (or already connected at
login) and the package is missing, the session shows a notification with an
**Install** button (`big-wm-keyboard suggest`, run by an autostart entry and
by a udev rule for `0430:0005` through the systemd user manager).

This repository also holds the patches for
[big-wm](https://github.com/big-windowmaker/big-wm) and
[packages](https://github.com/big-windowmaker/packages), ready for `git am`,
and a CI that applies them, runs the tests and builds the package and the
patched big-wm, wlmaker and Window Maker. The patches are merged into big-wm
(#102) and packages (#81). Until the `[big-wm]` package repository ships
those versions, build the packages from here (`tools/prepare.sh` and `makepkg`) and install them
together with `big-wm-sun-type6` in a single `pacman -U`. The documentation
in `docs/` is in Brazilian Portuguese.

Author: Rafael Ruscher <rruscher@gmail.com>. Maintainers of Big WindowMaker:
Rafael Ruscher and Barnabé Di Kartola. License: GPL-2.0-or-later (the
wlmaker patches: Apache-2.0). Sun and Sun Microsystems are trademarks of
Oracle and its affiliates; this project is not affiliated with Oracle.
