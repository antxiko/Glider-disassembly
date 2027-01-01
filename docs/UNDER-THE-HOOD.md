# Under the hood

| | |
|---|---|
| Bytes explained | 16,384, 100% |
| Code | 5,674 bytes |
| Data | 10,710 bytes |
| Instructions | 2,802 |
| Commented | 1,372, 49.0% |
| Routines and labels | 298 |
| sha1 of the dump | `3a46902d265d98b27bff3a34160de1c7ef4f116c` |

The listing reassembles into **the same cartridge, byte for byte**. Of the comments, 502 were written by hand, besides the routine names; the rest say which variable, piece of data or routine each thing is. The comments are in Spanish.

## A map of 5,832 squares in 2,322 bytes

The map is built from **blocks of six by six**: sixty blocks, and a list of which one goes where (`monta_el_mapa`, 0x8F6E). It is laid out whole in RAM, and the part in view is copied to the screen (`sube_el_mapa`, 0x85B5).

## The map is the ground too

There is no other table to tell what each thing is. The program looks at **which drawing is underneath**: some are runway, others forest or volcano, and on the ground all the rest means a crash (`que_altura_tiene`, 0x9A02; `mira_lo_que_pisa`, 0x8600).

That is why a bomb on a helipad **wipes a piece off the map** (`estalla_la_bomba`, 0x8D13).

## The shadow

It moves away from the plane by one dot for every four units of altitude, and **it comes closer when it falls on high ground** (`dibuja_la_sombra`, 0x836E).

## The engine

It is not music: fourteen registers of the sound chip set at once, and then a beat that **speeds up as you climb** (`ruido_del_motor`, 0x8D4E).

## From the same house as Fairy

The sound code is **the same** (679 of its 803 bytes are identical) as in [Fairy](https://antxiko.github.io/Fairy-disassembly/), also by Zap. It even carries the same routine that nobody uses.

## What has been checked

- The scenes were set up by writing to memory the event, the place, the heading and the altitude, and then letting the game run on our emulator. In almost all of them one byte of the cartridge was changed to remove the wind.
- That the petrol station fills the tank; that the bomb lands at a fifth of the altitude; that rolling onto the A counts; and the points.
- The cartridge carries no year. Collections give it as 1985.
- There is a Philips edition on tape and copies in magazines. We have not opened them.
- It has not been tried on a real MSX.
