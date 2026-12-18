#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Confere este repositório contra as revisões de patches/BASE:
#
#   1. os patches aplicam no big-wm e no packages (tools/prepare.sh);
#   2. os testes do Sun Type 6 passam no big-wm com o patch (e o ShellCheck,
#      os catálogos e o hwdb, se as ferramentas estiverem instaladas);
#   3. standalone/ tem os mesmos arquivos que o big-wm instala;
#   4. patches/wlmaker e patches/windowmaker são os mesmos arquivos que o
#      packages recebe, e o PKGBUILD e a .SRCINFO de cada um têm as somas;
#      com o makepkg, a .SRCINFO é a que ele gera do PKGBUILD.
#
#   tools/check.sh [DIRETÓRIO]   com DIRETÓRIO, os clones ficam lá

set -uo pipefail

here=$(cd "$(dirname "$0")/.." && pwd)
if [ -n "${1:-}" ]; then
	work=$1
else
	work=$(mktemp -d)
	trap 'rm -rf "$work"' EXIT
fi
status=0
ok() { echo "ok: $*"; }
bad() {
	echo "FALHA: $*" >&2
	status=1
}

if ! "$here/tools/prepare.sh" "$work"; then
	bad "os patches não aplicam (tools/prepare.sh)"
	exit 1
fi
ok "os patches aplicam no big-wm e no packages"

# == big-wm ===================================================================
cd "$work/big-wm" || exit 1
for t in lock media profile; do
	if out=$(tests/sun-type6/$t.sh 2>&1); then
		ok "tests/sun-type6/$t.sh ($(grep -c '^ok' <<<"$out") verificações)"
	else
		grep -v '^ok' <<<"$out" >&2
		bad "tests/sun-type6/$t.sh"
	fi
done
if command -v shellcheck >/dev/null; then
	# Como o tests/run.sh do big-wm. UTF-8: no locale C o shellcheck aborta ao
	# citar uma linha com acento.
	sc() { LC_ALL=C.UTF-8 shellcheck "$@"; }
	if sc -x -P SCRIPTDIR/../.. session/bin/big-wm-lock session/bin/big-wm-media \
		session/bin/big-wm-app-key session/bin/big-wm-firstrun session/bin/big-wm-open \
		session/bin/startbigwm &&
		sc -s bash session/lib/big-wm-keyboard.sh pkgbuild/big-wm-session.install &&
		sc -x -P SCRIPTDIR tests/run.sh tests/integration/idle.sh tests/sun-type6/*.sh; then
		ok shellcheck
	else
		bad shellcheck
	fi
else
	echo "pulado: shellcheck não instalado" >&2
fi
if command -v msgfmt >/dev/null; then
	po_ok=1
	for f in po/*.po welcome/po/*.po; do msgfmt -c -o /dev/null "$f" || po_ok=0; done
	if [ "$po_ok" = 1 ]; then ok "catálogos (msgfmt -c)"; else bad "catálogos"; fi
fi
if command -v systemd-hwdb >/dev/null; then
	mkdir -p "$work/root/etc/udev/hwdb.d"
	cp data/udev/61-big-wm-sun-type6.hwdb "$work/root/etc/udev/hwdb.d/"
	if systemd-hwdb update --strict --root="$work/root"; then
		ok "hwdb compila (--strict)"
	else
		bad "hwdb"
	fi
fi
if cmp -s "$here/standalone/61-big-wm-sun-type6.hwdb" data/udev/61-big-wm-sun-type6.hwdb &&
	cmp -s "$here/standalone/61-big-wm-sun-type6.conf" data/xorg/61-big-wm-sun-type6.conf &&
	diff -q <(grep -E '^(include|<)' "$here/standalone/XCompose") \
		<(grep -E '^(include|<)' session/bin/big-wm-keyboard) >/dev/null; then
	ok "standalone/ igual ao big-wm"
else
	bad "standalone/ diferente do big-wm"
fi

# == packages =================================================================
cd "$work/packages" || exit 1
for pkg in wlmaker windowmaker; do
	pkg_ok=1
	patches=("$here/patches/$pkg"/*.patch)
	[ -e "${patches[0]}" ] || { bad "patches/$pkg vazio"; continue; }
	for p in "${patches[@]}"; do
		name=${p##*/}
		sum=$(sha256sum "$p" | cut -d' ' -f1)
		cmp -s "$p" "$pkg/$name" || { bad "patches/$pkg/$name diferente do packages"; pkg_ok=0; }
		grep -q "'$sum'" "$pkg/PKGBUILD" || { bad "$pkg/PKGBUILD sem a soma de $name"; pkg_ok=0; }
		grep -q "= $sum\$" "$pkg/.SRCINFO" || { bad "$pkg/.SRCINFO sem a soma de $name"; pkg_ok=0; }
	done
	if command -v makepkg >/dev/null && [ "$(id -u)" != 0 ]; then
		if ! (cd "$pkg" && makepkg --printsrcinfo | diff -u .SRCINFO -) >&2; then
			bad "$pkg/.SRCINFO não é a que o makepkg gera do PKGBUILD"
			pkg_ok=0
		fi
	else
		echo "pulado: $pkg/.SRCINFO inteira (sem makepkg ou como root)" >&2
	fi
	if [ "$pkg_ok" = 1 ]; then ok "$pkg: patches, PKGBUILD e .SRCINFO de acordo"; fi
done

if [ "$status" = 0 ]; then echo "tudo certo"; else echo "houve falhas" >&2; fi
exit "$status"
