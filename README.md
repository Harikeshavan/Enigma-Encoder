# Verilog Enigma Machine Simulator

This project is a synthesizable Verilog implementation of the historic **Enigma cipher machine**, used during World War II for secure communications. It simulates rotor-based encryption with configurable rotors, ring settings, and reflectors.

## Features
- **Three Configurable Rotors**: Left, middle, and right rotors with historical wiring and notch positions, supporting double-stepping.  
- **Ring Settings**: Allows offset adjustments for each rotor to modify letter mappings.  
- **Reflector Support**: Implements multiple historical reflectors (A, B, C) for reversible encryption.  
- **Character Handling**: Only uppercase letters (A–Z) are processed; other inputs remain unchanged.  
- **Modular Arithmetic Functions**: Ensures correct rotor and ring computations.  
- **Testbench Included**: Fully functional testbench (`tb_enigma`) for simulation and waveform verification.

## Usage
1. Instantiate the `enigma` module with desired rotor selections, initial positions, ring settings, and reflector type.
2. Apply an 8-bit ASCII input character at each clock cycle.
3. Read the encrypted output from the `op` output.
4. Run the testbench to simulate multiple input sequences and observe outputs in a VCD waveform file.

# Enigma Rotor Mappings

## Rotor A

| Input | Forward | Backward |
|-------|---------|----------|
| A     | E       | U        |
| B     | K       | W        |
| C     | M       | Y        |
| D     | F       | G        |
| E     | L       | A        |
| F     | G       | D        |
| G     | D       | F        |
| H     | Q       | P        |
| I     | V       | V        |
| J     | Z       | Z        |
| K     | N       | K        |
| L     | T       | L        |
| M     | O       | M        |
| N     | W       | N        |
| O     | Y       | O        |
| P     | H       | T        |
| Q     | X       | Q        |
| R     | U       | R        |
| S     | S       | S        |
| T     | P       | T        |
| U     | A       | U        |
| V     | I       | I        |
| W     | B       | W        |
| X     | R       | X        |
| Y     | C       | Y        |
| Z     | J       | Z        |

## Rotor B

| Input | Forward | Backward |
|-------|---------|----------|
| A     | A       | A        |
| B     | J       | J        |
| C     | D       | P        |
| D     | K       | D        |
| E     | S       | Z        |
| F     | I       | F        |
| G     | R       | G        |
| H     | U       | L        |
| I     | X       | I        |
| J     | B       | B        |
| K     | L       | K        |
| L     | H       | L        |
| M     | W       | O        |
| N     | T       | T        |
| O     | M       | Y        |
| P     | C       | U        |
| Q     | Q       | Q        |
| R     | G       | R        |
| S     | Z       | X        |
| T     | N       | S        |
| U     | P       | U        |
| V     | Y       | V        |
| W     | F       | W        |
| X     | V       | V        |
| Y     | O       | Y        |
| Z     | E       | Z        |

## Rotor C

| Input | Forward | Backward |
|-------|---------|----------|
| A     | B       | T        |
| B     | D       | A        |
| C     | F       | G        |
| D     | H       | B        |
| E     | J       | P        |
| F     | L       | C        |
| G     | C       | S        |
| H     | P       | D        |
| I     | R       | I        |
| J     | T       | J        |
| K     | X       | K        |
| L     | V       | L        |
| M     | Z       | V        |
| N     | N       | N        |
| O     | Y       | Z        |
| P     | E       | H        |
| Q     | I       | Y        |
| R     | W       | R        |
| S     | G       | X        |
| T     | A       | T        |
| U     | K       | U        |
| V     | M       | L        |
| W     | U       | W        |
| X     | S       | K        |
| Y     | Q       | O        |
| Z     | O       | M        |
