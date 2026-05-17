<div align="center">

<img src="assets/banner.svg" width="100%" alt="ZUMA"/>

</div>

---

<div align="center"><sub>— TABLE OF CONTENTS —</sub></div>

&nbsp;[Overview](#overview) &nbsp;·&nbsp; [How It Works](#how-it-works) &nbsp;·&nbsp; [Levels](#levels) &nbsp;·&nbsp; [Procedures](#procedures) &nbsp;·&nbsp; [Build & Run](#build--run) &nbsp;·&nbsp; [Controls](#controls) &nbsp;·&nbsp; [Team](#team)

---

## Overview

**Zuma** is a terminal-based color-matching ball shooter written **entirely in x86 Assembly** using the **Irvine32 library**, developed in **Visual Studio 2022** for **AL2002: Computer Organization & Assembly Language** at **FAST NUCES Islamabad**.

A player cannon sits at the center of a walled console arena. Colored balls travel a predefined path toward an endpoint. The player fires colored projectiles — when the fireball's color matches a ball's, it destroys that ball and triggers chain reactions on adjacent matches. Clear all balls to win. Fail to stop them reaching the endpoint and you lose.

Every system — the game loop, 8-directional movement, color matching, chain reactions, power-up handling, score arithmetic, file I/O, win/loss screens — is implemented in raw x86 Assembly using `PROC`/`ENDP` blocks, `pusha`/`popa` register management, and Irvine32 console I/O calls.

---

## How It Works

### Arena & Rendering

- Arena drawn via `DrawWall PROC` using hardcoded `walls BYTE` string array — 25 rows of box-drawing characters rendered with `GoToXY` + `mWrite`
- Score and level displayed at top of arena on every redraw
- All rendering is **console-based** — no graphics library, just cursor positioning and color codes

### Player Cannon

- Starts at `(xPos=56, yPos=15)` — center of the arena
- 8 directional sprites stored as byte arrays: `player_right`, `player_left`, `player_up`, `player_down`, `player_upright`, `player_upleft`, `player_downright`, `player_downleft`
- `PrintPlayer PROC` reads `xDir`/`yDir` to select and render the correct sprite

### Fireball

- `FireBall PROC` — fires from player position in `xDir`/`yDir` direction
- Fireball color: `fire_color db 14` (Yellow); emitter color tracked separately in `emitter_color1`
- Fireball erases itself each step, redraws at new position via `GoToXY` + `SetTextColor`
- Bounds enforced against arena walls each step

### Ball Chain

- 5 balls per level, each tracked by: `currentposx`, `currentposy`, `ballColors`, `status`
- Balls follow a **hardcoded coordinate path** (`lvl1pathX`/`lvl1pathY` arrays), stepping through each index
- `pathindex` tracks how far along the path the front ball is; each ball trails one index behind the next

### Color Matching & Collision

- `Checkcollision PROC` — per-frame: compare fireball `(fire_col, fire_row)` against each ball's `(currentposx, currentposy)`
- On position match → `CheckEmitterBallColor PROC` — compare `emitter_color1` against ball's color entry in `ballColors`
- On position **and** color match: ball `status` cleared, `ChainReaction PROC` fires to clear adjacent same-color balls, `UpdateScore` increments score
- Power-up balls (`status = 2`) trigger `EndingScreenwin` (level clear) when hit

### Score & File I/O

- `score db 0` — incremented by `UpdateScore PROC` each hit
- `IntToStr ENDP` — integer to ASCII for display
- `filestuff PROC` / `filestuff2 PROC` — read and append player scores to `playerscores.txt` using Irvine32 `OpenInputFile`, `ReadFromFile`, `CreateOutputFile`, `WriteToFile`
- Player name entered at game start via `Getpname PROC`, stored in `pname BYTE 30 DUP(0)`

---

## Levels

| Level | Path | Ball Colors | Notes |
|-------|------|-------------|-------|
| 1 | Horizontal right (`y=6`, `x=40→60`) | Green (`2`) | Straight lane |
| 2 | L-shape — vertical down then right | Green + Red (`3, 2`) | Corner turn |
| 3 | Horizontal right then U-turn left | Green + Red + power-up | Path doubles back |

`levelInfo db` tracks active level. `checklvl PROC` dispatches to `lvl1`, `lvl2`, or `lvl3` based on current value.

---

## Procedures

| Procedure | Role |
|-----------|------|
| `main` | Entry — calls `Getpname`, `mm` (menu), `filestuff`, `InitialiseScreen`, `MovePlayer` |
| `MovePlayer` | Recursive game loop — reads keys, updates `xDir`/`yDir`, fires on Space |
| `FireBall` | Projects fireball from player in current direction |
| `DrawWall` | Renders arena border + score + level |
| `PrintPlayer` | Renders directional cannon sprite |
| `Checkcollision` | Compares fireball pos + color against each ball |
| `ChainReaction` | Destroys adjacent same-color balls on hit |
| `CheckEmitterBallColor` | Compares `emitter_color1` with ball's color |
| `ChangeEmitterColor` | Randomly sets emitter to Green/Red/Yellow via `RandomRange` |
| `UpdateScore` | Increments and displays score |
| `ResetLevel` | Resets `levelInfo` and ball positions |
| `EndingScreen` | Red "YOU LOST!" on loss |
| `EndingScreenwin` | Green "YOU WON!" on level clear |
| `filestuff` / `filestuff2` | Score persistence to `playerscores.txt` |
| `IntToStr` | Integer → ASCII string conversion |

---

## Build & Run

### Prerequisites

- **Visual Studio 2022** with MASM support enabled
- **Irvine32 library** — [asmirvine.com](http://www.asmirvine.com/)
- `macros.inc` in the project directory or include path

### Steps

```
1. Open Visual Studio 2022
2. New Empty MASM Project (or add zuma.asm to existing)
3. Add Irvine32.lib to: Project Properties → Linker → Input → Additional Dependencies
4. Add Irvine32 folder to: Project Properties → C/C++ → Additional Include Directories
5. Ctrl+Shift+B to build
6. F5 to run
```

> **Score file path** — `filename db "C:\uniwork\coal\Project1\Project1\playerscores.txt"` is hardcoded. Change to `filename db "playerscores.txt", 0` or any valid path before building.

---

## Controls

| Key | Action |
|-----|--------|
| `↑ ↓ ← →` | Aim cannon (4 directions) |
| Diagonals | 8-directional aiming |
| `Space` | Fire colored projectile |
| `1` | New Game (main menu) |
| `2` | Exit |

---

## Team

<div align="center">

| | Name | Roll No. |
|--|------|----------|
| `>` | **Ruhan Kamran** | 23i-0062 |

**AL2002 — Computer Organization & Assembly Language · 2024 · FAST NUCES Islamabad**

</div>

---

<div align="center">
<sub>github.com/ruhank-dev</sub>
</div>
