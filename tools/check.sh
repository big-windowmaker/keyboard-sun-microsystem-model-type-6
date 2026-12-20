#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-or-later
# SPDX-FileCopyrightText: 2026 Rafael Ruscher <rruscher@gmail.com>
#
# Confere este repositório contra as revisões de patches/BASE:
#
#   1. os testes do pacote big-wm-sun-type6 passam (make check), e o
#      docs/images/teclas.svg é o que o tools/teclas-svg.py gera;
#   2. os patches aplicam no big-wm e no packages (tools/prepare.sh);
#   3. os testes do Sun Type 6 passam no big-wm com o patch e os scripts em
#      Python compilam (e o ShellCheck e os catálogos, se as ferramentas
#      estiverem instaladas; um aviso do ShellCheck que já existe no big-wm de
#      base não reprova, só os que o patch traz);
#   4. o big-wm não instala mais o hwdb nem o arquivo do Xorg, o
#      big-wm-sun-type6 é opcional no big-wm-session (sugerido só com o
#      teclado conectado) e a cedilha que o big-wm-keyboard põe é a do
#      data/XCompose;
#   5. a receita big-wm-sun-type6 do packages é o pkgbuild/ deste
#      repositório; patches/wlmaker e patches/windowmaker são os mesmos
#      arquivos que o packages recebe, e o PKGBUILD e a .SRCINFO de cada um
#      têm as somas; com o makepkg, cada .SRCINFO é a que ele gera do
#      PKGBUILD.
#
#   tools/check.sh [DIRETÓRIO]   com DIRETÓRIO, os clones ficam lá
#
# O que não pôde ser conferido (ferramenta ausente) aparece no fim; com
# CI=true, isso reprova. A suíte inteira do big-wm (tests/run.sh, com o
# make install) e o makepkg dele rodam no CI, no job big-wm.

set -uo pipefail

here=$(cd "$(dirname "$0")/.." && pwd)
if [ -n "${1:-}" ]; then
	work=$(realpath -m -- "$1")
else
	work=$(mktemp -d)
	trap 'rm -rf "$work"' EXIT
fi
status=0 skipped=()
ok() { echo "ok: $*"; }
skip() {
	echo "pulado: $*" >&2
	skipped+=("$1")
}
bad() {
	echo "FALHA: $*" >&2
	status=1
}

# == big-wm-sun-type6 ==========================================================
if out=$(make -s -C "$here" check 2>&1); then
	ok "big-wm-sun-type6: make check ($(grep -c '^ok' <<<"$out") verificações)"
	while IFS= read -r line; do skip "${line#pulado - }"; done < <(grep '^pulado - ' <<<"$out")
else
	grep -v '^ok' <<<"$out" >&2
	bad "big-wm-sun-type6: make check"
fi
if python3 -I "$here/tools/teclas-svg.py" | cmp -s - "$here/docs/images/teclas.svg"; then
	ok "docs/images/teclas.svg em dia com tools/teclas-svg.py"
else
	bad "docs/images/teclas.svg difere do que tools/teclas-svg.py gera"
fi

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
for f in session/bin/big-wm-keyboard session/lib/big-wm-send-key; do
	if python3 -I -c 'import ast, sys; ast.parse(open(sys.argv[1]).read(), sys.argv[1])' "$f"; then
		ok "$f compila"
	else
		bad "$f não compila"
	fi
