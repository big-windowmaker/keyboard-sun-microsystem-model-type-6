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
- [Instalar](#-instalar): [o pacote](#o-pacote-big-wm-sun-type6) · [as teclas no Big WindowMaker](#as-teclas-no-big-windowmaker) · [outras distribuições](#outras-distribuições)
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

O que é só do teclado é o pacote **`big-wm-sun-type6`**, deste repositório
([`pkgbuild/PKGBUILD`](pkgbuild/PKGBUILD)): a regra que impede a lua de
desligar o computador e a tecla Compose no X11. Ele serve em qualquer Arch ou
Manjaro, com ou sem o Big WindowMaker. O resto vai para dois repositórios da
organização, e aqui ficam os patches deles, prontos para `git am`, com o CI
que os confere:

| Destino | O que muda |
|---|---|
| este repositório | pacote `big-wm-sun-type6`: regra do udev (lua), Xorg (Compose), o `.install` que relê o teclado conectado |
| [big-wm](https://github.com/big-windowmaker/big-wm) | `app-keys.conf`, `big-wm-keyboard`, `big-wm-app-key`, `big-wm-media`, `big-wm-lock`, perfil do usuário, textos e testes; o `big-wm-session` passa a depender do `big-wm-sun-type6` |
| [packages](https://github.com/big-windowmaker/packages) | receita nova `big-wm-sun-type6` (o mesmo PKGBUILD), `wlmaker` -28 (patches 0234 e 0235) e `windowmaker` -29 (patches 0039 e 0040) |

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
`/usr/share/big-wm/app-keys.conf`.

## 📦 Instalar

### O pacote big-wm-sun-type6

Para Arch, Manjaro e Big WindowMaker. É o primeiro passo, e o mais
importante: a lua deixa de desligar o computador.

```sh
git clone https://github.com/big-windowmaker/keyboard-sun-microsystem-model-type-6.git
cd keyboard-sun-microsystem-model-type-6/pkgbuild
makepkg -si
```

| Instala | Para quê |
|---|---|
| `/usr/lib/udev/hwdb.d/61-big-wm-sun-type6.hwdb` | A lua vira `KEY_COFFEE` (bloquear a tela), só neste teclado |
| `/usr/share/X11/xorg.conf.d/61-big-wm-sun-type6.conf` | No X11, Compose compõe e AltGr+4 faz €, só neste teclado |
| `/usr/share/big-wm-sun-type6/XCompose` | O modelo do `~/.XCompose` com a cedilha (no Big WindowMaker, o `big-wm-keyboard` já o põe) |

Depende só do `systemd`. Opcionais: `xorg-server` (Compose no X11) e, para o
que cada tecla faz, `big-wm-session`, `wlmaker` e `windowmaker` (veja abaixo).
Com o teclado conectado, o pacote recompila o hwdb e relê só os eventos dele:
a lua vale na hora, sem reconectar. Confira com
`udevadm info -q property -n /dev/input/eventN | grep 70066` (o `eventN` do
teclado está em `/proc/bus/input/devices`): deve dar
`KEYBOARD_KEY_70066=coffee`. Fora do Big WindowMaker, a lua passa a enviar
`XF86ScreenSaver`, que o seu ambiente pode ligar ao bloqueio da tela.

O `makepkg` compila a versão da tag (`v1.0.0`). Para compilar a cópia local,
com commits que ainda não têm tag: `BWMSUN_SOURCE="git+file://$PWD/.." makepkg -si`.

Se o `pacman` recusar porque os arquivos já existem no `big-wm-session`, ele é
de uma versão anterior destes patches, que ainda os instalava: instale tudo
junto, como na seção seguinte.

### As teclas no Big WindowMaker

Virão nos pacotes `big-wm-session`, `wlmaker` (`1:0.8.r96.g5576886-28` ou mais
novo) e `windowmaker` (`1:0.96.0.r130.g558e67f-29` ou mais novo) quando os
patches forem aceitos no [big-wm](https://github.com/big-windowmaker/big-wm) e
no [packages](https://github.com/big-windowmaker/packages). Até lá, os pacotes
saem daqui. Compile os quatro e instale-os numa transação só do `pacman`: o
`big-wm-session` novo depende do `big-wm-sun-type6`, e um `big-wm-session`
de uma versão anterior destes patches passa a ele o hwdb e o arquivo do Xorg
sem conflito.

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
WindowMaker todos eles já estão instalados.

Depois de instalar, saia da sessão e entre de novo, e confira:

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

Confira como acima (`KEYBOARD_KEY_70066=coffee`). No X11, para a tecla
Compose compor e AltGr+4 fazer €, só neste teclado:

```sh
sudo install -Dm644 data/xorg/61-big-wm-sun-type6.conf /etc/X11/xorg.conf.d/61-big-wm-sun-type6.conf
```

O arquivo dá a este teclado só `compose:menu,eurosign:4`: as opções que o
`localectl` tem para os outros teclados (como `grp:alt_shift_toggle`) não
valem nele. Se você usa alguma, acrescente-a no `XkbOptions` do arquivo.

Para a cedilha nos programas GTK, Qt e X11, copie
[`data/XCompose`](data/XCompose) para `~/.XCompose` (ou acrescente as linhas
dele ao seu). No Big WindowMaker, o `big-wm-keyboard` faz isso.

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
tools/prepare.sh        clona os dois repositórios e aplica os patches
tools/check.sh          confere tudo (o que o CI roda)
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

O CI faz o mesmo; compila o `big-wm-sun-type6`, instala-o num contêiner
Manjaro, confere a lua no hwdb do sistema, remove-o e confere que ela voltou;
roda a suíte inteira do big-wm (`tests/run.sh`) com o patch e o empacota; e
compila o `windowmaker` e o `wlmaker` com os patches, com os
testes de cada um, pelo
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
| O pacote, fora do Big WindowMaker | `sudo pacman -R big-wm-sun-type6`: ele relê o teclado sozinho. **A lua volta a desligar o computador.** |
| A lua, no Big WindowMaker (o `big-wm-session` depende do pacote) | `sudo ln -s /dev/null /etc/udev/hwdb.d/61-big-wm-sun-type6.hwdb`, recompilar o hwdb e reconectar o teclado. **A lua volta a desligar o computador.** |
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

## 📄 Licença

GPL-2.0-or-later, como o big-wm ([LICENSE](LICENSE)). Os patches do wlmaker
seguem a licença dele, Apache-2.0
([LICENSES/Apache-2.0.txt](LICENSES/Apache-2.0.txt)), e o do Window Maker, a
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

The keyboard-only part is the **`big-wm-sun-type6`** package, built from
[`pkgbuild/PKGBUILD`](pkgbuild/PKGBUILD) on any Arch or Manjaro
(`cd pkgbuild && makepkg -si`): the hwdb rule for the moon key and the Xorg
snippet for Compose, with an `.install` that reloads a keyboard that is
already connected. [`data/`](data/) has the same files and an XCompose file
for other distributions (see [Outras distribuições](#outras-distribuições)
for the commands).

This repository also holds the patches for
[big-wm](https://github.com/big-windowmaker/big-wm) and
[packages](https://github.com/big-windowmaker/packages), ready for `git am`,
and a CI that applies them, runs the tests and builds the package and the
patched big-wm, wlmaker and Window Maker. Until the patches are merged, build
those packages from here (`tools/prepare.sh` and `makepkg`), after
`big-wm-sun-type6`. The
documentation in `docs/` is in Brazilian Portuguese.
