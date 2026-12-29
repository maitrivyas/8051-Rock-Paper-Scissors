# Rock Paper Scissors on the 8051 Microcontroller

A two-version Rock Paper Scissors game written in 8051 Assembly for the **Atmel AT89C51**. The player chooses Rock, Paper or Scissors using three push buttons. The microcontroller generates a timing-dependent computer choice, compares the moves and displays the result and score on a 16×2 LCD.

The game continues until either side reaches **three points**. The final result is displayed before the game starts again.

This repository contains a physical hardware implementation and a separate version adapted for the **EdSim51** simulator.

## Features

- Three player inputs: Rock, Paper and Scissors.
- Timer0-based pseudo-random computer selection.
- Automatic win, loss and draw detection.
- LCD display of both choices, round result and scores.
- First-to-three scoring.
- End-of-game message and automatic restart.
- Separate firmware for the physical circuit and EdSim51.

## How the Game Works

### Choice encoding

<table border="1" cellpadding="7" cellspacing="0">
  <thead><tr><th align="center">Value</th><th>Move</th></tr></thead>
  <tbody>
    <tr><td align="center"><code>0</code></td><td>Rock</td></tr>
    <tr><td align="center"><code>1</code></td><td>Paper</td></tr>
    <tr><td align="center"><code>2</code></td><td>Scissors</td></tr>
  </tbody>
</table>

### Round sequence

1. The program initializes the 8051 ports, Timer0, scores and LCD.
2. The LCD displays the welcome screen while the program waits for a player input.
3. When a move is detected, the program reads the current Timer0 low and high bytes, adds them and divides the result by three.
4. The remainder (`0`, `1` or `2`) becomes the computer's move.
5. The LCD displays the player's and computer's choices.
6. The program compares the moves, displays the round result and updates the score.
7. When either score reaches three, the LCD displays the overall winner and a closing message. Both scores are reset and a new game begins.

Timer0 runs continuously in 16-bit mode. Because the player presses a button at a variable point in the timer count, the sampled value varies between rounds. The code uses the remainder after division by three as the computer's selection. This is **pseudo-random**, not true random-number generation.

### Winner determination

The program calculates:

`Difference = Player choice − Computer choice`

<table border="1" cellpadding="7" cellspacing="0">
  <thead><tr><th align="center">Difference</th><th>Round result</th></tr></thead>
  <tbody>
    <tr><td align="center"><code>0</code></td><td>Draw — both choices are the same.</td></tr>
    <tr><td align="center"><code>+1</code> or <code>−2</code></td><td>Player wins.</td></tr>
    <tr><td align="center">Any other value</td><td>Computer wins.</td></tr>
  </tbody>
</table>

This works because Rock, Paper and Scissors form a cycle: Rock beats Scissors, Paper beats Rock, and Scissors beats Paper.

## Hardware Implementation

The physical version runs on an **Atmel AT89C51**. Three active-low push buttons provide the player's input, and a 16×2 LCD displays the game.

### Components

<table border="1" cellpadding="7" cellspacing="0">
  <thead><tr><th>Component</th><th>Purpose</th></tr></thead>
  <tbody>
    <tr><td>Atmel AT89C51</td><td>Main microcontroller</td></tr>
    <tr><td>16×2 LCD</td><td>Displays choices, results and scores</td></tr>
    <tr><td>3 push buttons</td><td>Player input</td></tr>
    <tr><td>11.0592 MHz crystal</td><td>Microcontroller clock</td></tr>
    <tr><td>2 × 33 pF capacitors</td><td>Crystal oscillator circuit</td></tr>
    <tr><td>10 µF capacitor and 10 kΩ resistor</td><td>Reset circuit</td></tr>
    <tr><td>Breadboard and jumper wires</td><td>Circuit assembly</td></tr>
    <tr><td>5 V supply</td><td>Power for the circuit</td></tr>
  </tbody>
</table>

### Pin connections

<table border="1" cellpadding="7" cellspacing="0">
  <thead><tr><th>Device</th><th>Signal</th><th>AT89C51 connection</th></tr></thead>
  <tbody>
    <tr><td rowspan="3"><strong>Push buttons</strong></td><td>Rock</td><td><code>P1.0</code></td></tr>
    <tr><td>Paper</td><td><code>P1.1</code></td></tr>
    <tr><td>Scissors</td><td><code>P1.2</code></td></tr>
    <tr><td rowspan="7"><strong>16×2 LCD</strong></td><td>RS</td><td><code>P3.0</code></td></tr>
    <tr><td>EN</td><td><code>P3.1</code></td></tr>
    <tr><td>Data D0–D7</td><td><code>P2.0–P2.7</code></td></tr>
    <tr><td>R/W</td><td>GND</td></tr>
    <tr><td>VSS</td><td>GND</td></tr>
    <tr><td>VDD</td><td>+5 V</td></tr>
    <tr><td>VEE (contrast)</td><td>GND</td></tr>
    <tr><td><strong>Clock</strong></td><td>Crystal</td><td>XTAL1 (pin 19) and XTAL2 (pin 18)</td></tr>
    <tr><td><strong>Reset</strong></td><td>Reset network</td><td>RST (pin 9)</td></tr>
    <tr><td><strong>External access</strong></td><td>EA (pin 31)</td><td>+5 V</td></tr>
  </tbody>
