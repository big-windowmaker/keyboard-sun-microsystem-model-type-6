#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-or-later
# SPDX-FileCopyrightText: 2026 Rafael Ruscher <rruscher@gmail.com>
#
# Clona o big-wm e o packages nas revisões de patches/BASE e aplica os
# patches deste repositório (git am, um commit por patch).
#
#   tools/prepare.sh DIRETÓRIO     cria DIRETÓRIO/big-wm e DIRETÓRIO/packages
#
# BIGWM_URL e PACKAGES_URL trocam a origem dos clones (um clone local serve).

set -euo pipefail

here=$(cd "$(dirname "$0")/.." && pwd)
dest=${1:?uso: tools/prepare.sh DIRETÓRIO}
# shellcheck source=patches/BASE
. "$here/patches/BASE"
BIGWM_URL=${BIGWM_URL:-https://github.com/big-windowmaker/big-wm}
PACKAGES_URL=${PACKAGES_URL:-https://github.com/big-windowmaker/packages}

mkdir -p "$dest"
for repo in big-wm packages; do
	if [ "$repo" = big-wm ]; then url=$BIGWM_URL commit=$BIGWM_COMMIT; else url=$PACKAGES_URL commit=$PACKAGES_COMMIT; fi
	if [ -e "$dest/$repo" ]; then
		echo "prepare: $dest/$repo já existe" >&2
		exit 1
	fi
	git clone -q "$url" "$dest/$repo"
	git -C "$dest/$repo" -c advice.detachedHead=false checkout -q "$commit"
	patches=("$here/patches/$repo"/*.patch)
	if [ ! -e "${patches[0]}" ]; then
		echo "prepare: patches/$repo vazio" >&2
		exit 1
	fi
	# Sem a configuração do usuário que atrapalharia: assinatura e ganchos.
	git -C "$dest/$repo" -c user.name=prepare -c user.email=prepare@localhost \
		-c commit.gpgsign=false -c core.hooksPath=/dev/null \
		am -q --whitespace=nowarn "${patches[@]}"
	echo "prepare: $repo $commit + ${#patches[@]} patch(es)"
done
