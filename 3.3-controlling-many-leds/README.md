# 3.3 controlling-many-leds

Book **§3.3**, on the **Terasic Cyclone V GX Starter Kit** (C5G,
`5CGXFC5C6F27C7N`): the ten slide switches `SW[9:0]` drive the ten red LEDs
`LEDR[9:0]`. Flip a switch, its LED follows. Ten bits in, ten bits out.

The teaching axis is **wide, vectored I/O** and a **purely combinational** top —
no clock, no register, no reset. Where a scalar example wires one pin to one pin,
this wires a whole bus at once.

## The new ideas

| Idea | Where |
|---|---|
| A wide input/output port (`SW[9:0]` / `LEDR[9:0]`) as one bus | `topEntity` ports `SWITCHES` / `LEDS` |
| A **purely combinational** top — no `Clock`, no `Signal`, no state | `topEntity` |
| Mixed-voltage I/O banks on one design | `controlling-many-leds.tcl` (1.2 V vs 2.5 V) |

## Purely combinational — no clock, no reset

There is no clock domain here: the LEDs are a pure function of the switches, so
`topEntity` takes plain values (a `BitVector 10` / `Vec 10 Bit`), not `Signal`s.
Because there is no clock, Clash emits **no `create_clock`** and the project adds
**no `SDC_FILE`** — there is nothing to constrain. The clocked siblings (over in
`cyclonev-clash-examples`) single-source their timing from Clash's generated
`topEntity.sdc`; a clockless top has no such file.

## Layout (orangecrab-style)

```
3.3-controlling-many-leds/
  bin/   Clash.hs / Clashi.hs        thin Clash.Main wrappers (clash, clashi exes)
  src/   ControllingManyLeds.hs      top: topEntity (switches -> leds) + makeTopEntity
  tests/ unittests.hs                tasty runner
         Tests/ControllingManyLeds.hs
  controlling-many-leds.tcl          Quartus project script (device, switches/leds pins)
  Makefile  build.cfg               Clash -> Quartus -> program pipeline
```

`src/` and `tests/` hold the Clash you write; the rest is the build scaffold.
The Cabal package / Quartus project is `controlling-many-leds`; the Haskell
module and Makefile `NAME` is `ControllingManyLeds` (a Cabal name can't contain
a `.`, a module must be capitalized — so both differ from the directory name).

## Build flow (two stages)

Identical to the `cyclonev-clash-examples` siblings:

1. **Clash → Verilog (stack):** `stack run clash -- ControllingManyLeds --verilog`
   → `verilog/ControllingManyLeds.topEntity/topEntity.v`.
2. **Verilog → bitstream → board (make):** the `Makefile` stages the HDL into
   `_build/ControllingManyLeds/01-hdl/`, builds the Quartus project with
   `quartus_sh -t controlling-many-leds.tcl ControllingManyLeds` into
   `_build/ControllingManyLeds/02-quartus/`, then runs
   `quartus_map → quartus_fit → quartus_asm → quartus_sta`, and `quartus_pgm` to
   program.

## Quick start

```sh
stack build                  # first run installs GHC + compiles Clash (~10-15 min cold)
stack test                   # pure-Haskell checks

make                         # ControllingManyLeds -> _build/.../controlling-many-leds.sof
make program                 # configure the C5G over the built-in USB-Blaster (volatile)

make clean                   # remove _build/ and verilog/
```

`make` stops at the `.sof`; individual stages: `make project` / `synth` / `fit` /
`bitstream` / `timing`.

## Pins

`controlling-many-leds.tcl` binds the Clash port names (not the Terasic board
labels) to pin locations and I/O standards, from Terasic's `C5G_Default.qsf`. The
two banks sit on **different I/O standards** (mixed-voltage banks): the slide
switches are **1.2 V**, the red LEDs are **2.5 V**.

| Clash port | C5G signal | I/O standard | Pins (bit 0 … bit 9) |
|---|---|---|---|
| `SWITCHES[9:0]` | `SW[9:0]` | **1.2 V** | AC9, AE10, AD13, AC8, W11, AB10, V10, AC10, Y11, AE19 |
| `LEDS[9:0]` | `LEDR[9:0]` (red) | **2.5 V** | F7, F6, G6, G7, J8, J7, K10, K8, H7, J10 |

The wide ports render as packed `[9:0]` buses (true for both `BitVector 10` and
`Vec 10 Bit` under `makeTopEntity`), so `SWITCHES[i]` / `LEDS[i]` bind index by
index. There is no clock port and no reset port.

## Programming notes

The C5G has a **built-in USB-Blaster**; `make program` runs
`quartus_pgm -m jtag -o "p;controlling-many-leds.sof"`, and the `.sof` configures
SRAM and is **lost on power cycle** (the serial-flash `.pof` path is out of
scope).
