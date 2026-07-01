# AGENTS.md

Conventions for AI agents (Copilot, Codex, Cursor, Aider, …) and human
contributors working in this repository. Per-project specifics live in
`<project>/AGENTS.md` and override anything below.

## Repo overview

Worked examples from the **Retrocomputing with Clash** book, brought up with
[Clash](https://clash-lang.org/) (Haskell HDL) on the **Terasic Cyclone V GX
Starter Kit** (C5G, Intel/Altera `5CGXFC5C6F27C7N`). Sibling of
`cyclonev-clash-examples`: same clash-starters front end, but the gates → board
backend is **Quartus Prime Lite**. Each top-level directory is a self-contained
example named after the book section it implements, laid out to match the
upstream [clash-starters](https://github.com/clash-lang/clash-starters) projects
(notably `orangecrab`).

```
3.3-controlling-many-leds/
```

## Project layout (per example)

Mirrors the upstream clash-starters layout — **not** a `src/{hw,sim}` shape:

```
<project>/
  bin/    Clash.hs / Clashi.hs    thin Clash.Main wrappers (clash, clashi exes)
  src/    <Top>.hs + helpers      synthesizable code; one module owns topEntity
  tests/  unittests.hs + Tests/   tasty test-suite, run via `stack test`
  <project>.cabal  stack.yaml
  hie.yaml                       pins the HLS cradle to stack components
  .dir-locals.el                 points haskell-mode's C-c C-l at the clashi REPL
  Makefile  build.cfg            gates + programming (quartus_map/fit/asm/sta/pgm)
  <project>.tcl                  Quartus project-generation script (device + pins)
```

The on-disk **directory** name carries the book section (e.g.
`3.3-controlling-many-leds`); the **Cabal package** / **Quartus project** name
is a plain slug (`controlling-many-leds`) and the **Haskell module** / Makefile
`NAME` is its CamelCase form (`ControllingManyLeds`). A Cabal package name can't
contain a `.`, and a Haskell module must be a capitalized identifier — hence the
divergence from the directory name.

## Build flow (two stages)

Standard Clash architecture, same as upstream clash-starters:

1. **Clash → Verilog (stack):** `stack run clash -- <Top> --verilog`.
   The `bin/Clash.hs` wrapper is a verbatim `Clash.Main.defaultMain` shim.
2. **Verilog → bitstream → board (make):** the `Makefile` drives Quartus as a
   staged pipeline — `quartus_sh -t <project>.tcl` (project + pins) then
   `quartus_map → quartus_fit → quartus_asm → quartus_sta`, and `quartus_pgm`
   for JTAG programming. Tool paths are factored into `build.cfg` (overridable
   via a gitignored `build.cfg.local`). The Makefile also invokes stage 1 so a
   bare `make` is self-contained.

`stack test` runs each project's tasty suite.

## Quartus specifics

- **TCL builds the project; the Makefile runs the stages.** `<project>.tcl`
  (run via `quartus_sh -t`) writes device, pins, source files, and any SDC into
  the generated `<project>.qsf`. Each compile stage is then a discrete Quartus
  CLI executable.
- **Pins bind to the Clash port names.** Quartus assignments map the
  `makeTopEntity` port names (e.g. `switches`, `leds`) to pin **locations** and
  **I/O standards**, not to Terasic's board labels (`SW[0]`, `LEDR[0]`). Values
  come from Terasic's `C5G_Default.qsf`; nothing is copied wholesale.
- **Timing comes from Clash's generated `topEntity.sdc`** for *clocked* designs;
  a purely **combinational** design has no clock domain, so Clash emits no
  `create_clock` and the `.tcl` adds no `SDC_FILE` (nothing to constrain).
- **Quartus CLI is cwd-oriented.** Recipes `cd` into the per-project build dir
  (`_build/<NAME>/02-quartus/`) before invoking `quartus_*`.
- **Device string is `5CGXFC5C6F27C7`** — drop the trailing `N` (lead-free
  package suffix) or `quartus_map` errors "Part name … is illegal".
- **`.sof` is volatile** (SRAM configuration, lost on power cycle). Flash
  (`.pof`) programming is intentionally out of scope for these smoke tests.

## File conventions

- **LF line endings only.** Run `dos2unix` on anything edited on a Windows host.
- Example directory names are **lowercase** with the book section prefix
  (`3.3-controlling-many-leds/`). Haskell module identifiers must stay
  capitalized (`module ControllingManyLeds`), and a project's top entity keeps
  the upstream name `topEntity`.
- The `<project>.cabal` `common-options` (extensions + `ghc-options`) are
  adopted from the clash-starters projects and are load-bearing for Clash —
  don't trim them.
- **`hie.yaml` must enumerate cradle components.** Each project's cabal builds
  two executables (`clash`, `clashi`), each with its own `main-is`, so a bare
  `cradle: stack:` leaves `stack repl` unable to pick a main module. List the
  components by path instead (lib / exe:clash / exe:clashi / test).
- **`.dir-locals.el` points the REPL at `clashi`.** Editor config like
  `hie.yaml`; needs `interactive-haskell-mode` enabled.

## Commit conventions

- Short imperative subject lines.
- AI-pair-programmed commits include the trailer:
  ```
  Co-authored-by: Copilot <223556219+Copilot@users.noreply.github.com>
  ```

## What NOT to do

- Don't add lint/build/test infrastructure beyond the existing toolchain
  (stack, Quartus Prime Lite). It's intentional. (`hie.yaml` and `.dir-locals.el`
  are not build tooling — they're editor config; keep them.)
- Don't run sims or builds the user didn't ask for; running an existing
  `stack test` after a change is fine.
- Don't create planning `.md` files inside the repo. Use the per-session
  workspace for ephemeral plans.
- Don't restructure an example away from the upstream clash-starters layout
  (no `src/{hw,sim,build}` nesting).
