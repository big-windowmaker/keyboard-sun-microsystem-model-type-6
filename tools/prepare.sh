#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-or-later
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
	git -C "$dest/$repo" -c user.name=prepare -c user.email=prepare@localhost \
		am -q --whitespace=nowarn "$here/patches/$repo"/*.patch
	echo "prepare: $repo $commit + $(ls "$here/patches/$repo"/*.patch | wc -l) patch(es)"
done
