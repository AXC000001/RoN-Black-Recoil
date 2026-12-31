# RoN Black Recoil. Copyright (C) 2026 AXC000001
# SPDX-License-Identifier: GPL-3.0-only
"""Dibuja las figuras de la descripción en inglés y en español: cómo funciona y cuánto patea cada nivel.
Los grados son los máximos simulados que trae el README. Necesita Pillow. Uso: python tools/figuras.py"""
import math, os
from PIL import Image, ImageDraw, ImageFont
E = 3; W = 1600
FONDO, PANEL, BORDE = (12, 14, 18), (21, 24, 31), (44, 49, 61)
TINTA, SUAVE, TENUE = (240, 242, 245), (172, 179, 191), (78, 85, 102)
ROJO, AZUL = (238, 64, 54), (56, 132, 255)
SALE = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "media")

def fuente(t, peso=400):
    f = ImageFont.truetype("C:/Windows/Fonts/bahnschrift.ttf", t * E); f.set_variation_by_axes([peso, 100]); return f

class Lienzo:
    def __init__(s, alto):
        s.alto = alto; s.img = Image.new("RGB", (W * E, alto * E), FONDO); s.d = ImageDraw.Draw(s.img)
    def texto(s, x, y, t, f, c, ancla="ls"): s.d.text((x * E, y * E), t, font=f, fill=c, anchor=ancla)
    def caja(s, x0, y0, x1, y1, r, c, borde=None):
        s.d.rounded_rectangle([x0 * E, y0 * E, x1 * E, y1 * E], r * E, fill=c, outline=borde, width=2 * E if borde else 1)
    def linea(s, a, b, c, w): s.d.line([(a[0] * E, a[1] * E), (b[0] * E, b[1] * E)], fill=c, width=round(w * E))
    def aro(s, x, y, r, c, w=2): s.d.ellipse([(x - r) * E, (y - r) * E, (x + r) * E, (y + r) * E], outline=c, width=round(w * E))
    def punto(s, x, y, r, c): s.d.ellipse([(x - r) * E, (y - r) * E, (x + r) * E, (y + r) * E], fill=c)
    def flecha(s, a, b, c, w, p=13):
        g = math.atan2(b[1] - a[1], b[0] - a[0])
        s.linea(a, (b[0] - math.cos(g) * p * .8, b[1] - math.sin(g) * p * .8), c, w)
        s.d.polygon([(b[0] * E, b[1] * E)] + [((b[0] - math.cos(g + k) * p * 1.3) * E, (b[1] - math.sin(g + k) * p * 1.3) * E) for k in (.42, -.42)], fill=c)
    def barra(s, x0, y0, x1, y1, c, arriba=True):
        s.d.rounded_rectangle([x0 * E, y0 * E, x1 * E, y1 * E], 4 * E, fill=c, corners=(True, True, False, False) if arriba else (False, True, True, False))
    def parrafo(s, x, y, t, f, c, ancho, salto):
        linea = ""
        for p in t.split() + [None]:
            if p is None or s.d.textlength((linea + " " + p).strip(), font=f) > ancho * E:
                s.texto(x, y, linea, f, c); y += salto; linea = p or ""
            else: linea = (linea + " " + p).strip()
        return y
    def guardar(s, nombre):
        s.img.resize((W, s.alto), Image.LANCZOS).save(os.path.join(SALE, nombre), optimize=True); print(nombre)

def mira(l, x, y, c):
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)): l.linea((x + dx * 9, y + dy * 9), (x + dx * 23, y + dy * 23), c, 3.5)
    l.punto(x, y, 3.5, c)
def polo(x, y, r, g): a = math.radians(g); return x + math.sin(a) * r, y - math.cos(a) * r

FUNCIONA = {
 "en": [("1", "The shot kicks", "Up, down, sideways or diagonal, around the point you are aiming at."),
        ("2", "The sights return", "Your aim comes back on its own. There is no endless climb to pull down."),
        ("3", "Sustained fire heats up", "Each shot kicks a little more. Pause and it cools down.")],
 "es": [("1", "El disparo patea", "Arriba, abajo, a los lados o en diagonal, alrededor de donde apuntas."),
        ("2", "La mira regresa", "Tu puntería vuelve sola. No hay una subida sin fin que bajar a mano."),
        ("3", "El fuego seguido calienta", "Cada disparo patea un poco más. Haz una pausa y se enfría.")]}
