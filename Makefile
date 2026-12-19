# SPDX-License-Identifier: GPL-2.0-or-later
# SPDX-FileCopyrightText: 2026 Rafael Ruscher <rruscher@gmail.com>
#
# Big WM Sun Type 6: o teclado Sun Type 6 USB (0430:0005) no Linux.
#
#   make check                  testes (tests/run.sh)
#   make install DESTDIR=...    o que o pacote big-wm-sun-type6 instala
#
# O hwdb e o Xorg têm lugares fixos, onde o udev e o Xorg os procuram: o
# PREFIX não os muda (UDEVDIR e XORGCONFDIR, sim).

VERSION      = 1.0.1
PREFIX      ?= /usr
DATADIR      = $(PREFIX)/share
PKGDATADIR   = $(DATADIR)/big-wm-sun-type6
UDEVDIR     ?= /usr/lib/udev
XORGCONFDIR ?= /usr/share/X11/xorg.conf.d

INSTALL      = install
INSTALL_DATA = $(INSTALL) -Dm644

.PHONY: all check install

all:

check:
	tests/run.sh

install:
	$(INSTALL_DATA) data/udev/61-big-wm-sun-type6.hwdb $(DESTDIR)$(UDEVDIR)/hwdb.d/61-big-wm-sun-type6.hwdb
	$(INSTALL_DATA) data/xorg/61-big-wm-sun-type6.conf $(DESTDIR)$(XORGCONFDIR)/61-big-wm-sun-type6.conf
	# A cedilha é do usuário (~/.XCompose): no Big WindowMaker, o
	# big-wm-keyboard a põe; nos outros, este é o modelo. A documentação fica
	# no repositório: no pacote, ela seria quase todo o tamanho.
	$(INSTALL_DATA) data/XCompose $(DESTDIR)$(PKGDATADIR)/XCompose
