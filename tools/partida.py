#!/usr/bin/env python3
"""De la portada a la prueba que se quiera, escribiendo su numero en DB10; y lo justo para montar cada escena con las variables del listado."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from maquina import ROM, Maquina  # noqa: E402


class Partida:
    def __init__(self, prueba=1, rom=None):
        m = self.m = Maquina(rom)
        self.ve = None
        assert m.hasta(0x87E0, tope=900) == 0x87E0
        m.cuadros(5)
        m.pulsa("espacio")
        assert m.hasta(0x8826, tope=3000) == 0x8826
        m.pulsa()
        m.mem[0xDB10] = prueba - 1
        assert m.hasta(0x8016, tope=3000) == 0x8016

    def b(self, a):
        return self.m.mem[a]

    def w(self, a):
        return self.m.mem[a] | self.m.mem[a + 1] << 8

    def pw(self, a, v):
        self.m.mem[a], self.m.mem[a + 1] = v & 255, v >> 8 & 255

    def cuadros(self, n):
        for _ in range(n):
            self.m.cuadros(1)
            if self.ve:
                self.ve()

    def vueltas(self, n):
        """n vueltas enteras: diez pasadas por 8019h cada una."""
        for _ in range(n):
            a = self.b(0xE000)
            for _ in range(200):
                self.cuadros(1)
                b = self.b(0xE000)
                if b < a:
                    break
                a = b

    def vuela(self, y, x, rumbo, altitud, viento=None):
        m = self.m.mem
        m[0xE008], m[0xE007], m[0xE009], m[0xE01F], m[0xE00A], m[0xE025], m[0xE040] = y, x, rumbo, rumbo, altitud, 1, 4


def con(*cambios):
    """El cartucho con esos bytes cambiados."""
    r = bytearray(ROM)
    for a, v in cambios:
        r[a - 0x8000] = v
    return bytes(r)


EN_CALMA = con((0x8064, 0xC9))                                              # sin viento