def funciona(idioma):
    l = Lienzo(560); m, h = 40, 32; an = (W - 2 * m - 2 * h) / 3
    for i, (n, titulo, texto) in enumerate(FUNCIONA[idioma]):
        x = m + i * (an + h); cx, cy = x + an / 2, 214
        l.caja(x, 40, x + an, 520, 14, PANEL, BORDE)
        if i == 0:
            for k in range(8):
                fuerte = k == 7
                l.flecha(polo(cx, cy, 40, k * 45), polo(cx, cy, 128, k * 45), ROJO if fuerte else TENUE, 6 if fuerte else 3.5, 17 if fuerte else 13)
            mira(l, cx, cy, TINTA)
        elif i == 1:
            l.aro(cx, cy, 128, BORDE); q = polo(cx, cy, 128, -45)
            mira(l, *q, TENUE); l.flecha(polo(cx, cy, 94, -45), polo(cx, cy, 36, -45), AZUL, 6, 17); mira(l, cx, cy, TINTA)
        else:
            base = cy + 112; paso = 34; x0 = cx - 4 * paso
            l.linea((x0 - 30, base), (x0 + 8 * paso + 30, base), TENUE, 2)
            for k, a in enumerate((54, 80, 106, 132, 158, 184)):      # sube con cada disparo
                px = x0 + k * paso; l.barra(px - 10, base - a, px + 10, base, ROJO)
            for k, a in enumerate((96, 54)):                         # pausa: se enfría
                px = x0 + (k + 7) * paso; l.barra(px - 10, base - a, px + 10, base, AZUL)
            px = x0 + 6 * paso
            for y in range(int(base - 150), int(base - 6), 14): l.linea((px, y), (px, y + 7), TENUE, 2)
        l.punto(x + 50, 400, 19, AZUL if i == 1 else ROJO); l.texto(x + 50, 401, n, fuente(24, 700), TINTA, "mm")
        l.texto(x + 82, 410, titulo, fuente(30, 700), TINTA)
        l.parrafo(x + 32, 456, texto, fuente(23), SUAVE, an - 60, 32)
    l.guardar(f"como-funciona-{idioma}.png")

GRADOS = [(1.5, 3.5), (2.0, 4.5), (2.7, 6.0)]
NIVELES = {
 "en": ("How hard each level kicks", "Approximate peaks for lethal weapons, standing still with no attachments. Simulated, in degrees.",
        [("VETERAN", "x1.00 · Easy"), ("CADET", "x1.35 · Medium"), ("ROOKIE", "x1.80 · Hard")],
        ("Aiming", "From the hip")),
 "es": ("Cuánto patea cada nivel", "Máximos aproximados en armas letales, quieto y sin accesorios. Simulados, en grados.",
        [("VETERANO", "x1,00 · Fácil"), ("CADETE", "x1,35 · Medio"), ("ROOKIE", "x1,80 · Difícil")],
        ("Apuntando", "Desde la cadera"))}
def niveles(idioma):
    titulo, nota, nombres, medidas = NIVELES[idioma]
    l = Lienzo(470); m, h = 40, 32; an = (W - 2 * m - 2 * h) / 3
    l.texto(m, 74, titulo, fuente(36, 700), TINTA); l.texto(m, 112, nota, fuente(23), SUAVE)
    for i, (nombre, clase) in enumerate(nombres):
        x = m + i * (an + h); l.caja(x, 144, x + an, 430, 14, PANEL, BORDE)
        l.texto(x + 32, 198, nombre, fuente(30, 700), TINTA); l.texto(x + an - 32, 198, clase, fuente(23), SUAVE, "rs")
        largo = an - 64 - 84                          # misma escala en los tres
        for k, (medida, g) in enumerate(zip(medidas, GRADOS[i])):
            y = 256 + k * 90
            l.texto(x + 32, y, medida, fuente(22), SUAVE)
            fin = x + 32 + largo * g / 6.0
            l.barra(x + 32, y + 14, fin, y + 36, AZUL if k == 0 else ROJO, arriba=False)
            texto = f"{g:.1f}°" if idioma == "en" else f"{g:.1f}°".replace(".", ",")
            l.texto(fin + 12, y + 34, texto, fuente(25, 700), TINTA)
    l.guardar(f"niveles-{idioma}.png")

for idioma in ("en", "es"): funciona(idioma); niveles(idioma)
