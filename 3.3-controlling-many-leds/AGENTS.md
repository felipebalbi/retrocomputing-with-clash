# AGENTS.md — controlling-many-leds

Book **§3.3** on the Terasic Cyclone V GX Starter Kit (C5G): the ten slide
switches `SW[9:0]` drive the ten red LEDs `LEDR[9:0]` through a **purely
combinational** top — no clock, no register, no reset. Laid out to match the
upstream clash-starters `orangecrab` project and the `cyclonev-clash-examples`
siblings. See `README.md` for the human-facing walkthrough.

The teaching axis is **wide, vectored I/O**: a whole bus in, a whole bus out,
with no state between them.

## Names

- Directory: `3.3-controlling-many-leds/` (carries the book section).
- Cabal package + Quartus project (`QPROJ`): `controlling-many-leds`.
- Haskell module + Makefile `NAME`: `ControllingManyLeds`.
- Top entity: `topEntity` (upstream name; `makeTopEntity` fixes the port names).

A Cabal package name can't contain a `.` and a Haskell module must be a
capitalized identifier, so all three names diverge from the directory name.

## Source layout (orangecrab-style)

```
3.3-controlling-many-leds/
  bin/   Clash.hs / Clashi.hs        thin Clash.Main wrappers (clash, clashi exes)
  src/   ControllingManyLeds.hs      top: topEntity (switches -> leds) + makeTopEntity
  tests/ unittests.hs                tasty runner
         Tests/ControllingManyLeds.hs
  controlling-many-leds.tcl          Quartus project script (device, switches/leds pins)
  Makefile  build.cfg               Clash -> Quartus -> program
```

No `src/hw`, `src/sim`, or `src/build` nesting — synthesizable code and tests
split by the top-level `src/` vs `tests/` dirs, like orangecrab. **This scaffold
ships `src/` and `tests/` empty**: the Clash is authored separately. The `.cabal`
already names `ControllingManyLeds` (lib) and `Tests.ControllingManyLeds` (test);
add those modules and `stack build` / `stack test` work.

## Purely combinational — no clock, no reset

- `topEntity` is a pure function `switches -> leds` over plain values
  (`BitVector 10` or `Vec 10 Bit`), **not** `Signal`s. No `Clock`, no
  `HiddenClockResetEnable`, no `register`.
- Because there is no clock domain, Clash emits **no `create_clock`** and
  `controlling-many-leds.tcl` adds **no `SDC_FILE`** — there is nothing to
  constrain. Don't hand-write an SDC to "add timing"; a combinational design has
  none. (The clocked siblings single-source their SDC from Clash; this design has
  no such file.)
- `makeTopEntity` fixes the Verilog port names `SWITCHES` / `LEDS`; the wide
  ports render as packed `[9:0]` buses, which the `.tcl` binds index by index.
  The `.tcl` assignments must match this exact case (Quartus is case-sensitive).

## Build flow (two stages)

Identical to the siblings:

1. **Clash → Verilog (stack):** `stack run clash -- ControllingManyLeds --verilog`
   → `verilog/ControllingManyLeds.topEntity/topEntity.v`.
2. **Gates → board (make):** stage HDL into
   `_build/ControllingManyLeds/01-hdl/`, build the Quartus project with
   `quartus_sh -t controlling-many-leds.tcl ControllingManyLeds` into
   `_build/ControllingManyLeds/02-quartus/`, then `quartus_map → quartus_fit →
   quartus_asm → quartus_sta`, and `quartus_pgm`. Tool paths from `build.cfg`.

## Quartus specifics

- **TCL builds the project; the Makefile runs the stages.**
  `controlling-many-leds.tcl` (run via `quartus_sh -t controlling-many-leds.tcl
  ControllingManyLeds`) only writes the `.qsf`. Its `project_new` name is
  `controlling-many-leds`, matching the Makefile's `QPROJ` so the discrete
  stages (`quartus_map controlling-many-leds`, …) find the revision.
- **Recipes `cd $(QDIR)` first.** Quartus CLI tools are cwd-oriented; the `.tcl`
  is passed by absolute path and uses paths relative to the project dir
  (`../01-hdl/...`).
- **Two banks, two I/O standards.** `SWITCHES[9:0]` is **1.2 V** (`SW[9:0]`),
  `LEDS[9:0]` is **2.5 V** (`LEDR[9:0]`) — each bank carries its own standard.
  Change a port name in `src/` and the `.tcl` must follow (name and case). Pins
  from Terasic's `C5G_Default.qsf`:
  - `SWITCHES[9:0]` → AC9, AE10, AD13, AC8, W11, AB10, V10, AC10, Y11, AE19
  - `LEDS[9:0]`     → F7, F6, G6, G7, J8, J7, K10, K8, H7, J10
- **No clock, no SDC.** See above.
- **Device string is `5CGXFC5C6F27C7`** — drop the trailing `N`, or `quartus_map`
  errors "Part name … is illegal".
- **`.sof` is volatile** (SRAM config); the serial-flash `.pof` path is out of scope.

## Tests

`stack test` runs the tasty suite (pure Haskell, no FPGA). The scaffold points
the test-suite at `Tests.ControllingManyLeds`; author it alongside the design.
For a combinational bus map, a natural check is that `leds` equals the identity
(or whatever mapping the book specifies) across the input space.

## What NOT to do

- **Don't give the top a clock or reset port** — the mapping is combinational.
- **Don't hand-write an SDC** — there is no clock to constrain; leave `SDC_FILE`
  out of the `.tcl`.
- Don't reintroduce `src/{hw,sim}` nesting, trim the cabal `common-options`,
  collapse the staged Quartus tools into one `execute_flow`, or bump Clash off
  the `stack.yaml` pin without updating the `clash-prelude` bound.
