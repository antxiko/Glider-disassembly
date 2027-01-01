"""El cartucho ejecutado. Hace falta la BIOS de un MSX japones (variable MSX_BIOS)."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import partida as J  # noqa: E402


class Juego(unittest.TestCase):
    def test_la_gasolinera(self):
        p = J.Partida(1, J.EN_CALMA)
        p.m.mem[0xE008], p.m.mem[0xE007] = 37, 21
        p.pw(0xE022, 6900)
        p.vueltas(8)
        self.assertEqual((p.w(0xE022), p.b(0xDB12)), (7000, 4))

    def test_la_bomba_cae_a_un_quinto(self):
        p = J.Partida(3, J.EN_CALMA)
        p.vuela(100, 20, 1, 50)
        p.m.pulsa("espacio")
        p.vueltas(2)
        p.m.pulsa()
        y, a = p.b(0xE04C), p.b(0xE04E)
        p.vueltas(20)
        self.assertLessEqual(abs((y - p.b(0xE04C)) - a // 5), 1)

    def test_rodar_hasta_la_a(self):
        p = J.Partida(2, J.EN_CALMA)
        p.vueltas(2)
        p.m.mem[0xE008], p.m.mem[0xE007] = 75, 7
        p.vueltas(2)
        self.assertEqual(p.b(0xE049), 4)                                    # la B, antes de tiempo, no cuenta
        p.m.mem[0xE008], p.m.mem[0xE007] = 61, 18
        p.vueltas(1)
        self.assertEqual(p.b(0xE049), 3)

    def test_los_puntos(self):
        for prueba, n in ((1, 4399), (4, 1600)):
            p = J.Partida(prueba)
            m = p.m
            m.mem[0xE03B], m.mem[0xE03A] = 3, 20
            m.z.sp -= 2
            m.pw(m.z.sp, 0x8016)
            m.z.pc = 0x90A7
            self.assertEqual(m.hasta(0x8016, tope=60), 0x8016)
            k = 0xDB20 + 2 * (prueba - 1)
            self.assertEqual(m.mem[k] << 8 | m.mem[k + 1], n)


if __name__ == "__main__":
    unittest.main()
