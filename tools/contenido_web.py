#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Glider'
EDITOR = 'ASCII'
ANIO = 1985
REPOSITORIO = 'https://github.com/antxiko/Glider-disassembly'
SHA1 = '3a46902d265d98b27bff3a34160de1c7ef4f116c'
TAM = 16384
CODIGO = 5674
DATOS = 10710
RUTINAS = 298
INSTRUCCIONES = 2802
COMENTARIOS = 1372


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Glider</em> es un juego de ASCII de 1985 para MSX. Todos los derechos sobre el juego siguen siendo de sus titulares. '
       'Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se distribuye.',
 'en': '<em>Glider</em> is a 1985 ASCII game for the MSX. All rights in the game remain with their holders. This is '
       'preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Glider - desensamblado comentado',
        'claim': 'Una avioneta, tres islas y cuatro pruebas: puntos de control, aterrizajes, bombas y aguantar en el aire. '
                 'Aqu&iacute; est&aacute; <b>el mapa entero</b>, c&oacute;mo apuntar con la bomba y <b>el sitio donde se sube '
                 'sin gastar</b>.',
        'ficha': ['<b>ASCII, 1985</b>',
                  '<b>De Zap</b>',
                  'cuatro pruebas',
                  '<b>16 KB</b>',
                  '<b>MSX</b>',
                  'Volcado <b>3a46902d...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro.'},
 'en': {'titulo': 'Glider - commented disassembly',
        'claim': 'A light plane, three islands and four events: check points, landings, bombs and staying in the air. Here is '
                 '<b>the whole map</b>, how to aim the bomb and <b>the place where you climb for free</b>.',
        'ficha': ['<b>ASCII, 1985</b>', '<b>By Zap</b>', 'four events', '<b>16 KB</b>', '<b>MSX</b>', 'Dump <b>3a46902d...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or '
                 '<b>running it</b> on an emulator of ours.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'taking off, landing and refuelling',
   'despegar, aterrizar y repostar'),
  ('THE-EVENTS.html',
   'LAS-PRUEBAS.html',
   'The four events',
   'Las cuatro pruebas',
   'and how each one ends',
   'y c&oacute;mo termina cada una'),
  ('THE-MAP.html', 'EL-MAPA.html', 'The map', 'El mapa', 'all three islands', 'las tres islas, enteras'),
  ('THE-SOUND.html', 'EL-SONIDO.html', 'The sound', 'El sonido', 'nine, in MP3', 'nueve, en MP3')],
 [('SECRETS.html', 'SECRETOS.html', 'Secrets', 'Secretos', 'a volcano that lifts you', 'un volc&aacute;n que te sube')],
 [('UNDER-THE-HOOD.html', 'POR-DENTRO.html', 'Under the hood', 'Por dentro', 'the map is the ground', 'el mapa es el terreno')]]

VIEJAS = {}

LOGOTIPO = 'rotulo.png'
