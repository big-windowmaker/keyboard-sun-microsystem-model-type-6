#!/usr/bin/python3
# SPDX-License-Identifier: GPL-2.0-or-later
# SPDX-FileCopyrightText: 2026 Rafael Ruscher <rruscher@gmail.com>
#
# Gera docs/images/teclas.svg: esquema (fora de escala) das teclas especiais
# do Sun Type 6 USB e do que cada uma faz no Big WindowMaker.
#
#   tools/teclas-svg.py > docs/images/teclas.svg
import sys
from xml.sax.saxutils import escape

W, H = 1000, 560
FONT = "DejaVu Sans, Verdana, Helvetica, Arial, sans-serif"
out = []


def text(x, y, s, size=14, fill="#1f2328", weight="normal", anchor="start", extra=""):
    out.append(f'<text x="{x}" y="{y}" font-size="{size}" fill="{fill}" font-weight="{weight}" '
               f'text-anchor="{anchor}"{extra}>{escape(s)}</text>')


def key(x, y, label, action, w=150, h=64, accent=None, glyph=None):
    stroke = accent or "#14171c"
    sw = 3 if accent else 1
    out.append(f'<rect x="{x}" y="{y + 3}" width="{w}" height="{h}" rx="9" fill="#0d0f12"/>')
    out.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="9" fill="url(#cap)" '
               f'stroke="{stroke}" stroke-width="{sw}"/>')
    cx = x + w / 2
    if glyph == "moon":
        # Lua crescente desenhada (a tecla não tem texto).
        out.append(f'<path d="M {cx + 3} {y + 9} a 15 15 0 1 0 0 30 a 19 19 0 0 1 0 -30 z" fill="#f2f2f2"/>')
    else:
        text(cx, y + 27, label, 17, "#f4f4f4", "bold", "middle")
    text(cx, y + 51, action, 13, accent or "#9cc7ff", "bold" if accent else "normal", "middle")


out.append(f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}" '
           f'font-family="{FONT}" role="img" aria-labelledby="t d">')
out.append('<title id="t">Teclas especiais do Sun Type 6 USB no Big WindowMaker</title>')
out.append('<desc id="d">Esquema fora de escala. Bloco da esquerda: Help (F1, atalhos), Stop (Esc), '
           'Again (refazer), Props (propriedades), Undo (desfazer), Front (frente ou fundo), Copy (copiar), '
           'Open (abrir), Paste (colar), Find (localizar), Cut (recortar). Canto superior direito: mudo, '
           'volume menos e mais em passos de 5 por cento, e a lua, que bloqueia a tela em vez de desligar '
           'o computador. Compose com vírgula e c faz cedilha; AltGr mais 4 faz o euro.</desc>')
out.append('<defs><linearGradient id="cap" x1="0" y1="0" x2="0" y2="1">'
           '<stop offset="0" stop-color="#3d434d"/><stop offset="1" stop-color="#262a31"/>'
           '</linearGradient></defs>')
out.append(f'<rect x="1" y="1" width="{W - 2}" height="{H - 2}" rx="16" fill="#f6f8fa" stroke="#d0d7de"/>')

# Bloco da esquerda.
text(30, 42, "Bloco da esquerda", 18, weight="bold")
text(30, 64, "no programa em foco, por aplicativo (app-keys.conf)", 13, "#57606a")
key(30, 84, "Help", "F1 · atalhos")
rows = [("Stop", "Esc", "Again", "Refazer"),
        ("Props", "Propriedades", "Undo", "Desfazer"),
        ("Front", "Frente / fundo", "Copy", "Copiar"),
        ("Open", "Abrir", "Paste", "Colar"),
        ("Find", "Localizar", "Cut", "Recortar")]
for i, (a, aa, b, ba) in enumerate(rows):
    y = 170 + i * 76
    key(30, y, a, aa)
    key(190, y, b, ba)

# Canto superior direito.
X = 400
text(X, 42, "Canto superior direito", 18, weight="bold")
text(X, 64, "volume da saída em uso, com o valor na tela", 13, "#57606a")
key(X, 84, "Mudo", "liga / desliga", w=130)
key(X + 140, 84, "Vol −", "−5%", w=130)
key(X + 280, 84, "Vol +", "+5%", w=130)
key(X + 420, 84, "", "bloqueia a tela", w=150, accent="#1a7f37", glyph="moon")
text(X, 182, "Shift + Vol −/+: brilho do monitor em foco (notebook ou DDC/CI)", 13, "#57606a")
text(X, 202, "Shift + Mudo: Configurações > Monitores", 13, "#57606a")

# A lua: antes e depois.
out.append(f'<rect x="{X}" y="226" width="570" height="132" rx="10" fill="#ffffff" stroke="#d0d7de"/>')
text(X + 18, 254, "A tecla da lua", 16, weight="bold")
text(X + 18, 282, "Antes: código HID 0x70066 → KEY_POWER → o logind desliga o computador", 13.5,
     "#cf222e", extra=' text-decoration="line-through"')
text(X + 18, 308, "Agora: regra de hwdb só para o 0430:0005 → KEY_COFFEE", 13.5, "#1a7f37", "bold")
text(X + 18, 332, "→ as sessões bloqueiam a tela, como Super+L; o logind ignora", 13.5, "#1a7f37")

# Compose e euro.
text(X, 396, "Compose e AltGr", 18, weight="bold")
text(X, 418, "a cedilha em todo programa, o euro neste teclado", 13, "#57606a")
key(X, 438, "Compose", "Compose , c → ç", w=180)
key(X + 190, 438, "AltGr + 4", "€", w=150)
key(X + 350, 438, "´  +  c", "ç (também no Chromium)", w=220)

text(W - 24, H - 18, "Esquema fora de escala · Sun Type 6 USB (0430:0005)", 11.5, "#8c959f",
     anchor="end")
out.append("</svg>")
sys.stdout.write("\n".join(out) + "\n")
