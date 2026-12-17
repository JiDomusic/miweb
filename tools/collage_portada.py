#!/usr/bin/env python3
"""Arma el collage de teléfonos de la portada como UNA imagen fija.

Antes la portada dibujaba 28 teléfonos con sombras difuminadas en cada cuadro
de la animación y calentaba la compu (17/12/2026). Ahora la animación solo
desplaza esta imagen.

Uso:  python3 tools/collage_portada.py   (después: flutter build web)
Para sumar un teléfono: agregar la captura (900x2045 o similar, vertical) a
CAPTURAS. El orden es la prioridad: los primeros van al centro de la pantalla.
"""
import math, os
from PIL import Image, ImageDraw, ImageFilter

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
IMG = os.path.join(RAIZ, 'assets', 'images')
SALIDA = os.path.join(IMG, 'collage_portada.jpg')

CAPTURAS = [
    'reservas_landing1.jpg', 'bellacolor_promo_new.jpg', 'sodita_home_tel.jpg',
    'musa_turnos_tel.jpg', 'jukebox_landing1.jpg', 'tattoo_landing1.jpg',
    'ciabatta_tel.jpg', 'giftcard_musa_tel.jpg', 'microsynth_tel.jpg',
    'biblio_tel.jpg', 'emiliana_tel.jpg', 'lujan_tel.jpg', 'kraken_tel.jpg',
    'elchalten_tel.jpg', 'sodita_prog_tel.jpg', 'giftcard_trc_tel.jpg',
    'bellacolor3.jpg', 'jukebox_landing2.jpg', 'sodita_tienda_tel.jpg',
]

ESC = 0.8                 # la imagen se guarda al 80% y se muestra a 100%
LADO = 3400               # lado del cuadrado, en px de pantalla
FONDO = (0x16, 0x18, 0x1F)
TEL_W, TEL_H, MARGEN, PAD = 250, 500, 22, 7
FILAS, COLS, CORRIDA = 4, 7, 147
ANGULO = -30              # grados, igual que Transform.rotate(-pi/6)


def s(v):
    return round(v * ESC)


def telefono(ruta):
    w, h = s(TEL_W), s(TEL_H)
    t = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    m = Image.new('L', (w, h), 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, w - 1, h - 1), radius=s(30), fill=255)
    t.paste((0x0B, 0x0C, 0x10, 255), (0, 0), m)
    iw, ih = w - 2 * s(PAD), h - 2 * s(PAD)
    im = Image.open(os.path.join(IMG, ruta)).convert('RGB')
    f = max(iw / im.width, ih / im.height)
    im = im.resize((math.ceil(im.width * f), math.ceil(im.height * f)), Image.LANCZOS)
    x0 = (im.width - iw) // 2
    im = im.crop((x0, 0, x0 + iw, ih))          # cover + arriba al centro
    mi = Image.new('L', (iw, ih), 0)
    ImageDraw.Draw(mi).rounded_rectangle((0, 0, iw - 1, ih - 1), radius=s(23), fill=255)
    t.paste(im, (s(PAD), s(PAD)), mi)
    return t


def main():
    L = s(LADO)
    cw, ch = COLS * (TEL_W + 2 * MARGEN), FILAS * (TEL_H + 2 * MARGEN)
    ox, oy = (LADO - cw) / 2, (LADO - ch) / 2
    lugares = []
    for fila in range(FILAS):
        for i in range(COLS):
            x = ox + (CORRIDA if fila % 2 else 0) + i * (TEL_W + 2 * MARGEN) + MARGEN
            y = oy + fila * (TEL_H + 2 * MARGEN) + MARGEN
            lugares.append((x, y))
    # Dónde cae cada teléfono una vez girado: prioridad a los del centro,
    # pesando más lo horizontal (la pantalla es más ancha que alta).
    a = math.radians(ANGULO)
    def distancia(p):
        cx, cy = p[0] + TEL_W / 2 - LADO / 2, p[1] + TEL_H / 2 - LADO / 2
        rx = cx * math.cos(a) - cy * math.sin(a)
        ry = cx * math.sin(a) + cy * math.cos(a)
        return (rx / 1.0) ** 2 + (ry / 0.6) ** 2
    orden = sorted(range(len(lugares)), key=lambda k: distancia(lugares[k]))
    asignado = {}
    for n, k in enumerate(orden):
        asignado[k] = CAPTURAS[n % len(CAPTURAS)]

    capa = Image.new('RGBA', (L, L), FONDO + (255,))
    sombra = Image.new('L', (L, L), 0)
    d = ImageDraw.Draw(sombra)
    for (x, y) in lugares:
        d.rounded_rectangle((s(x), s(y + 20), s(x + TEL_W), s(y + 20 + TEL_H)), radius=s(30), fill=153)
    sombra = sombra.filter(ImageFilter.GaussianBlur(s(23)))
    capa.paste((0, 0, 0, 255), (0, 0), sombra)
    cache = {}
    for k, (x, y) in enumerate(lugares):
        r = asignado[k]
        if r not in cache:
            cache[r] = telefono(r)
        capa.alpha_composite(cache[r], (s(x), s(y)))
    capa = capa.rotate(-ANGULO, resample=Image.BICUBIC, fillcolor=FONDO + (255,))
    capa.convert('RGB').save(SALIDA, 'JPEG', quality=80, optimize=True, progressive=True)
    print('OK', SALIDA, os.path.getsize(SALIDA) // 1024, 'KB')


if __name__ == '__main__':
    main()
