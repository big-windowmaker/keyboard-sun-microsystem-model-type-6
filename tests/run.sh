#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Testes do pacote big-wm-sun-type6 (make check, check() do PKGBUILD):
#
#   - o hwdb compila (--strict) e só muda a lua do Sun Type 6 USB;
#   - as opções do Xorg existem no xkeyboard-config;
#   - o .install relê só o teclado Sun conectado, uma recompilação por vez;
#   - o make install põe os arquivos onde o udev e o Xorg os leem;
#   - o ShellCheck no .install e nos scripts.
#
# Sem uma ferramenta (systemd-hwdb, xkeyboard-config, shellcheck), a parte
# dela é pulada com um aviso; com CI=true, isso reprova.

set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fails=0 count=0 skipped=()
check() { # nome obtido esperado
	count=$((count + 1))
	if [ "$2" = "$3" ]; then
		echo "ok - $1"
	else
		echo "FALHA - $1"
		printf '  obtido:   %q\n  esperado: %q\n' "$2" "$3"
		fails=$((fails + 1))
	fi
}
skip() {
	echo "pulado - $1" >&2
	skipped+=("$1")
}

# == hwdb =====================================================================
if command -v systemd-hwdb >/dev/null; then
	mkdir -p "$tmp/root/usr/lib/udev/hwdb.d"
	cp data/udev/61-big-wm-sun-type6.hwdb "$tmp/root/usr/lib/udev/hwdb.d/"
	if systemd-hwdb --root="$tmp/root" --strict --usr update; then
		check "hwdb compila (--strict)" ok ok
		query() { systemd-hwdb --root="$tmp/root" query "$1" | tr '\n' ' '; }
		check "hwdb: a lua do Sun Type 6 USB" \
			"$(query evdev:input:b0003v0430p0005e0110-e0,1,4,11,14)" "KEYBOARD_KEY_70066=coffee "
		# Outros teclados (outros Sun, um Logitech, o do notebook), o botão de
		# energia do gabinete e o Sun por outro barramento ficam como estão.
		for id in b0003v0430p000A b0003v0430p00A2 b0003v046DpC31C b0011v0001p0001 \
			b0019v0000p0001 b0011v0430p0005; do
			check "hwdb: $id fica como está" "$(query "evdev:input:${id}e0110-e0,1")" ""
		done
	else
		check "hwdb compila (--strict)" falhou ok
	fi
else
	skip systemd-hwdb
fi

