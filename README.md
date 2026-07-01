# retrocomputing-with-clash

Worked examples from the **Retrocomputing with Clash** book, brought up on the
[Terasic Cyclone V GX Starter Kit](https://www.terasic.com.tw/cgi-bin/page/archive.pl?Language=English&No=830)
(C5G, Intel/Altera `5CGXFC5C6F27C7N`) with [Clash](https://clash-lang.org/)
(Haskell HDL). Sibling of `cyclonev-clash-examples`: same Clash front end, same
**Intel/Altera Quartus Prime Lite** backend
(`quartus_map → quartus_fit → quartus_asm → quartus_sta → quartus_pgm`).

Each example is laid out to match the upstream
[clash-starters](https://github.com/clash-lang/clash-starters) projects
(`bin/`, `src/`, `tests/` + a `Makefile`), so what you learn here transfers
straight to other Clash projects. Directories are named after the book section
they implement.

## Examples

| Example | What it is |
|---|---|
| [`3.3-controlling-many-leds/`](3.3-controlling-many-leds/) | Book §3.3. Ten slide switches `SW[9:0]` drive ten red LEDs `LEDR[9:0]` through a purely combinational top — no clock, no register, no reset. The "hello world" of wide, vectored I/O. |

## Toolchain

- [`stack`](https://docs.haskellstack.org/) — fetches GHC + Clash, builds the
  design, runs tests, and generates Verilog (`stack run clash -- <Top> --verilog`).
- **Quartus Prime Lite** (`quartus_sh`, `quartus_map`, `quartus_fit`,
  `quartus_asm`, `quartus_sta`, `quartus_pgm`) — project setup (TCL), synthesis,
  place & route, bitstream assembly, timing analysis, and JTAG programming over
  the board's built-in USB-Blaster. Tested with Quartus 25.1std Lite.

## Quick start

```sh
cd 3.3-controlling-many-leds
stack build      # first run installs GHC + compiles Clash (~10-15 min cold)
stack test       # run the example's test-suite
make             # Clash -> Verilog -> Quartus -> controlling-many-leds.sof
make program     # program the C5G over the built-in USB-Blaster (volatile)
```

`make` stops at the `.sof` bitstream; programming is the explicit `make program`
step. See each example's `README.md` for details and `AGENTS.md` for the
conventions that keep the examples consistent.

## License

[MIT](LICENSE) © 2026 Felipe Balbi.
