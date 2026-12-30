# FPGA Mastermind

The code-breaking game Mastermind, built in Verilog and running on a Tang Nano 9K FPGA board. Two players can face each other, or one player can try to beat the circuit.

![The game running on the board, showing a score of 0-1](docs/board.jpg)

*The display shows the score: player A has 0, player B has 1.*

## How it plays

1. One player enters a secret code of four letters from **A, C, E, F, H, L, U**.
2. The other player has three tries to guess it.
3. After each guess, a pair of LEDs lights up for every letter:

| LEDs | Meaning |
|---|---|
| on, on | right letter, right place |
| off, on | the letter is in the code, but in another place |
| off, off | the letter is not in the code |

4. A correct guess gives the point to the guesser. After three misses, the point goes to the other player and the secret code is shown.
5. The players swap roles. The first to two points wins.

While one player is entering letters, the other player's button does nothing.

### Single-player mode

Turn on SW3 and press reset. When player A presses enter, the circuit makes its own secret code from a random bit stream. Player A gets three tries in a single round.

## Controls

| Input | Use |
|---|---|
| SW2, SW1, SW0 | choose a letter |
| BTN3 | enter, player A |
| BTN0 | enter, player B |
| BTN2 | reset |
| SW3 | single-player mode |

<details>
<summary>Letter codes (SW2 SW1 SW0)</summary>

| Switches | Letter |
|---|---|
| 001 | A |
| 010 | C |
| 011 | E |
| 100 | F |
| 101 | H |
| 110 | L |
| 111 | U |

`000` is shown as a dash and is not accepted as a letter.

</details>

## How it works

```mermaid
flowchart LR
    B[Buttons] --> D[Debouncers]
    D --> M[Two-player game]
    D --> S[Single-player game]
    R[Random bits] --> S
    M --> X{SW3}
    S --> X
    X --> O[LEDs and 7-segment display]
```

Each game mode is its own finite state machine: 19 states for two players and 13 for single player. Both run on a 50 Hz clock divided down from the board's main clock, so messages such as the score or the remaining lives stay on screen for about two seconds. SW3 selects which game drives the LEDs and the display.

For the single-player code, the circuit collects 12 random bits and splits them into four 3-bit letters. If a letter comes out as `000`, it becomes an A.

## Files

| File | What it does | Written by |
|---|---|---|
| `mastermind.v` | two-player game | us |
| `mastermind_bonus.v` | single-player game | us |
| `top_module.v` | connects everything and switches modes | us, from the course template |
| `tangnano9k.cst` | pin assignments | course file, adapted by us |
| `clk_divider.v`, `debouncer.v`, `ssd.v`, `rng_module.v` | clock, buttons, display and random bits | course staff |

## Build it

You need a Tang Nano 9K with the course's expansion board, which adds the buttons, switches, LEDs and display.

The project was built with the [Lushay Code](https://marketplace.visualstudio.com/items?itemName=lushay-labs.lushay-code) extension for VS Code and the OSS CAD Suite. Open this folder in VS Code and run **Build and Program**. The top module is already set in `project.lushay.json`.

## Team

Built by Arda Karayel and Bekir Can Aracı for CS303 Logic and Digital System Design at Sabancı University, Fall 2025.
