# 🐍 Snake Game – 8086 Assembly

A classic Snake game written entirely in **8086 assembly language** (NASM syntax)
for a DOS text-mode screen. The snake is controlled with the arrow keys, eats
four different kinds of food, speeds up as the score grows, and the best score
is saved to a file between runs.

> **Course:** Computer Organization and Assembly Language (COAL)
> **Submitted to:** Ms. Saira Arif

## 👩‍💻 Team

| Name | Roll No. |
|---|---|
| Minahil Mustafa | 25L-0030 |
| Fizza Noor | 25L-0029 |

## ✨ Features

- Snake starts with **3 segments** and moves to the right
- **Arrow keys** change direction (the snake cannot reverse straight into itself)
- **4 food types** with different points:

| Food | Symbol | Points |
|---|---|---|
| Normal | `*` | 10 |
| Special | `$` | 20 |
| Bonus | `@` | 30 |
| Mega | `&` | 40 (snake grows by 2) |

- Food is never placed on top of the snake
- The game **gets faster** as the score increases
- Game over when the snake hits a **wall**, hits **itself**, or when you press **Esc**
- **High score** is saved in `highscore.dat` and loaded on the next run
- Score and best score are shown at the top of the screen

## 🎮 Controls

| Key | Action |
|---|---|
| ↑ ↓ ← → | Move the snake |
| Esc | Quit the game |

## 🚀 How to Build and Run

Requirements: [NASM](https://www.nasm.us/) and [DOSBox](https://www.dosbox.com/)
(or any DOS environment).

```bash
nasm game.asm -o game.com
```

Then run it inside DOSBox:

```
mount c C:\path\to\this\folder
c:
game.com
```

The program starts with `[org 0x0100]`, so it must be assembled as a `.com` file.
`highscore.dat` is created automatically in the same folder after your first game.

## 🗂️ Project Structure

```
Snake-Game-8086-Assembly/
├── game.asm                          # Complete game source code
├── Snake_Game_Project_Report.docx    # Project report
└── README.md
```

## 🧩 Program Structure

The whole game is in one file, in this order:

1. **Data declarations** – snake array, length, head position, direction, food position and type, score, high score, delay, flags
2. **Subroutines** – screen, drawing, input, movement, score and file handling
3. **Start-up code** – sets up the screen, loads the high score, draws the first frame
4. **Main game loop** – reads input, moves the snake, redraws, checks game over, delays
5. **Finish section** – saves the high score and shows the Game Over screen

## 🔧 Subroutines

| Subroutine | Purpose |
|---|---|
| `clrscr` | Clears the screen and sets text video mode |
| `loadhighscore` | Reads `highscore.dat` (sets 0 if the file is missing or invalid) |
| `savehighscore` | Creates or opens `highscore.dat` and writes the best score |
| `drawborder` | Draws the border of the game area |
| `clearpos` | Erases one screen position (used when the tail moves) |
| `drawsnake` | Draws the snake from the snake array |
| `drawfood` | Draws the food symbol for the current food type |
| `randomfood` | Picks a random food position and type, avoiding the snake |
| `getinput` | Checks for a key press (arrows and Esc) |
| `movesnake` | Moves the snake, checks walls, body and food, updates score, growth and speed |
| `printnum` | Converts a number to digits and prints it |
| `drawhud` | Shows the score and best score at the top |
| `delay` | Waits between moves (with a fallback delay loop) |
| `gameover` | Shows the Game Over screen with final and high score |

## 📚 COAL Concepts Used

| Concept | Where it is used |
|---|---|
| Registers | AX, BX, CX, DX, SI, DI and ES hold values and addresses |
| Data types and declaration | `DB` for bytes, `DW` for words, `times` to reserve the snake array |
| Memory addressing | `[score]`, `[headx]`, `[snake+si]` |
| Data transfer | `MOV` between registers and memory |
| Arithmetic | `ADD`, `SUB`, `INC`, `DEC`, `MUL`, `DIV`, `SHL` for score, movement and positions |
| Compare and jump | `CMP` with `JE`, `JNE`, `JC`, `JLE`, `JGE` |
| Loops | `LOOP` and `REP` string instructions (e.g. drawing the border) |
| Stack | `PUSH` / `POP` to save and restore registers in subroutines |
| Subroutines | `CALL` and `RET` |
| Interrupts | `INT 10h` (screen), `INT 16h` (keyboard), `INT 21h` (DOS output and file I/O), `INT 15h` (delay) |
| Video memory | Direct writes to segment `B800h` for characters and colors |
| Flags | Carry flag (`JC`) checked after file operations |

## 👥 Work Division

| Member | Contribution |
|---|---|
| Minahil Mustafa | Overall game structure, data, screen and drawing routines, testing and bug fixing |
| Fizza Noor | Keyboard input, snake movement, food generation, score updating, collision checking, high score save/load |

Most of the work was done together, with discussion and testing as a group.
