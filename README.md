# Vending machine on FPGA (VHDL, Basys 3)

A 2 EUR vending machine described in VHDL for a Digilent Basys 3 board
(Xilinx Artix-7). Two push-buttons act as 1 EUR and 2 EUR coin sensors, an LED
is the door that releases the product for one second, and the 7-segment
display shows the current state (`a`, `b`, `C`).

This started as a university assignment (University of Catania, 2024/25,
written with Matteo Bonanno). The original code ran on the board in Vivado.
This repository keeps it unchanged in `original/` and adds a reworked
version, with a self-checking testbench that runs in CI on every push.

```
            1 EUR                1 EUR
   IDLE  ----------> ONE_EURO ----------> DISPENSE (door open 1 s)
   "a"                 "b"                  "C"
     \___________________ 2 EUR ____________/  |
                                               | after 1 s
   IDLE <--------------------------------------+
```
In `ONE_EURO`, a 2 EUR coin is rejected (the machine gives no change).
Two coins at the same time are rejected in every state, and coins are
ignored while the door is open.

## Layout

```
original/                 code as submitted for the course
src/button_input.vhd      synchronizer + debouncer + edge detector
src/vending_fsm.vhd       Moore state machine with a door timer
src/seg7_decoder.vhd      hex to 7-segment, latch-free
src/top.vhd               Basys 3 top level, single 100 MHz clock
sim/tb_top.vhd            self-checking testbench (GHDL)
constraints/basys3.xdc    pin assignments
```

## What I'd fix today

1. **A logic signal used as a clock.** The original divided the 100 MHz
   clock down to 1 Hz with a counter and fed that signal into the state
   machine's clock input. On an FPGA, a clock made from logic does not use
   the dedicated clock network, so the tools cannot time it properly. Now
   everything runs on the board clock, and time is measured with counters.
2. **The divider never counted in simulation.** Its counter had no initial
   value or reset. In simulation it starts as `U` and then becomes `X`
   forever (checked with GHDL). On the real FPGA, registers power up at 0, so
   the board hid the problem. This mismatch between simulation and hardware
   is the kind of thing that costs days on a bigger design.
3. **A latch in the 7-segment decoder.** `when others => null` inside a
   combinational process means "keep the old value" for unlisted inputs,
   which infers a latch. The decoder is now a selected assignment that
   covers every input.
4. **Incomplete sensitivity list.** The next-state process read `rst`
   without listing it, so simulation and synthesis could disagree. The state
   machine is now a single clocked process.
5. **Asynchronous buttons, no debouncing.** Buttons went straight into the
   logic. The very slow 1 Hz clock hid bouncing, but holding a button made
   the machine count the coin again on every tick. Now each button passes
   through a two-flip-flop synchronizer, a debouncer and an edge detector, so
   one press is exactly one coin, however long it is held.
6. **Non-standard libraries.** `std_logic_arith` / `std_logic_unsigned` are
   vendor packages; the rework uses the standard `numeric_std`.

## Simulation

```sh
sudo apt install ghdl   # or your distribution's equivalent
make sim
```

The testbench drives the buttons with bounce at both ends and checks the
display and the door after every step:

- 2 EUR coin opens the door once
- 1 + 1 EUR opens the door once
- 2 EUR coin rejected after 1 EUR
- reset during operation
- a long press counts as one coin
- coins pressed while the door is open are ignored
- a glitch shorter than the debounce time is not a coin

The run ends with `ALL TESTS PASSED`, or fails the CI job.

> **Status:** the original design ran on the Basys 3 during the course. The
> reworked version passes the testbench in GHDL but has not yet been
> synthesized and run on the board again.

## License

MIT