done
if command -v shellcheck >/dev/null; then
	# Como o tests/run.sh do big-wm. UTF-8: no locale C o shellcheck aborta ao
	# citar uma linha com acento. Cada aviso vira "arquivo|código|linha": os
	# que já estão no big-wm de base (um ShellCheck novo acha coisas no
	# código antigo) não contam.
	sc() { LC_ALL=C.UTF-8 shellcheck -f gcc "$@" 2>/dev/null; }
	sc_keys() (
		cd "$1" || exit
		{
			sc -x -P SCRIPTDIR/../.. session/bin/big-wm-lock session/bin/big-wm-media \
				session/bin/big-wm-app-key session/bin/big-wm-firstrun session/bin/big-wm-open \
				session/bin/startbigwm
			sc -s bash session/lib/big-wm-keyboard.sh
			sc -x -P SCRIPTDIR tests/run.sh tests/integration/idle.sh tests/sun-type6/*.sh
		} | while IFS=: read -r f l _ rest; do
			code=${rest##*[}
			printf '%s|%s|%s\n' "$f" "${code%]}" "$(sed -n "${l}p" "$f" 2>/dev/null)"
		done | sort
	)
	# shellcheck source=patches/BASE
	. "$here/patches/BASE"
	git worktree add -q --detach "$work/big-wm-base" "$BIGWM_COMMIT"
	new=$(comm -23 <(sc_keys .) <(sc_keys "$work/big-wm-base"))
	old=$(comm -12 <(sc_keys .) <(sc_keys "$work/big-wm-base") | wc -l)
	git worktree remove --force "$work/big-wm-base"
	if [ -z "$new" ]; then
		ok "shellcheck (nenhum aviso novo)"
		[ "$old" = 0 ] || echo "aviso: $old do ShellCheck já existem no big-wm de base" >&2
	else
		while IFS= read -r line; do echo "  $line"; done <<<"$new" >&2
		bad "shellcheck: avisos que o patch traz"
	fi
else
	skip shellcheck
fi
if command -v msgfmt >/dev/null; then
	po_ok=1
	for f in po/*.po welcome/po/*.po; do msgfmt -c -o /dev/null "$f" || po_ok=0; done
	if [ "$po_ok" = 1 ]; then ok "catálogos (msgfmt -c)"; else bad "catálogos"; fi
else
	skip msgfmt
fi
# A lua e a Compose são do big-wm-sun-type6: o big-wm não as instala mais (o
# pacman recusaria dois pacotes com o mesmo arquivo). O pacote é opcional:
# só quem tem o teclado precisa dele, e a sessão o sugere quando ele está
# conectado (big-wm-keyboard suggest, pela regra do udev e pelo autostart).
if [ ! -e data/udev/61-big-wm-sun-type6.hwdb ] && [ ! -e data/xorg/61-big-wm-sun-type6.conf ] &&
	! grep -q '61-big-wm-sun-type6' Makefile &&
	! grep -qx "		'big-wm-sun-type6'" pkgbuild/PKGBUILD &&
	grep -q "^		'big-wm-sun-type6: " pkgbuild/PKGBUILD &&
	[ -e session/udev/70-big-wm-sun-type6-check.rules ] &&
	[ -e session/systemd/big-wm-sun-type6-check.service ] &&
	[ -e session/autostart/big-wm-sun-type6-check.desktop ]; then
	ok "big-wm: sem o hwdb e o Xorg; o big-wm-sun-type6 é opcional e sugerido com o teclado conectado"
else
	bad "big-wm: o hwdb ou o Xorg ainda estão lá, o big-wm-sun-type6 ainda é dependência, ou falta a sugestão"
fi
if diff -q <(grep -E '^(include|<)' "$here/data/XCompose") \
	<(grep -E '^(include|<)' session/bin/big-wm-keyboard) >/dev/null; then
	ok "data/XCompose igual à cedilha do big-wm-keyboard"
else
	bad "data/XCompose diferente da cedilha do big-wm-keyboard"
fi

# == packages =================================================================
cd "$work/packages" || exit 1
srcinfo() { # diretório: a .SRCINFO é a que o makepkg gera
	if command -v makepkg >/dev/null && [ "$(id -u)" != 0 ]; then
		(cd "$1" && makepkg --printsrcinfo | diff -u .SRCINFO -) >&2
	else
		skip "makepkg" "($1/.SRCINFO inteira; sem makepkg ou como root)"
	fi
}
if cmp -s "$here/pkgbuild/PKGBUILD" big-wm-sun-type6/PKGBUILD &&
	cmp -s "$here/pkgbuild/big-wm-sun-type6.install" big-wm-sun-type6/big-wm-sun-type6.install &&
	[ "$(find big-wm-sun-type6 -type f | wc -l)" = 3 ] && srcinfo big-wm-sun-type6; then
	ok "big-wm-sun-type6: a receita do packages é o pkgbuild/, com a .SRCINFO"
else
	bad "big-wm-sun-type6: a receita do packages difere do pkgbuild/ (ou a .SRCINFO)"
fi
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
	if ! srcinfo "$pkg"; then
		bad "$pkg/.SRCINFO não é a que o makepkg gera do PKGBUILD"
		pkg_ok=0
	fi
	if [ "$pkg_ok" = 1 ]; then ok "$pkg: patches, PKGBUILD e .SRCINFO de acordo"; fi
done

if [ ${#skipped[@]} -gt 0 ]; then
	mapfile -t skipped < <(printf '%s\n' "${skipped[@]}" | sort -u)
	if [ "${CI:-}" = true ]; then
		bad "no CI nada pode ficar sem conferir: ${skipped[*]}"
	fi
fi
if [ "$status" != 0 ]; then
	echo "houve falhas" >&2
elif [ ${#skipped[@]} -gt 0 ]; then
	echo "tudo certo, menos o que não pôde ser conferido aqui: ${skipped[*]}"
else
	echo "tudo certo"
fi
exit "$status"
