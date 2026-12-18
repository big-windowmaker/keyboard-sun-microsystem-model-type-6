<h1 align="center">Teclado Sun Microsystems Type 6 USB</h1>

<p align="center">
  <b>O teclado Sun Type 6 USB (<code>0430:0005</code>) inteiro no Linux: a lua bloqueia em vez de desligar, Copy, Paste, Undo, Help e as outras teclas fazem o que está escrito nelas, e ´ + c dá ç em todo programa.</b><br>
  X11 (Window Maker) e Wayland (wlmaker). Parte do <a href="https://github.com/big-windowmaker">Big WindowMaker</a>.
</p>

<p align="center">
  <a href="https://github.com/big-windowmaker/keyboard-sun-microsystem-model-type-6/actions/workflows/ci.yml"><img src="https://github.com/big-windowmaker/keyboard-sun-microsystem-model-type-6/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <img src="https://img.shields.io/badge/licen%C3%A7a-GPL--2.0--or--later-blue" alt="Licença GPL-2.0-or-later">
  <img src="https://img.shields.io/badge/USB-0430%3A0005-555" alt="USB 0430:0005">
</p>

## 📑 Sumário

- [O que é](#-o-que-é)
- [Os problemas e as correções](#-os-problemas-e-as-correções)
- [O que cada tecla faz](#-o-que-cada-tecla-faz)
- [Instalar](#-instalar): [Big WindowMaker](#big-windowmaker) · [outras distribuições](#outras-distribuições)
- [Conteúdo do repositório](#-conteúdo-do-repositório)
- [Conferir e compilar](#-conferir-e-compilar)
- [Desfazer](#-desfazer)
- [Limites conhecidos](#-limites-conhecidos)
- [Documentação](#-documentação) · [Licença](#-licença) · [In English](#-in-english)

## ✨ O que é

O Sun Type 6 USB tem onze teclas de função à esquerda (Help, Stop, Again,
Props, Undo, Front, Copy, Open, Paste, Find, Cut), uma tecla Compose, volume e
mudo, e uma tecla com uma **lua** que, no Linux, **desliga o computador**.

Este repositório reúne o trabalho que faz o teclado funcionar no Big
WindowMaker. Ele foi feito sem nenhum processo residente: cada tecla é
atendida por quem já a recebe, seja o kernel (a lua), o compositor Wayland ou
o Window Maker.

O código vai para dois repositórios da organização, e aqui ficam os patches
deles, prontos para `git am`, com o CI que os confere:

| Destino | O que muda |
|---|---|
| [big-wm](https://github.com/big-windowmaker/big-wm) | regra do udev (lua), Xorg (Compose), `app-keys.conf`, `big-wm-keyboard`, `big-wm-app-key`, `big-wm-media`, `big-wm-lock`, perfil do usuário, textos e testes |
| [packages](https://github.com/big-windowmaker/packages) | `wlmaker` -28 (patches 0234 e 0235) e `windowmaker` -29 (patch 0039) |

A pasta [`standalone/`](standalone/) tem o que serve em **qualquer
distribuição**: a regra que impede a lua de desligar o computador, a tecla
Compose no X11 e a cedilha.

## 🩺 Os problemas e as correções

| Problema | Causa | Correção |
|---|---|---|
| A lua desliga o computador | O kernel entrega o código HID `0x70066` como `KEY_POWER`, e o logind trata como o botão de energia | Regra de hwdb só para o `0430:0005`: a lua vira `KEY_COFFEE` (bloquear a tela) |
| ´ e c dão **ć** no VSCodium, navegadores e Electron | O Chromium compõe acentos com uma tabela própria, sem a exceção do português | O wlmaker entrega o `ç` pronto a esses programas (`Keyboard.AcuteCedilla`) |
| Compose, ' e c dão **ć** | A tabela Compose do pt_BR só troca `dead_acute` + c | `~/.XCompose` com seis sequências, se a conta ainda não tem um |
| Copy, Paste, Undo, Front... não fazem nada | Chegam com o keysym certo, mas quase nenhum programa os atende | Ação por aplicativo nas duas sessões (`app-keys.conf`) |
| Volume e brilho não fazem nada no X11 | Nenhum programa da sessão X11 atendia as teclas multimídia | `CommandKeys` no Window Maker |

O diagnóstico completo, com os códigos lidos do teclado, está em
[docs/01-diagnostico.md](docs/01-diagnostico.md). Uma revisão do código antes
da publicação achou e corrigiu falhas do próprio trabalho (bloqueio sem
`XDG_RUNTIME_DIR`, regras do usuário que apagavam as do sistema, atalhos com
`ctrl:swapcaps` e com layouts não latinos, entre outras); a lista está em
[docs/03-validacao.md](docs/03-validacao.md#revisão).

## ⌨️ O que cada tecla faz

| Tecla | No programa em foco | Na área de trabalho |
|---|---|---|
| **Help** | F1 | Atalhos do Big WindowMaker |
| **Stop** | Esc | |
| **Again** | Refazer (Ctrl+Shift+Z; Ctrl+Y no LibreOffice, GIMP...) | |
| **Props** | Propriedades do item | Preferências |
| **Undo** | Desfazer | |
| **Front** | Põe a janela na frente ou no fundo | |
| **Copy**, **Cut**, **Paste** | Copiar, recortar, colar. Num terminal, Copy e Paste usam Ctrl+Shift e **nunca interrompem o programa** | |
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
`/usr/share/big-wm/app-keys.conf`.

## 📦 Instalar

### Big WindowMaker

Vem nos pacotes `big-wm-session`, `wlmaker` (`1:0.8.r96.g5576886-28` ou mais
novo) e `windowmaker` (`1:0.96.0.r130.g558e67f-29` ou mais novo). Depois de
atualizar, saia da sessão e entre de novo, e confira:

```console
$ big-wm-keyboard
Sun Type 6 USB: event5
Tecla da lua: bloqueia a tela
...
```

**Só aperte a lua se aparecer "Tecla da lua: bloqueia a tela".** Se não
aparecer, desconecte o teclado e conecte de novo. Para o brilho de um monitor
externo, instale o `ddcutil`.

### Outras distribuições

O mais importante é impedir que a lua desligue o computador. Isto vale para
qualquer distribuição com systemd:

```sh
sudo install -Dm644 standalone/61-big-wm-sun-type6.hwdb /etc/udev/hwdb.d/61-big-wm-sun-type6.hwdb
sudo systemd-hwdb update
sudo udevadm trigger --subsystem-match=input --action=change
```

Confira com `udevadm info -q property -n /dev/input/eventN | grep 70066`
(o `eventN` do teclado está em `/proc/bus/input/devices`). O resultado deve
ser `KEYBOARD_KEY_70066=coffee`. Daí em diante a lua envia `XF86ScreenSaver`,
que o seu ambiente pode ligar ao bloqueio da tela.

No X11, para a tecla Compose compor e AltGr+4 fazer €, só neste teclado:

```sh
sudo install -Dm644 standalone/61-big-wm-sun-type6.conf /etc/X11/xorg.conf.d/61-big-wm-sun-type6.conf
```

Para a cedilha nos programas GTK, Qt e X11, copie
[`standalone/XCompose`](standalone/XCompose) para `~/.XCompose` (ou
acrescente as linhas dele ao seu).

## 🗂 Conteúdo do repositório

```text
patches/
  BASE                  commits do big-wm e do packages em que os patches aplicam
  big-wm/               o trabalho no big-wm (git am)
  packages/             PKGBUILD, .SRCINFO e os patches do wlmaker e do windowmaker (git am)
  wlmaker/              0234 e 0235, legíveis (os mesmos que vão no packages)
  windowmaker/          0039, legível
standalone/             hwdb, Xorg e XCompose, para qualquer distribuição
docs/                   diagnóstico, implementação e validação
tools/prepare.sh        clona os dois repositórios e aplica os patches
tools/check.sh          confere tudo (o que o CI roda)
```

## 🔧 Conferir e compilar

```sh
tools/check.sh            # patches aplicam, testes passam, somas e cópias batem
tools/prepare.sh /tmp/w   # só prepara os clones com os patches
```

O `tools/check.sh` precisa de `git`, `bash` e `python`. O `shellcheck`, o
`msgfmt`, o `systemd-hwdb` e o `makepkg` (que confere a `.SRCINFO` inteira)
entram na conferência quando estão instalados.

O CI faz o mesmo e depois compila o `windowmaker` e o `wlmaker` com os
patches, com os testes de cada um, pelo
[`ci/build-package.sh`](https://github.com/big-windowmaker/packages/blob/main/ci/build-package.sh)
do packages. Para levar o trabalho aos repositórios de destino:

```sh
tools/prepare.sh /tmp/w
cd /tmp/w/big-wm && git log --oneline -1    # o commit pronto, para um PR
```

## ↩️ Desfazer

| O quê | Como |
|---|---|
| Na conta | `big-wm-keyboard undo` (tira só o que foi posto) |
| A lua, no sistema | `sudo ln -s /dev/null /etc/udev/hwdb.d/61-big-wm-sun-type6.hwdb && sudo systemd-hwdb update` e reconectar o teclado. **A lua volta a desligar o computador.** |
| Compose no X11 | Uma `InputClass` em `/etc/X11/xorg.conf.d` para `0430:0005` com `XkbOptions ""` |

## ⚠️ Limites conhecidos

- **VSCodium:** com o foco no terminal embutido, Undo suspende o programa
  (`Ctrl+Z`). De fora, o terminal e o editor são a mesma janela.
- **Compose, ´, c** (o acento morto depois do Compose) dá "c" nos programas do
  Chromium. Compose, vírgula, c e ´, c dão ç.
- **X11 sem layout no `localectl`:** a tecla Compose só neste teclado precisa
  do `xorg-xinput`.
- **X11 em máquinas virtuais e jogos:** a tecla vai à janela por um evento
  sintético, que alguns programas ignoram. No Wayland ela passa de verdade.
- As ações com o teclado físico numa sessão com os pacotes instalados ainda
  dependem do [roteiro de validação](docs/03-validacao.md#roteiro-com-o-teclado).
  Os códigos de todas as teclas já foram conferidos no teclado real.

## 📚 Documentação

- [Diagnóstico](docs/01-diagnostico.md): o teclado, os códigos e as causas
- [Implementação](docs/02-implementacao.md): as peças e como se ligam
- [Validação](docs/03-validacao.md): o que foi testado, como, e o roteiro com o teclado

## 📄 Licença

GPL-2.0-or-later, como o big-wm. Os patches do wlmaker seguem a licença dele
(Apache-2.0), e o do Window Maker, a do Window Maker (GPL-2.0-or-later).

## 🌎 In English

Full support for the **Sun Microsystems Type 6 USB keyboard** (`0430:0005`)
in Big WindowMaker, on X11 (Window Maker) and Wayland (wlmaker):

- The **moon key no longer powers the computer off.** The kernel reports it
  as `KEY_POWER`, which logind obeys. A hwdb rule for this keyboard only
  remaps it to `KEY_COFFEE` (lock the screen).
- **Help, Stop, Again, Props, Undo, Front, Copy, Open, Paste, Find and Cut**
  do what their labels say in the focused application, per application
  (`app-keys.conf`). In a terminal, Copy never sends Ctrl+C.
- **Volume, mute and brightness** with an on-screen value; Shift+volume sets
  the brightness of the focused monitor (backlight or DDC/CI).
- **Acute + c gives ç** everywhere, Chromium and Electron included.

This repository holds the patches for
[big-wm](https://github.com/big-windowmaker/big-wm) and
[packages](https://github.com/big-windowmaker/packages), ready for `git am`,
and a CI that applies them, runs the tests and builds the patched wlmaker and
Window Maker. [`standalone/`](standalone/) has the hwdb rule, the Xorg
snippet and an XCompose file that work on any distribution (see
[Outras distribuições](#outras-distribuições) for the commands). The
documentation in `docs/` is in Brazilian Portuguese.
