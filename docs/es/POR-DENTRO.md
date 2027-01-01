# Por dentro

| | |
|---|---|
| Bytes explicados | 16.384, el 100 % |
| Código | 5.674 bytes |
| Datos | 10.710 bytes |
| Instrucciones | 2.802 |
| Comentadas | 1.372, el 49,0 % |
| Rutinas y etiquetas | 298 |
| sha1 del volcado | `3a46902d265d98b27bff3a34160de1c7ef4f116c` |

El listado reensambla en **el mismo cartucho, byte a byte**. De los comentarios, 502 están escritos a mano, además de los nombres de las rutinas; el resto dicen qué variable, qué dato o qué rutina es cada cosa.

## Un mapa de 5.832 cuadros en 2.322 bytes

El mapa se monta con **bloques de seis por seis**: sesenta bloques, y una lista de cuál va en cada sitio (`monta_el_mapa`, 0x8F6E). Se despliega entero en la RAM y a la pantalla se copia el trozo que toca (`sube_el_mapa`, 0x85B5).

## El mapa también es el terreno

No hay otra tabla para saber qué es cada cosa. El programa mira **qué dibujo hay debajo**: unos son pista, otros bosque o volcán, y en tierra todo lo demás es para estrellarse (`que_altura_tiene`, 0x9A02; `mira_lo_que_pisa`, 0x8600).

Por eso una bomba en un helipuerto **borra un trozo del mapa** (`estalla_la_bomba`, 0x8D13).

## La sombra

Se separa del avión un punto por cada cuatro de altitud, y **se acerca cuando cae sobre algo alto** (`dibuja_la_sombra`, 0x836E).

## El motor

No es música: son catorce registros del chip de sonido puestos de golpe, y luego un ritmo que **se acelera mientras subes** (`ruido_del_motor`, 0x8D4E).

## De la misma casa que Fairy

La parte del sonido es **la misma** (679 de sus 803 bytes son iguales) que la de [Fairy](https://antxiko.github.io/Fairy-disassembly/es/), también de Zap. Hasta arrastra la misma rutina que no usa nadie.

## Qué se ha comprobado

- Las escenas se han montado escribiendo en la memoria la prueba, el sitio, el rumbo y la altitud, y dejando luego correr el juego en nuestro emulador. En casi todas se ha cambiado un byte del cartucho para quitar el viento.
- Que la gasolinera llena el depósito; que la bomba cae a la quinta parte de la altitud; que rodar hasta la A cuenta; y los puntos.
- El cartucho no lleva año. Las colecciones lo dan como de 1985.
- Hay una edición de Philips en cinta y copias en revistas. No las hemos abierto.
- No está probado en un MSX de verdad.
