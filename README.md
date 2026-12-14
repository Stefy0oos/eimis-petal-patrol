# Eimi's Petal Patrol

A Galaxian-style game written in 8086 assembly (MASM syntax) for the final exam of
Computer Architecture. It is based on the "8086 Assembly - Pong" series by Programming
Dimension: the same program structure, the same BIOS and DOS services, and the same way
of drawing, timing and reading the keyboard, turned into a different game.

Eimi is a little bee flying a watering ship over a pink meadow. BURRS, spiky seeds, come
down from the top and drop spikes on her. She shoots water drops at them, and every BURR
she breaks turns into a flower that falls and is planted on the grass.

All the code is in one file, `galaxian.asm`. It runs in CGA mode 04h (320x200, 4 colors)
and uses the PC speaker for sound.

## How to play without assembling

`GALAXIAN.EXE` is already in the repository.

1. Install DOSBox (tested with DOSBox 0.74-3).
2. Run `run.bat`, or open DOSBox and type:

```
mount c <folder of this repository>
c:
config -set cpu cycles=max
galaxian
```

`cycles=max` is needed because every pixel is drawn with a BIOS call (`INT 10h`), which
is slow at the default DOSBox speed.

## How to assemble

MASM 5.00 and LINK 3.60 are not included in this repository. Copy `MASM.EXE` and
`LINK.EXE` (the ones used in episode 02 of the tutorial) into this folder.

- `build.bat` opens DOSBox, runs `masm /a galaxian.asm;` and `link galaxian;`, saves
  their output in `BUILD.LOG` and prints it. It ends with `BUILD OK` or `BUILD FAILED`.
- `run.bat` opens `GALAXIAN.EXE` in DOSBox.

Both scripts look for DOSBox in `C:\Program Files (x86)` and `C:\Program Files`. If it
is somewhere else, set the `DOSBOX_EXE` environment variable to the full path of
`DOSBox.exe`.

To do it by hand inside DOSBox:

```
mount c <folder of this repository>
c:
masm /a galaxian.asm;
link galaxian;
galaxian
```

## Controls

| Screen | Key | Action |
| --- | --- | --- |
| Title | Space | Start a game |
| Game | A / D | Move Eimi left / right |
| Game | Space | Shoot a water drop |
| Game over | R | Play again |
| Game over | E | Back to the title |
| Any | ESC | Exit to DOS |

Letters work in upper and lower case.

## Rules

- 10 BURRS in 2 rows of 5 move sideways together. Each time the formation touches a
  side it bounces and goes down 6 pixels.
- Only one water drop can be in the air. A drop breaks one BURR.
- The BURR closest to Eimi (in X) drops a spike every 32 frames, one spike at a time.
- The game ends when a spike hits Eimi or a BURR reaches her line. There is one life.
- When all the BURRS are broken, a short melody plays and a new wave comes, 1 pixel
  per frame faster, up to 4.
- The score (`FLOWERS`, top left) has five digits and stops at 65535.

## Changes from the tutorial's Pong

| Pong (tutorial) | Eimi's Petal Patrol |
| --- | --- |
| Video mode 13h (256 colors) | CGA mode 04h (4 colors), bright palette 1 |
| A ball and two paddles drawn as squares | A bee, BURRS, drops, spikes and flowers drawn with several rectangles each, through one `DRAW_RECT` procedure |
| The whole screen is cleared every frame by setting the video mode again | Only the figures that move are painted black at their old position, so the screen does not flicker; the video mode is set only when a screen begins |
| Ball bounces on all borders | A formation of 10 enemies moves in X, bounces on the sides and goes down |
| Paddle collision (ep14) | The same rectangle test for drop against each BURR and spike against Eimi |
| Second paddle follows the ball (AI, ep22) | The BURR closest to Eimi is chosen to fire, with the same idea of comparing positions |
| One-digit score per player | Five-digit score, converted with `DIV` by 10 |
| Text menus | Title and game over screens drawn as scenes, with animation on the title |
| No sound | PC speaker beeps (drop, broken BURR, loss) and a 4-note melody between waves, through the PIT (ports 42h, 43h) and port 61h |

## Own mechanics

- **Charged shot.** The watering ship fills by one step each frame. After 24 frames
  (a bit more than a second) Eimi's antennas turn cyan. A drop fired while they are
  cyan is worth 20 points instead of 10. Firing empties the charge.
- **Flowers.** Each broken BURR leaves a flower that falls from its place and is
  planted on the grass. Flowers stay between waves. On the game over screen the
  planted flowers are shown in a row under Eimi.
- **Title scene.** Grass, flowers, three BURRS and Eimi floating up and down, with a
  blinking `PRESS SPACE`. The keyboard is checked without waiting, so the scene keeps
  moving.

## Known limitations

- The game speed follows the DOS clock (`INT 21h AH=2Ch`), which changes about 18
  times per second, so the game runs at about 18 frames per second.
- Drawing pixel by pixel with `INT 10h` is slow. On real hardware or at low DOSBox
  speed the game is slower than intended.
- One key is read per frame. Holding a key depends on the keyboard repeat rate.
- The flower table has room for 20 flowers. After that, BURRS still give points but no
  new flowers appear.
- The game stops while the wave melody and the loss sound play.
- Only tested in DOSBox.

## Credits

Program structure and techniques from the "8086 Assembly - Pong" series by Programming
Dimension (github.com/programmingdimension/8086-Assembly-Pong).