# == Xorg =====================================================================
conf=data/xorg/61-big-wm-sun-type6.conf
check "xorg: uma seção, só o 0430:0005" \
	"$(grep -c '^Section "InputClass"$' "$conf")|$(grep -c '^EndSection$' "$conf")|$(grep -o 'MatchUSBID "[^"]*"' "$conf")" \
	'1|1|MatchUSBID "0430:0005"'
lst=${XKB_RULES_LST:-/usr/share/X11/xkb/rules/evdev.lst}
if [ -r "$lst" ]; then
	options=$(sed -n 's/.*Option "XkbOptions" "\(.*\)"/\1/p' "$conf")
	IFS=, read -ra options <<<"$options"
	check "xorg: duas opções" "${#options[@]}" 2
	for o in "${options[@]}"; do
		check "xorg: $o existe no xkeyboard-config" \
			"$(awk -v o="$o" '$1 == o { print "sim"; exit }' "$lst")" sim
	done
else
	skip xkeyboard-config
fi

# == XCompose =================================================================
# Só include, comentários e sequências; a cedilha com o acento e com a Compose.
check "XCompose: só linhas válidas" \
	"$(grep -cvE '^(#|$|include "%L"$|<[A-Za-z_]+>( <[A-Za-z_]+>)+ : "[^"]+" [A-Za-z]+$)' data/XCompose)" 0
check "XCompose: ç e Ç" "$(grep -c ': "ç" ccedilla$' data/XCompose)|$(grep -c ': "Ç" Ccedilla$' data/XCompose)" "3|3"

# == .install =================================================================
# Um /sys de mentira com dois eventos do Sun Type 6 (teclado e teclas de
# consumo), um de outro Sun e um de outro teclado; o systemd-hwdb e o
# udevadm anotam o que receberiam.
for e in event2:0430:0005 event3:046d:c31c event5:0430:000a event7:0430:0005; do
	IFS=: read -r name vendor product <<<"$e"
	mkdir -p "$tmp/sys/class/input/$name/device/id"
	echo "$vendor" >"$tmp/sys/class/input/$name/device/id/vendor"
	echo "$product" >"$tmp/sys/class/input/$name/device/id/product"
done
mkdir -p "$tmp/nosun/class/input" "$tmp/bin" "$tmp/bin-noudev"
for tool in systemd-hwdb udevadm; do
	printf '#!/bin/sh\necho "%s $*" >>"$LOG"\n' "$tool" >"$tmp/bin/$tool"
	chmod +x "$tmp/bin/$tool"
done
ln -s "$(command -v cat)" "$tmp/bin-noudev/cat"
ln -s "$tmp/bin/systemd-hwdb" "$tmp/bin-noudev/systemd-hwdb"
run_install() { # sys PATH função
	: >"$tmp/log"
	(
		# shellcheck source=pkgbuild/big-wm-sun-type6.install
		. pkgbuild/big-wm-sun-type6.install
		export LOG=$tmp/log PATH=$2
		_sun_type6_sys=$1
		"$3"
	) >"$tmp/out" 2>&1
	echo "rc=$?"
	sed "s|$tmp|T|g" "$tmp/log"
}
for fn in post_install post_upgrade; do
	check "install: $fn relê só o Sun, uma recompilação" \
		"$(run_install "$tmp/sys" "$tmp/bin:$PATH" $fn)" \
		"rc=0
systemd-hwdb --usr update
udevadm trigger --action=change T/sys/class/input/event2
udevadm trigger --action=change T/sys/class/input/event7"
done
check "install: sem o Sun conectado, nada" "$(run_install "$tmp/nosun" "$tmp/bin:$PATH" post_install)" "rc=0"
check "install: sem o udevadm, nada" "$(run_install "$tmp/sys" "$tmp/bin-noudev" post_install)" "rc=0"
check "install: post_remove relê o Sun" "$(run_install "$tmp/sys" "$tmp/bin:$PATH" post_remove | head -3)" \
	"rc=0
systemd-hwdb --usr update
udevadm trigger --action=change T/sys/class/input/event2"
check "install: post_remove avisa da lua" "$(cat "$tmp/out")" \
	":: A tecla da lua do Sun Type 6 USB volta a desligar o computador."
check "install: post_install não escreve nada" \
	"$(run_install "$tmp/sys" "$tmp/bin:$PATH" post_install >/dev/null; cat "$tmp/out")" ""

# == make install =============================================================
if make -s install DESTDIR="$tmp/dest" >"$tmp/make.log" 2>&1; then
	check "make install: os arquivos" "$(cd "$tmp/dest" && find . -type f | LC_ALL=C sort)" \
		"./usr/lib/udev/hwdb.d/61-big-wm-sun-type6.hwdb
./usr/share/X11/xorg.conf.d/61-big-wm-sun-type6.conf
./usr/share/doc/big-wm-sun-type6/README.md
./usr/share/doc/big-wm-sun-type6/XCompose
./usr/share/doc/big-wm-sun-type6/docs/01-diagnostico.md
./usr/share/doc/big-wm-sun-type6/docs/02-implementacao.md
./usr/share/doc/big-wm-sun-type6/docs/03-validacao.md"
	check "make install: permissões 644" \
		"$(cd "$tmp/dest" && find . -type f ! -perm 644 | wc -l)" 0
else
	cat "$tmp/make.log"
	check "make install" falhou ok
fi

# == PKGBUILD =================================================================
check "PKGBUILD: pkgver é a versão do Makefile" \
	"$(sed -n 's/^pkgver=//p' pkgbuild/PKGBUILD)" "$(sed -n 's/^VERSION *= *//p' Makefile)"
check "PKGBUILD: sintaxe" "$(bash -n pkgbuild/PKGBUILD 2>&1 && echo ok)" ok

# == ShellCheck ===============================================================
if command -v shellcheck >/dev/null; then
	# UTF-8: no locale C o shellcheck aborta ao citar uma linha com acento.
	check "shellcheck" "$(LC_ALL=C.UTF-8 shellcheck -x -P SCRIPTDIR/.. tests/run.sh tools/*.sh &&
		LC_ALL=C.UTF-8 shellcheck -s bash pkgbuild/big-wm-sun-type6.install && echo ok)" ok
else
	skip shellcheck
fi

echo "$count verificações, $fails falha(s)"
if [ "${#skipped[@]}" -gt 0 ] && [ "${CI:-}" = true ]; then
	echo "no CI nada pode ficar sem conferir: ${skipped[*]}" >&2
	exit 1
fi
[ "$fails" = 0 ] || exit 1
echo "todas as verificações passaram"