</table>

The three buttons are active-low: pressing a button pulls its input pin low. Port 1's internal pull-ups are used. The hardware LCD is connected in **8-bit mode**.

### Circuit schematic

The circuit schematic was drawn in **Proteus Design Suite**. Proteus was used for schematic design only; the program was tested in EdSim51 and on the physical circuit.

![AT89C51 Rock Paper Scissors circuit schematic](hardware/Schematic.png)

### Physical build

The circuit was assembled on a breadboard and tested using the AT89C51.

<table border="1" cellpadding="6" cellspacing="0">
  <tr>
    <td align="center" width="50%"><img src="hardware/01_initial_setup.jpeg" alt="Initial component setup"><br><strong>Initial component setup</strong></td>
    <td align="center" width="50%"><img src="hardware/02_circuit_wiring.jpeg" alt="Circuit wiring"><br><strong>Circuit wiring</strong></td>
  </tr>
  <tr>
    <td align="center"><img src="hardware/03_welcome_screen.jpeg" alt="LCD welcome screen"><br><strong>Welcome screen</strong></td>
    <td align="center"><img src="hardware/04_player_computer_choices.jpeg" alt="Player and computer choices"><br><strong>Player and computer choices</strong></td>
  </tr>
  <tr>
    <td align="center"><img src="hardware/05_round_result_and_score.jpeg" alt="Round result and score"><br><strong>Round result and score</strong></td>
    <td align="center"><img src="hardware/06_thanks_for_playing.jpeg" alt="Final message"><br><strong>Final message</strong></td>
  </tr>
</table>

## Build and Program the AT89C51

The `firmware` folder contains the hardware source code, Keil project and compiled HEX file.

<table border="1" cellpadding="7" cellspacing="0">
  <thead><tr><th>File</th><th>Description</th></tr></thead>
  <tbody>
    <tr><td><code>RPS.a51</code></td><td>8051 Assembly source for the physical circuit</td></tr>
    <tr><td><code>RPS_Hardware.uvproj</code></td><td>Keil µVision project</td></tr>
    <tr><td><code>RPS.hex</code></td><td>Compiled Intel HEX file for the AT89C51</td></tr>
  </tbody>
</table>

1. Open `firmware/RPS_Hardware.uvproj` in **Keil µVision**.
2. Build the project and confirm that it completes without errors.
3. Use the compiled hardware HEX file, `firmware/RPS.hex`.
4. Connect the AT89C51 to a compatible external programmer (also called a dumper).
5. In the programmer software, select the supported device, load the HEX file, program the chip and verify it.
6. Place the programmed microcontroller in the circuit and power the circuit with 5 V.

The exact programmer model and its software are not specified here because they have not been identified.

## EdSim51 Simulation

A separate version is provided for **EdSim51** because the simulator uses a different LCD and input-pin arrangement. The game rules, Timer0-based computer selection, score handling and end-of-game sequence remain the same.

### Differences between the two versions

<table border="1" cellpadding="7" cellspacing="0">
  <thead><tr><th>Feature</th><th>Physical hardware</th><th>EdSim51</th></tr></thead>
  <tbody>
    <tr><td>Assembly source</td><td><code>RPS.a51</code></td><td><code>RPS2.a51</code></td></tr>
    <tr><td>HEX file</td><td><code>RPS.hex</code></td><td><code>RPS2.hex</code></td></tr>
    <tr><td>LCD mode</td><td>8-bit</td><td>4-bit</td></tr>
    <tr><td>LCD RS</td><td><code>P3.0</code></td><td><code>P1.3</code></td></tr>
    <tr><td>LCD EN</td><td><code>P3.1</code></td><td><code>P1.2</code></td></tr>
    <tr><td>LCD data lines</td><td><code>P2.0–P2.7</code></td><td><code>P1.4–P1.7</code></td></tr>
    <tr><td>Player inputs</td><td><code>P1.0–P1.2</code></td><td><code>P2.0–P2.2</code></td></tr>
  </tbody>
</table>

