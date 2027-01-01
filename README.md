# Glider - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Glider** (ASCII, 1985) for the MSX, a 16 KB cartridge.

- **100 %** of the binary explained: 5,674 bytes of code and 10,710 of named data; not one byte unassigned.
- **49.0 %** of the instructions commented, 298 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The whole map, with its three islands: [THE MAP](docs/THE-MAP.md).
- A volcano that lifts you for free and a clock that runs three times as fast: [SECRETS](docs/SECRETS.md).
- Every picture and sound comes from reading the ROM or running it on an MSX emulated by us.

The site: <https://antxiko.github.io/Glider-disassembly/>
(in Spanish: <https://antxiko.github.io/Glider-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `glider.rom` (sha1 `3a46902d...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
