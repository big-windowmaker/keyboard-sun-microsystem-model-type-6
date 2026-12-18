#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Confere este repositório contra as revisões de patches/BASE:
#
#   1. os patches aplicam no big-wm e no packages (tools/prepare.sh);
#   2. os testes do Sun Type 6 passam no big-wm com o patch e os scripts em
#      Python compilam (e o ShellCheck, os catálogos e o hwdb, se as ferramentas estiverem
#      instaladas; um aviso do ShellCheck que já existe no big-wm de base não
#      reprova, só os que o patch traz);
#   3. standalone/ tem os mesmos arquivos que o big-wm instala;
#   4. patches/wlmaker e patches/windowmaker são os mesmos arquivos que o
#      packages recebe, e o PKGBUILD e a .SRCINFO de cada um têm as somas;
#      com o makepkg, a .SRCINFO é a que ele gera do PKGBUILD.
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
			sc -s bash session/lib/big-wm-keyboard.sh pkgbuild/big-wm-session.install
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
if command -v systemd-hwdb >/dev/null; then
	mkdir -p "$work/root/etc/udev/hwdb.d"
	cp data/udev/61-big-wm-sun-type6.hwdb "$work/root/etc/udev/hwdb.d/"
	if systemd-hwdb update --strict --root="$work/root"; then
		ok "hwdb compila (--strict)"
	else
		bad "hwdb"
	fi
else
	skip systemd-hwdb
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
		skip "makepkg" "($pkg/.SRCINFO inteira; sem makepkg ou como root)"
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
