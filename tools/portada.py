# RoN Black Recoil. Copyright (C) 2026 AXC000001
# SPDX-License-Identifier: GPL-3.0-only
"""Dibuja media/portada.png (1920x1080): el disparo patea alrededor de la mira, la mira regresa
y cada tiro se siente. Sin recursos del juego. Necesita Pillow. Uso: python tools/portada.py"""
import math, os
from PIL import Image, ImageDraw, ImageFont
E, W, H, M = 3, 1920, 1080, 80
FONDO, PANEL, BORDE = (12, 14, 18), (21, 24, 31), (44, 49, 61)
TINTA, SUAVE, FIGURA, TENUE = (240, 242, 245), (172, 179, 191), (56, 62, 77), (118, 126, 143)
ROJO, AZUL, BANDA = (238, 64, 54), (56, 132, 255), (236, 238, 241)
SALE = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "media", "portada.png")

def fuente(t, peso=400):
    f = ImageFont.truetype("C:/Windows/Fonts/bahnschrift.ttf", round(t * E)); f.set_variation_by_axes([peso, 100]); return f
def mezcla(a, b, k): return tuple(round(x + (y - x) * k) for x, y in zip(a, b))

def portada():
    img = Image.new("RGB", (W * E, H * E), FONDO); d = ImageDraw.Draw(img)
    def texto(x, y, t, f, c, ancla="ls"): d.text((x * E, y * E), t, font=f, fill=c, anchor=ancla)
    def linea(p, c, w):
        d.line([(x * E, y * E) for x, y in p], fill=c, width=round(w * E), joint="curve")
        for x, y in (p[0], p[-1]): d.ellipse([(x - w / 2) * E, (y - w / 2) * E, (x + w / 2) * E, (y + w / 2) * E], fill=c)
    def flecha(a, b, c, w, p):
        g = math.atan2(b[1] - a[1], b[0] - a[0])
        linea([a, (b[0] - math.cos(g) * p, b[1] - math.sin(g) * p)], c, w)
        d.polygon([(b[0] * E, b[1] * E)] + [((b[0] - math.cos(g + k) * p * 1.5) * E, (b[1] - math.sin(g + k) * p * 1.5) * E) for k in (.5, -.5)], fill=c)
    def mira(x, y, c, w=6, r=1.0):
        for u, v in ((1, 0), (-1, 0), (0, 1), (0, -1)): linea([(x + u * 13 * r, y + v * 13 * r), (x + u * 34 * r, y + v * 34 * r)], c, w)
        d.ellipse([(x - 4.5) * E, (y - 4.5) * E, (x + 4.5) * E, (y + 4.5) * E], fill=c)
    def esquinas(cx, cy, giro, c, w, escala=1.0, an=430, al=260):   # el borde de la vista
        s, k = math.sin(math.radians(giro)), math.cos(math.radians(giro))
        r = lambda x, y: (cx + (x * k - y * s) * escala, cy + (x * s + y * k) * escala)
        for sx in (-1, 1):
            for sy in (-1, 1):
                x, y = sx * an / 2, sy * al / 2
                linea([r(x - sx * 50, y), r(x, y), r(x, y - sy * 50)], c, w)
    def blanco(cx, cy):                                # silueta quieta: lo que se mueve es la vista
        d.ellipse([(cx - 32) * E, (cy - 40) * E, (cx + 32) * E, (cy + 36) * E], fill=FIGURA)
        d.rounded_rectangle([(cx - 80) * E, (cy + 48) * E, (cx + 80) * E, (cy + 168) * E], 42 * E, fill=FIGURA, corners=(True, True, False, False))

    # banda del título, con la franja roja y azul de las luces de una patrulla
    alto = 360
    d.rectangle([0, 0, W * E, alto * E], fill=BANDA)
    d.rectangle([0, alto * E, W // 2 * E, (alto + 10) * E], fill=ROJO)
    d.rectangle([W // 2 * E, alto * E, W * E, (alto + 10) * E], fill=AZUL)
    titulo = "RoN BLACK RECOIL"
    def tinta_real(t):                                 # borde real de las letras, sin su espacio lateral
        g = Image.new("L", (W * E, 400 * E)); ImageDraw.Draw(g).text((0, 300 * E), titulo, font=fuente(t, 700), fill=255, anchor="ls")
        c = g.getbbox(); return c[0], c[1] - 300 * E, c[2], c[3] - 300 * E
    t = 150
    while (lambda c: c[2] - c[0])(tinta_real(t + 2)) <= (W - 2 * M) * E: t += 2
    caja = tinta_real(t); base = 70 - caja[1] / E
    d.text((M * E - caja[0], base * E), titulo, font=fuente(t, 700), fill=FONDO, anchor="ls")
    texto(M, base + 82, "VETERAN  ·  CADET  ·  ROOKIE", fuente(40, 700), FONDO)
    texto(W - M, base + 82, "Recoil overhaul for Ready or Not", fuente(40, 600), FONDO, "rs")

    # tres paneles
    hueco = 40; an = (W - 2 * M - 2 * hueco) / 3; y0, y1 = 440, 1010
    centros = [M + an / 2 + i * (an + hueco) for i in range(3)]
    textos = (("The shot kicks", "Any direction around your aim"),
              ("Your sights return", "No endless climb to fight"),
              ("Every shot is felt", "A small tilt and FOV push"))
    for i, (cx, (tit, nota)) in enumerate(zip(centros, textos)):
        x = cx - an / 2; d.rounded_rectangle([x * E, y0 * E, (x + an) * E, y1 * E], 18 * E, fill=PANEL, outline=BORDE, width=2 * E)
        cy = 640; blanco(cx, cy)
        if i == 0:
            esquinas(cx, cy, 0, mezcla(PANEL, SUAVE, .25), 4)
            for k in range(8):                         # ocho direcciones posibles; esta vez tocó una
                a = math.radians(k * 45); u, v = math.sin(a), -math.cos(a)
                if k != 7: flecha((cx + u * 46, cy + v * 46), (cx + u * 104, cy + v * 104), TENUE, 5, 11)
            flecha((cx - 30, cy - 30), (cx - 86, cy - 86), ROJO, 9, 14)
            mira(cx, cy, TINTA)
            mira(cx - 112, cy - 112, ROJO, 6)
        elif i == 1:
            esquinas(cx, cy, 0, TINTA, 7)
            mira(cx + 96, cy - 96, mezcla(PANEL, ROJO, .45), 5)
            flecha((cx + 76, cy - 76), (cx + 30, cy - 30), AZUL, 9, 14)
            mira(cx, cy, TINTA)
        else:
            esquinas(cx, cy, -5, mezcla(PANEL, ROJO, .55), 4, 1.06)
            esquinas(cx, cy, 5, mezcla(PANEL, AZUL, .6), 4, 1.06)
            esquinas(cx, cy, 0, TINTA, 7)
            mira(cx, cy, TINTA)
        x = cx - an / 2 + 34
        d.ellipse([x * E, 868 * E, (x + 50) * E, 918 * E], fill=ROJO if i != 1 else AZUL)
        texto(x + 25, 894, str(i + 1), fuente(32, 700), TINTA, "mm")
        texto(x + 68, 908, tit, fuente(44, 700), TINTA)
        texto(x, 968, nota, fuente(30), SUAVE)
    img.resize((W, H), Image.LANCZOS).save(SALE, optimize=True); print(SALE)

def cabecera(an=1300, al=372):                         # banner de Nexus, sin texto: Nexus pone el título encima
    img = Image.new("RGB", (an * E, al * E), FONDO); d = ImageDraw.Draw(img)
    for x in range(0, an, 26):                         # retícula tenue, como una mira de fondo
        d.line([(x * E, 0), (x * E, al * E)], fill=mezcla(FONDO, BORDE, .35), width=E)
    for y in range(0, al, 26):
        d.line([(0, y * E), (an * E, y * E)], fill=mezcla(FONDO, BORDE, .35), width=E)
    def linea(a, b, c, w): d.line([(a[0] * E, a[1] * E), (b[0] * E, b[1] * E)], fill=c, width=round(w * E))
    def aro(x, y, r, c, w): d.ellipse([(x - r) * E, (y - r) * E, (x + r) * E, (y + r) * E], outline=c, width=round(w * E))
    def punto(x, y, r, c): d.ellipse([(x - r) * E, (y - r) * E, (x + r) * E, (y + r) * E], fill=c)
    def mira(x, y, c, w, r):
        for u, v in ((1, 0), (-1, 0), (0, 1), (0, -1)): linea((x + u * r * .4, y + v * r * .4), (x + u * r, y + v * r), c, w)
        punto(x, y, w * .8, c)
    cx, cy = 1040, 168                                 # a la derecha: el título de Nexus va a la izquierda
    aro(cx, cy, 120, mezcla(FONDO, BORDE, .9), 2); aro(cx, cy, 64, mezcla(FONDO, BORDE, .9), 2)
    for k in range(8):                                 # las patadas posibles alrededor de la mira
        a = math.radians(k * 45); u, v = math.sin(a), -math.cos(a)
        c = ROJO if k == 7 else mezcla(FONDO, TENUE, .6)
        linea((cx + u * 78, cy + v * 78), (cx + u * 108, cy + v * 108), c, 5 if k == 7 else 3)
    mira(cx - 76, cy - 76, mezcla(FONDO, ROJO, .6), 3, 18)
    linea((cx - 56, cy - 56), (cx - 22, cy - 22), AZUL, 4)
    mira(cx, cy, TINTA, 4, 34)
    d.rectangle([0, (al - 10) * E, an // 2 * E, al * E], fill=ROJO)
    d.rectangle([an // 2 * E, (al - 10) * E, an * E, al * E], fill=AZUL)
    sale = os.path.join(os.path.dirname(SALE), "cabecera.png")
    img.resize((an, al), Image.LANCZOS).save(sale, optimize=True); print(sale)

portada(); cabecera()
