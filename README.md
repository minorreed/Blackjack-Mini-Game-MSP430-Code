# Blackjack (ARM Assembly) — STM32F401RE / NUCLEO-F401RE
A simple single-player Blackjack mini game written in ARM assembly for the STM32F401RE microcontroller (NUCLEO-F401RE).  
The game runs on bare metal and uses the board’s peripherals for user input/output.

## Features
- Single-player Blackjack vs dealer
- Hit / Stand gameplay loop
- Aces handled as **1 or 11** (basic logic)
- Dealer draws to **17**
- Win/lose/push outcomes shown on output

## Hardware
- Board: STM32F401RE (NUCLEO-F401RE)
- Clock: default Nucleo clock configuration *(edit if you changed it)*
- I/O used:
  - User Button (B1) for input 
  - LEDs for status
  - UART over ST-LINK (Virtual COM Port) for text UI

## Software / Toolchain
- Language: ARM assembly (Cortex-M4 / Thumb-2)
- IDE: Keil uVision
- Debugger: ST-LINK (on-board)
