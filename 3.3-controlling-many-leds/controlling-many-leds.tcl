# Quartus project-generation script for the C5G controlling-many-leds example.
#
# Run by the Makefile as:  quartus_sh -t <abs path>/controlling-many-leds.tcl <NAME>
# with the cwd set to _build/<NAME>/02-quartus/ (Quartus CLI tools are
# cwd-oriented). It (re)creates the `controlling-many-leds` project there, writing
# device, source, and pin assignments into controlling-many-leds.qsf. The discrete
# compile stages (quartus_map/fit/asm/sta) are then driven from the Makefile,
# mirroring the reference repo's yosys/nextpnr/icepack/iceprog split.
#
# Paths are relative to the project dir (_build/<NAME>/02-quartus/): the Clash
# output is staged one level up in ../01-hdl/ by the Makefile before this runs.
#
# Single top (ControllingManyLeds); NAME is forwarded only for parity with the
# sibling examples' build machinery, and is unused here (one design, fixed pins).

package require ::quartus::project

# -overwrite: re-run from a clean slate each build; the Makefile owns staleness.
# The project name must match the Makefile's QPROJ (controlling-many-leds) so the
# discrete stages (quartus_map controlling-many-leds, ...) find the revision they
# expect.
project_new controlling-many-leds -overwrite

# --- Machine -----------------------------------------------------------------
set_global_assignment -name NUM_PARALLEL_PROCESSORS ALL

# --- Device ------------------------------------------------------------------
# Terasic Cyclone V GX Starter Kit (C5G). The chip is marked 5CGXFC5C6F27C7N,
# but Quartus's DEVICE name drops the trailing "N" (the lead-free package
# suffix): the valid device string is 5CGXFC5C6F27C7. Keeping the "N" makes
# quartus_map fail with "Part name ... is illegal".
set_global_assignment -name FAMILY "Cyclone V"
set_global_assignment -name DEVICE 5CGXFC5C6F27C7

# --- Top level + sources -----------------------------------------------------
# Clash names the entity `topEntity`; keep Quartus's top in sync so the pin
# assignments below bind to its ports.
set_global_assignment -name TOP_LEVEL_ENTITY topEntity
set_global_assignment -name VERILOG_FILE ../01-hdl/topEntity.v

# --- Timing ------------------------------------------------------------------
# This design is purely COMBINATIONAL: switches -> leds, no clock domain. Clash
# emits no create_clock (there is no clock), so there is nothing to constrain and
# no SDC_FILE is added. The clocked siblings single-source their timing from
# Clash's generated topEntity.sdc; a clockless top has no such file to reference.

# --- Pins --------------------------------------------------------------------
# Bind the Clash port names to C5G pin LOCATIONS and I/O STANDARDS. The Terasic
# board labels (SW[9:0], LEDR[9:0]) are irrelevant to Clash; only the
# pin/location/standard matter. The wide input/output ports render as packed
# [9:0] buses (true for both `BitVector 10` and `Vec 10 Bit` under makeTopEntity),
# so SWITCHES[$i] / LEDS[$i] bind index by index, matching the generated Verilog.
# The port NAMES and CASE must match the makeTopEntity annotations in src/ (here
# the uppercase SWITCHES / LEDS) — Quartus is case-sensitive, so a lowercase
# assignment would leave the real ports unbound. Values from Terasic's
# C5G_Default.qsf.
#
# NOTE the two banks sit on DIFFERENT I/O standards (mixed-voltage banks): the
# slide switches are 1.2 V, the red LEDs are 2.5 V.
#
#   SWITCHES[9:0] -> SW[9:0],   all 1.2 V   (slide switches)
#   LEDS[9:0]     -> LEDR[9:0], all 2.5 V   (red user LEDs)

# Slide switches SW[9:0] -> SWITCHES[9:0].
set switch_pins {PIN_AC9 PIN_AE10 PIN_AD13 PIN_AC8 PIN_W11 PIN_AB10 PIN_V10 PIN_AC10 PIN_Y11 PIN_AE19}
for {set i 0} {$i < 10} {incr i} {
    set_location_assignment [lindex $switch_pins $i] -to SWITCHES[$i]
    set_instance_assignment -name IO_STANDARD "1.2 V" -to SWITCHES[$i]
}

# Red bank LEDR[9:0] -> LEDS[9:0].
set led_pins {PIN_F7 PIN_F6 PIN_G6 PIN_G7 PIN_J8 PIN_J7 PIN_K10 PIN_K8 PIN_H7 PIN_J10}
for {set i 0} {$i < 10} {incr i} {
    set_location_assignment [lindex $led_pins $i] -to LEDS[$i]
    set_instance_assignment -name IO_STANDARD "2.5 V" -to LEDS[$i]
}

# Unused/dual-purpose pins keep Quartus's safe default ("as input tri-stated
# with weak pull-up"); not overridden for this smoke test.

project_close
