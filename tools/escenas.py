#!/usr/bin/env python3
"""Todas las imagenes y los sonidos, de una pasada. Las escenas se montan escribiendo en las variables del juego: la prueba, donde esta el
avion, a que altitud y hacia donde. El despegue, los giros y el aterrizaje van con el mando. El mapa se dibuja con los bloques de la ROM.
Uso: escenas.py <imagenes> <sonidos> [cuales]"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import numpy as np  # noqa: E402
import partida as J  # noqa: E402
import psg_sintesis as ps  # noqa: E402
import vdp  # noqa: E402
from maquina import ROM, Maquina, imagen  # noqa: E402
from PIL import Image  # noqa: E402

CAR = sys.argv[1] if len(sys.argv) > 1 else "work/web/img"
SON = sys.argv[2] if len(sys.argv) > 2 else "work/web/audio"
CPU = 3579545.0


def gif(t, nombre, corte=None, escala=1, pausa=0):
    ims, cu = [], []
    for c, ix in t:
        im = imagen(ix)
        im = im.crop(corte) if corte else im
        im = im.resize((im.width * escala, im.height * escala), Image.NEAREST) if escala > 1 else im
        if ims and ims[-1].tobytes() == im.tobytes():
            continue
        ims.append(im)
        cu.append(c)
    cu.append(t[-1][0] + 2)
    ms = [10 * max(2, round(b * 100 / 60) - round(a * 100 / 60)) for a, b in zip(cu, cu[1:])]
    ms[-1] += pausa
    p = os.path.join(CAR, nombre + ".gif")
    ims[0].save(p, save_all=True, append_images=ims[1:], duration=ms, loop=0, optimize=False, disposal=1)
    print("%-16s %4d imagenes %5.1f s %5d KB" % (nombre, len(ims), sum(ms) / 1000, os.path.getsize(p) // 1024), flush=True)


def png(m, nombre, corte=None, escala=2):
    im = imagen(m.indices())
    im = im.crop(corte) if corte else im
    im.convert("RGB").resize((im.width * escala, im.height * escala), Image.NEAREST).save(os.path.join(CAR, nombre + ".png"))


def onda(ev, ini, fin):
    """Los registros del PSG, escritos cada uno en su momento, a sonido."""
    reg, cuadros, k = [0] * 16, [], 0
    reg[7] = 0xBF
    paso = CPU / 240
    for q in range(int((fin - ini) / paso) + 1):
        c = {}
        while k < len(ev) and ev[k][0] < ini + (q + 1) * paso:
            if ev[k][1] < 16:
                c[ev[k][1]] = ev[k][2]
            k += 1
        cuadros.append(sorted(c.items()))
    return ps.sintetiza(cuadros, 240, {7: 0xB8})


def graba(m, nombre, corre):
    m.sonidos()
    a, antes = m.reloj, [(m.reloj, r, m.psg[r]) for r in range(14) if r != 13]      # como estaban los registros
    corre()
    o = onda(antes + m.sonidos(), a, m.reloj)
    ps.a_mp3(o, os.path.join(SON, nombre + ".mp3"))
    print("%-16s %5.1f s  maximo %.2f" % (nombre, len(o) / ps.MUESTREO, float(np.abs(o).max())), flush=True)


class Cinta:
    """Lo que se va viendo, de dos en dos cuadros, para un GIF."""
    def __init__(self, m=None, cada=3):
        self.m, self.t, self.cada = m, [], cada

    def __call__(self):
        if self.m and (not self.t or self.m.cuadro - self.t[-1][0] >= self.cada):
            self.t.append((self.m.cuadro, self.m.indices()))


def portada():
    m = Maquina()
    m.hasta(0x87E0, tope=900)
    m.cuadros(5)
    png(m, "portada")


def mapa():
    """El mapa entero, tal como lo monta 8F6Eh, con las letras de la segunda prueba."""
    p = J.Partida(2)
    p.vueltas(2)
    m = p.m
    V = m.vram
    M = Image.new("RGB", (432, 864))
    for y in range(108):
        for x in range(54):
            n = m.mem[0xC000 + 54 * y + x]
            for j in range(8):
                pt, c = V[8 * n + j], V[0x2000 + 8 * n + j]
                for i in range(8):
                    M.putpixel((8 * x + i, 8 * y + j), tuple(vdp.PALETA[(c >> 4 if pt >> (7 - i) & 1 else c & 15) or 1]))
    M.save(os.path.join(CAR, "mapa.png"), optimize=True)
    M.crop((96, 64, 384, 384)).save(os.path.join(CAR, "islagrande.png"), optimize=True)
    usados = {ROM[0x249C + k] for k in range(162)}                        # los bloques que ningun sitio del mapa pide
    L = [k for k in range(60) if k not in usados]
    B = Image.new("RGB", (56 * len(L) - 8, 48), (255, 255, 255))
    for q, b in enumerate(L):
        for y in range(6):
            for x in range(6):
                n = ROM[0x1C2C + 36 * b + 6 * y + x]
                for j in range(8):
                    pt, c = V[8 * n + j], V[0x2000 + 8 * n + j]
                    for i in range(8):
                        B.putpixel((56 * q + 8 * x + i, 8 * y + j), tuple(vdp.PALETA[(c >> 4 if pt >> (7 - i) & 1 else c & 15) or 1]))
    B.resize((B.width * 2, 96), Image.NEAREST).save(os.path.join(CAR, "sobrantes.png"))


def despegue():
    p = J.Partida(1, J.EN_CALMA)
    m = p.m
    m.mem[0xE008], m.mem[0xE007], m.mem[0xE009], m.mem[0xE028] = 33, 15, 3, 3
    p.vueltas(1)
    p.ve = v = Cinta(m)
    p.vueltas(2)
    m.pulsa("derecha")
    p.vueltas(5)
    m.pulsa("derecha", "espacio")
    p.vueltas(1)
    m.pulsa()
    p.vueltas(1)
    m.pulsa("abajo")
    p.vueltas(22)
    m.pulsa("derecha")
    p.vueltas(4)
    m.pulsa()
    p.vueltas(8)
    print("despegue: altitud", p.b(0xE00A), "combustible", p.w(0xE022), "quedan", p.b(0xDB12))
    gif(v.t, "despegue")


def punto():
    p = J.Partida(1, J.EN_CALMA)
    m = p.m
    m.mem[0xE032] = 0
    y, x = m.mem[0xE031], m.mem[0xE030]
    p.vuela(y + 10, x + 2, 1, 60)
    p.vueltas(1)
    p.ve = v = Cinta(m)
    p.vueltas(20)
    print("punto:", p.b(0xE046))
    gif(v.t, "punto")
    for k, nombre in enumerate(("punto_norte_este", "punto_sur_este", "punto_norte_oeste", "punto_sur_oeste")):
        p = J.Partida(1, J.EN_CALMA)
        p.m.mem[0xE032] = k
        p.vuela(y + 3, x + (2 if k < 2 else -2), 3, 60)
        p.vueltas(1)
        p.cuadros(12)
        png(p.m, nombre, (48, 0, 144, 96), 2)


def aterriza():
    p = J.Partida(2, J.EN_CALMA)
    m = p.m
    p.vuela(61, 38, 7, 11)
    m.mem[0xE028] = 7
    p.vueltas(1)
    p.ve = v = Cinta(m)
    while p.b(0xE00A) > 4:
        p.cuadros(1)
    m.pulsa("espacio")
    p.vueltas(1)
    m.pulsa()
    while p.b(0xE025) and len(v.t) < 200:
        p.cuadros(1)
    for _ in range(12):
        if p.b(0xE007) == 18:
            break
        m.pulsa("izquierda")
        p.vueltas(1)
    m.pulsa()
    p.vueltas(6)
    print("aterriza: faltan", p.b(0xE049), "quedan", p.b(0xDB12), "sitio", p.b(0xE008), p.b(0xE007))
    gif(v.t, "aterriza")


def bomba():
    p = J.Partida(3, J.EN_CALMA)
    m = p.m
    p.vuela(105, 7, 1, 44)
    p.vueltas(2)
    p.ve = v = Cinta(m)
    p.vueltas(1)
    n = m.mem[0xE00A] // 5
    print("bomba: altitud", m.mem[0xE00A], "linea", m.mem[0xE008], "cae", n, "mas alla")
    while m.mem[0xE008] - m.mem[0xE00A] // 5 > 88 and len(v.t) < 100:
        p.cuadros(1)
    m.pulsa("espacio")
    p.vueltas(2)
    m.pulsa()
    p.vueltas(26)
    print("bomba: blancos", m.mem[0xE053], "fue a", p.b(0xE04C), p.b(0xE04B))
    gif(v.t, "bomba")


def repostar():
    p = J.Partida(1, J.EN_CALMA)
    m = p.m
    m.mem[0xE008], m.mem[0xE007], m.mem[0xE028] = 35, 18, 5
    p.pw(0xE022, 1200)
    p.vueltas(1)
    p.ve = v = Cinta(m)
    m.pulsa("abajo")
    while p.b(0xE008) < 37:
        p.vueltas(1)
    m.pulsa("derecha")
    for _ in range(8):
        p.vueltas(1)
        if p.b(0xE007) == 21:
            break
    m.pulsa()
    p.vueltas(24)
    print("repostar:", p.w(0xE022), "quedan", p.b(0xDB12), "sitio", p.b(0xE008), p.b(0xE007))
    gif(v.t, "repostar")


def volcan():
    p = J.Partida(4, J.EN_CALMA)
    m = p.m
    p.vuela(13, 10, 3, 130)
    p.vueltas(1)
    p.ve = v = Cinta(m)
    while p.b(0xDB12) == 4 and len(v.t) < 100:
        p.cuadros(1)
        if m.z.pc in range(0x8E5F, 0x8E68) and p.b(0xE00A) == 0 and m.cuadro % 50 == 0:
            break
    gif(v.t, "volcan", pausa=900)
    p = J.Partida(4, J.EN_CALMA)
    p.vuela(40, 50, 3, 120)
    p.m.hasta(0x8E3F, tope=900)
    p.m.cuadros(12)
    png(p.m, "fuera")


def tamanos():
    p = J.Partida(4, J.EN_CALMA)
    p.vuela(52, 10, 3, 20)
    p.vueltas(2)
    p.ve = v = Cinta(p.m)
    p.m.pulsa("abajo")
    for a in (20, 60, 100, 140, 170, 200, 230):
        p.m.mem[0xE00A] = a
        p.vueltas(4)
    gif(v.t, "altura")


def resultados():
    p = J.Partida(4, J.EN_CALMA)
    m = p.m
    for k, (mi, s) in enumerate(((3, 20), (4, 5), (2, 42), (8, 30))):
        m.mem[0xDB10] = k
        m.mem[0xE03B], m.mem[0xE03A] = mi, s
        m.z.sp -= 2
        m.pw(m.z.sp, 0x8016)
        m.z.pc = 0x90A7
        assert m.hasta(0x8016, tope=60) == 0x8016
    m.z.sp -= 2
    m.pw(m.z.sp, 0x8016)
    m.z.pc = 0x88FC
    m.cuadros(60)
    png(m, "resultados")


def panel():
    p = J.Partida(1)
    p.vuela(52, 20, 3, 120)
    p.vueltas(3)
    png(p.m, "panel", (0, 128, 256, 192), 3)
    for n, nombre in enumerate(("hunde", "calma", "empuja")):
        q = J.Partida(1, J.EN_CALMA)
        q.vuela(52, 20, 3, 120)
        q.m.mem[0xE021] = n + 1
        for _ in range(40):
            q.vueltas(1)
            V = q.m.vram
            if V[(0x3A24, 0x3A26, 0x3A22)[n]] in (0x61, 0x62, 0x63):
                break
        png(q.m, "luz-" + nombre, (8, 130, 64, 142), 3)


def sonidos():
    for nombre, t in (("titulo", (0xBE5E, 0xBEBA, 0xBF16)), ("superada", (0xBF7B, 0xBF9B, 0xBFBB)), ("punto", (0xBFDB, 0xBFE7, 0xBFF3))):
        r = bytearray(ROM)
        i = r.index(bytes((0x21, 0x5E, 0xBE, 0x11, 0xBA, 0xBE, 0x01, 0x16, 0xBF)))
        for k, v in enumerate(t):
            r[i + 1 + 3 * k], r[i + 2 + 3 * k] = v & 255, v >> 8
        m = Maquina(bytes(r))
        m.hasta(0x9589, tope=900)

        def toca():
            m.cuadros(2)
            antes, n = 0, 0
            while m.mem[0xE408] & 7 and n < 2400:
                m.cuadros(1)
                n += 1
                q = m.w(0xE0A0)
                if q < antes - 24:
                    break
                antes = q
            m.cuadros(6)
        graba(m, nombre, toca)
    for nombre, hl, s in (("planeo", 0x98C1, 120), ("repostando", 0x98CF, 120), ("choque", 0x98DD, 150), ("ruedas", 0x98EB, 120)):
        m = J.Partida(1).m

        def pide(hl=hl, s=s):
            m.z.h, m.z.l, m.z.pc = hl >> 8, hl & 255, 0x9869
            m.z.sp -= 2
            m.pw(m.z.sp, 0x8A72)                                            # y luego espera, sin nada mas
            m.z.b = 99
            m.cuadros(s)
        graba(m, nombre, pide)
    for nombre, tecla in (("motor", "abajo"), ("giro", "derecha")):
        p = J.Partida(4, J.EN_CALMA)
        p.vuela(52, 20, 3, 60)

        def vuela():
            p.m.pulsa(tecla)
            p.vueltas(14)
            p.m.pulsa()
        graba(p.m, nombre, vuela)


TODO = (portada, mapa, despegue, punto, aterriza, bomba, repostar, volcan, tamanos, resultados, panel, sonidos)
if __name__ == "__main__":
    os.makedirs(CAR, exist_ok=True)
    os.makedirs(SON, exist_ok=True)
    for f in TODO:
        if len(sys.argv) < 4 or f.__name__ in sys.argv[3:]:
            f()