The simulator version sends LCD data in two 4-bit groups (the high nibble followed by the low nibble). Its LCD initialization routine is adapted for 4-bit operation. The simulator version also uses shorter display delays. The hardware version includes a 20 ms debounce delay; the simulator version instead waits for the selected switch inputs to be released before accepting another move.

### Download and install EdSim51

EdSim51 is a separate application and is not included in this repository. Use the official resources:

<table border="1" cellpadding="7" cellspacing="0">
  <thead><tr><th>Resource</th><th>Purpose</th></tr></thead>
  <tbody>
    <tr><td><a href="https://edsim51.com/">EdSim51 official website</a></td><td>Simulator and download</td></tr>
    <tr><td><a href="https://edsim51.com/installation-instructions/">Installation instructions</a></td><td>Installing and launching the simulator</td></tr>
    <tr><td><a href="https://edsim51.com/users-guide-2/">EdSim51 user guide</a></td><td>Simulator interface and controls</td></tr>
    <tr><td><a href="https://edsim51.com/intel-hex/">Intel HEX instructions</a></td><td>Loading a compiled HEX file</td></tr>
  </tbody>
</table>

### Load and run the program

1. Open EdSim51.
2. Load `simulation/RPS2.hex` using the simulator's **Load** control.
3. Set **Update Freq.** to **50000**.
4. Run the program.

The Update Freq. setting controls how often EdSim51 refreshes its interface. A value of `50000` means the interface is refreshed after 50,000 executed instructions; it is not the microcontroller clock frequency.

### Selecting a move

**Important: This game uses the eight-switch bank labelled `7 6 5 4 3 2 1 0`. It does not use the separate 4×3 numeric keypad or the computer keyboard.**

The EdSim51 version reads `P2.0`, `P2.1` and `P2.2`. These pins correspond to `SW0`, `SW1` and `SW2` in the eight-switch bank.

<table border="1" cellpadding="7" cellspacing="0">
  <thead><tr><th>Switch</th><th>Position in the switch bank</th><th>Game choice</th></tr></thead>
  <tbody>
    <tr><td><strong>SW0</strong></td><td>Rightmost switch, labelled <code>0</code></td><td>Rock</td></tr>
    <tr><td><strong>SW1</strong></td><td>Second from the right, labelled <code>1</code></td><td>Paper</td></tr>
    <tr><td><strong>SW2</strong></td><td>Third from the right, labelled <code>2</code></td><td>Scissors</td></tr>
  </tbody>
</table>

Each move requires two clicks on the **same switch**:

1. Click the selected switch once to close it and register the move (logic 0).
2. Click that same switch again to reopen it and release the input (logic 1).

The program waits for the switch inputs to return to the released state before accepting the next move. Do not use the separate numeric keypad shown elsewhere in the simulator.

### Simulation screenshots

The screenshots below show the EdSim51 interface and the simulation output. Use the horizontal eight-switch bank for the game inputs.

<table border="1" cellpadding="6" cellspacing="0">
  <tr>
    <td align="center" width="50%"><img src="simulation/simulation1.png" alt="EdSim51 simulator interface"><br><strong>EdSim51 interface</strong></td>
    <td align="center" width="50%"><img src="simulation/simulation2.png" alt="EdSim51 simulation output"><br><strong>Simulation output</strong></td>
  </tr>
</table>

## Tools and Technologies

<table border="1" cellpadding="7" cellspacing="0">
  <thead><tr><th>Tool or technology</th><th>Role in the project</th></tr></thead>
  <tbody>
    <tr><td>8051 Assembly</td><td>Game firmware</td></tr>
    <tr><td>Atmel AT89C51</td><td>Target microcontroller</td></tr>
    <tr><td>Keil µVision</td><td>Assembly, build and HEX generation</td></tr>
    <tr><td>EdSim51</td><td>Simulation of the adapted program</td></tr>
    <tr><td>Proteus Design Suite</td><td>Circuit schematic design</td></tr>
    <tr><td>16×2 LCD</td><td>Game output</td></tr>
    <tr><td>Timer0</td><td>Timing-dependent computer choice</td></tr>
    <tr><td>External AT89C51 programmer</td><td>Programming the physical microcontroller</td></tr>
  </tbody>
</table>

## Repository Contents

The repository is organized into three main folders:

- `firmware/` — source code, Keil project and HEX file for the physical AT89C51.
- `hardware/` — circuit schematic and photographs of the physical build.
- `simulation/` — EdSim51-adapted source code, Keil project, HEX file and simulator screenshots.

Keil-generated build folders and local IDE settings are excluded through `.gitignore`. The `.a51`, `.uvproj` and `.hex` project files are kept in the repository.
