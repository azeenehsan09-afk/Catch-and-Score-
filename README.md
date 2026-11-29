# 🧺 CATCH & SCORE

**A falling-object collection game written entirely in x86 Assembly (NASM) for DOS.**

![Assembly](https://img.shields.io/badge/language-x86%20Assembly-blue)
![Assembler](https://img.shields.io/badge/assembler-NASM-orange)
![Platform](https://img.shields.io/badge/platform-DOS%20%2F%20DOSBox-lightgrey)
![Course](https://img.shields.io/badge/course-COAL-green)

Move the basket, catch coins, apples and stars to build your score, and avoid bombs and crosses. You have **2 minutes**. One wrong catch and it's game over!

<!-- Add a screenshot or GIF here: -->
<!-- ![Gameplay](images/Start.png) -->
<!-- ![Gameplay](images/game.png) -->
<!-- ![Gameplay](images/End.png) -->
<!-- ![Gameplay](images/instructions.png) -->

---

## 🎮 Gameplay

| Object | Effect |
|--------|--------|
| 🪙 Coin | **+5** points |
| 🍎 Apple | **+10** points |
| ⭐ Star | **+15** points |
| 💣 Bomb | **GAME OVER** |
| ❌ Cross | **GAME OVER** |

- You control a **basket** at the bottom of the screen.
- Four objects fall at the same time, from random columns.
- The spawn mix is weighted: coins are the most common, then apples, bombs and crosses, and stars are the rarest.
- The game ends when the **2-minute timer** runs out or you catch a bomb or cross.
- Your final score is shown on the end screen.

### Controls

| Key | Action |
|-----|--------|
| `←` Left Arrow | Move basket left |
| `→` Right Arrow | Move basket right |
| `Enter` | Continue / start / exit on the menu screens |

---

## 🚀 Getting Started

### Requirements

- [NASM](https://www.nasm.us/) (the DOS or Windows build)
- [DOSBox](https://www.dosbox.com/) 0.74 or newer (or real DOS / FreeDOS)

### Build

From inside the project folder (in DOSBox, or on your normal terminal):

```bash
nasm catch.asm -o catch.com
```

### Run

```
catch.com
```

### Using DOSBox

Mount the project folder and run the build and game:

```
MOUNT C "C:\path\to\project"
C:
nasm catch.asm -o catch.com
catch.com
```

> ⚠️ **Tip:** DOSBox 0.74 does not support long filenames. Keep all source filenames to **8 characters or fewer** (before `.asm`), otherwise NASM will fail with `unable to open include file`.

> 🖥️ **Bigger screen:** Press `Alt + Enter` for fullscreen, or set `output=opengl` in `dosbox.conf` so the game stretches to fill the window.

---

## 📁 Project Structure

```
catch-and-score/
├── catch.asm      # Main program: includes everything, runs the screen flow
├── data.asm       # Variables, constants, 3x3 sprites, title font, strings
├── video.asm      # Drawing routines (direct video memory, text printing)
├── screens.asm    # Start, instructions and game-over screens
├── ints.asm       # Timer (INT 8) and keyboard (INT 9) interrupt handlers
└── game.asm       # Random numbers, falling objects, collisions, game loop
```

### Program flow

```
startscreen  ->  instrscreen  ->  playgame  ->  endscreen  ->  exit to DOS
 (title)         (how to play)    (2 minutes)    (final score)
```

---

## 🛠️ Technical Details

This project was built to practice low-level concepts from Computer Organization & Assembly Language (COAL):

- **Direct video memory access:** all graphics are drawn by writing character and attribute words straight into text-mode video memory at `0xB800`, with no BIOS drawing calls.
- **Custom sprites:** every object is a 3×3 grid of CP437 characters with colour attributes, where `0x0000` is a transparent cell.
- **Big title font:** the `CATCH` and `SCORE` title text is rendered from a hand-made 5×5 bitmap font.
- **Hooked hardware interrupts:**
  - **INT 8 (timer):** the PIT is reprogrammed to 60 ticks per second. The ISR sets a frame flag 20 times per second and counts down the 120-second game timer.
  - **INT 9 (keyboard):** reads scan codes directly from port `0x60` and tracks arrow key press and release, so the basket moves smoothly while a key is held.
  - The original vectors and PIT rate are saved and **restored** when the game ends.
- **Random numbers:** a linear congruential generator (`seed = seed × 25173 + 13849`), seeded from the real-time clock (ports `0x70` / `0x71`).
- **Collision detection:** column-overlap check against the basket when an object reaches the basket's row.
- **Stack-based parameter passing** for all drawing and game subroutines.

### Game constants (`data.asm`)

| Constant | Value | Meaning |
|----------|-------|---------|
| `NOBJ` | 4 | Number of falling objects |
| `FALLDELAY` | 3 | Frames between each one-row fall |
| `PROW` | 20 | Row of the basket |
| `timeleft` | 120 | Game length in seconds |

Tweak these to change the difficulty.

---

## 🔧 Possible Improvements

- Increasing difficulty over time (faster falling, more objects)
- High-score saving to a file
- Sound effects through the PC speaker
- Lives system instead of instant game over
- Pause key

---

## 👤 Author

**Azeen Ehsan**

COAL Project
[GitHub](https://github.com/azeenehsan09-afk)

---

## 📄 License

This project is for educational purposes. Feel free to use it as a learning reference. 
