<!--
SPDX-License-Identifier: CPAL-1.0
The contents of this file are subject to the Common Public Attribution
License Version 1.0 (the "License"); you may not use this file except in
compliance with the License. You may obtain a copy of the License at
https://opensource.org/license/CPAL-1.0. The License is based on the
Mozilla Public License Version 1.1 but Sections 14 and 15 have been added
to cover use of software over a computer network and provide for limited
attribution for the Original Developer. In addition, Exhibit A has been
modified to be consistent with Exhibit B.
Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License
for the specific language governing rights and limitations under the
License.
The Original Code is Kinetic for the TI-99/4A and F18A.
The Initial Developer of the Original Code is hexbus. All portions of the
code written by hexbus are Copyright (c) 2026 GitHub.com/hexbus. All Rights
Reserved.
-->

<div class="kicker">TI EDITOR/ASSEMBLER &nbsp; / &nbsp; v0.2.2</div>

# Kinetic source guide

**(c) 2026 GitHub.com/hexbus** &nbsp; · &nbsp; **CPAL-1.0** &nbsp; · &nbsp; TMS9900 and F18A

When I sit down at the TI to assemble a program, I expect to type in one filename. Well, I finally got Kinetic down to one. **MAIN** pulls in all 150 rooms, the graphics, the music and even the code that runs on the F18A.

## What do I type in?

Unzip **Kinetic-EA.zip**. I used TI’s Editor/Assembler, the 32K expansion and the Generic disk controller in JS99’er. The disks in **Disks** are 1,440 KiB each. Make two writable copies of **Work.dsk**. I use one for the object and the other for the cartridge.

| Drive | Option 2 · Assemble | Option 3 · Load and Run |
|---|---|---|
| DSK1 | Editor/Assembler Part A | The disk with OBJECT from DSK3 |
| DSK2 | Kinetic.dsk | Saver.dsk |
| DSK3 | First work disk | Second work disk |

Choose **2**. Assemble **DSK2.MAIN** to **DSK3.OBJECT**. Press Enter for the listing and type **R** for options. Give it a while. When you see **0000 ERRORS**, you’ve got the whole game in one E/A 3 object file. Now you get to decide where to finish it.

### I’m staying on the TI

Move the disks around as shown in the last column. Choose **3**. Enter **DSK2.SAVELARGE**, press Enter at the next filename prompt and type **SAVELG** for the program name.

| When SAVELG asks for | I enter |
|---|---|
| Input file | DSK1.OBJECT |
| Next file | Press Enter |
| New output | DSK3.KINETIC8 |
| Mode | A for automatic placement |
| 256K with copy | Y |

Wait for **SAVELARGE COMPLETE**. There’s your 256K cartridge in **DSK3.KINETIC8**. If you want the raw .bin from that disk, see **Start.txt** for the export command.

### I’m finishing on the computer

Save the disk with OBJECT as **MyBuild.dsk**. From the unzipped folder run `py pack.py MyBuild.dsk` or `py pack.py OBJECT` for a TIFILES transfer. On a Mac or Linux use `python3` in place of `py`. Save your old **KINETIC8.bin** first.

> **Just want to try the packer?** Run `py pack.py`. I left my assembled OBJECT on **Test/Assembled.dsk**. If you’ve changed the source, give the packer your own disk or it’ll happily build my game again!

<div class="next kicker">KINETIC &nbsp; / &nbsp; THE TWO PROCESSORS</div>

## How does TI’s assembler know about the F18A?

It doesn’t! I let the assembler do something it’s always been able to do. Give it a label in a `DATA` statement and it’ll put the address of that label in the object file. Here’s how I use that in **Gpu.asm**.

```asm
GCALL  EQU  >0CA0   F18A symbolic call
GRET   EQU  >0C00   F18A return
       DATA GCALL,PHYS
```

Look at the listing at `>253C`. You’ll see `>0CA0` followed by `>25F6`. That second word is the address of PHYS in **Motion.asm**. If I add a few instructions ahead of PHYS, the assembler fixes up the address for me. At the other end I use `DATA GRET`. The F18A executes those words after the TI copies them to video RAM.

## So which processor is rolling the marble?

1. In **Host.asm** the TMS9900 reads the keyboard and joystick through the CRU. When the GPU goes idle, I read the last event from status register 2.
2. I write the controls to `>1E80` in video RAM and start the GPU with register 56. **Gpu.asm** picks up after IDLE and increments TICKS.
3. **Motion.asm** works out the speed and direction. I have **Impact.asm** check for collisions twice per move. In **Greens.asm** the green marbles use the same steering and drag routines. Each keeps its own position and speed.
4. **Video.asm** redraws the room when it changes. **Sprites.asm** takes care of the marble and sparks. The GPU writes the event to `>B000` and waits for the TI.
5. Back on the TI, ASK and RANK decide what you’ll hear. PLAY sends the bytes to `>8400`. Event 72 starts tune 8. I didn’t want a tap against the wall cutting off the victory tune!

<div class="shots"><img width="48%" src="screens/gpu.png" alt="Debug strip showing GPU, X, Y and H"><img width="48%" src="screens/rift-118.png" alt="Quartet has four green marbles in separate lanes"></div>

**Try holding G.** I put the GPU count, X, Y and the hit count H on the bottom line in hex. In **Quartet** the count keeps going while the silver marble sits still. To follow the first green one, look at `>1F00` and `>1F02`. Allow eight bytes per marble.

<div class="next kicker">KINETIC &nbsp; / &nbsp; CARTRIDGE AND VIDEO MEMORY</div>

## How did 150 rooms fit in 256K?

I get 8K at a time at `>6000`. Each time I start another bank in **Main.asm** I use `AORG >6000` and `COPY "DSK2.HEADER"`. That gives me the same 64 bytes up front no matter which bank the TI wakes up in. I’ve got 8,128 bytes left in each one.

| Bank | What I put there | Where to look in Source |
|---|---|---|
| 00 | TI program, room directory, text and 14 PSG cues | Host, Levels, Sound and friends |
| 01–02, 06–15, 24–25 | Fourteen tile sets, palettes and sprites | Bank01, Bank02, Bank06–15, Bank24–25 |
| 03 | F18A program and 1,920 bytes of animation | Gpu through Debug, Anim, Greens, Reloc |
| 04–05 | Title, menu, room labels and ending | Bank04 and Bank05 |
| 16–23 | Rooms 1–120, fifteen per bank | Bank16 through Bank23 |
| 26–27 | Arcturus and Noelle, ten rooms apiece | Bank26 and Bank27 |
| 28–29 | Riker, six rooms and then four | Bank28 and Bank29 |
| 30–31 | Two more copies of bank 00 | SAVELG or pack.py adds these |

I number the banks in decimal. **BankMap.txt** (BANKMAP on the TI) lists every room, bank and address. It’s there for you to read. SAVELG gets everything it needs from **OBJECT**.

How do I keep the TI running when I switch banks? My routine at `>8380` in scratchpad switches banks, copies data to the VDP and puts bank 0 back.

I used 7,232 bytes apiece for Arcturus and Noelle. Each Riker room takes 512 + 352 + 352, or 1,216 bytes. That leaves two whole banks, or **16K**, to play with.

## Where did I put everything on the F18A?

| Address | Purpose |
|---|---|
| `>0000–>1DFF` | Three-plane patterns for tiles and sprites |
| `>1E00–>1FFF` | Sprite table, input, position, timers, puzzle state, green marbles and glass list |
| `>2000–>23FF` | Name table, status rows and per-tile attributes |
| `>2400–>37FF` | Low program region, 5,120 bytes |
| `>3800–>39FF` | Current board, instructions, coordinates and room flags |
| `>3A00–>3B5F` | Drawing plane including temporary beam paths |
| `>3B60–>3E1F` | Two spare boards of 352 bytes each |
| `>3E20–>3FFF` | High program region, 480 bytes available |
| `>4000–>47FF` | GPU RAM for animation frames and the private stack |

I put the glass list at `>1F20`. In the dark I have room for 24 entries before the light map at `>1F50`.

### Why am I loading two things at the same address?

Watch what happens at `>3800`. I put the animation frames there first. The GPU copies them into its own RAM and goes idle. Now I can load the board over the top of them. The TI also loads the upper part of the program at `>3E20` before it lets the GPU set up the room.

<div class="next kicker">KINETIC &nbsp; / &nbsp; BANK 03</div>

## How did I know to put ANIM at >7440?

I didn’t have to guess how big the program was going to be. I knew where I wanted the first animation frame to land. The TI copies one long block to the F18A, so the distance from the start of the block has to be the same on both ends.

| What’s going over | Cartridge | F18A video RAM |
|---|---|---|
| First byte of the GPU program | ROMLOW = `>6040` | GPULOW = `>2400` |
| First animation frame | ANMROM = `>7440` | BOARD = `>3800` |
| Distance from the start | `>1400` bytes | `>1400` bytes |

Here’s the part of **MAIN** that does the figuring. I’ve left out the individual COPY statements for the GPU routines. The dollar sign means “where am I now?” and **BOARD** is defined in **Gpu.asm**.

```asm
       AORG >6000
       COPY "DSK2.HEADER"
ROMLOW EQU  $
       AORG >2400
GPULOW EQU  $
*      The GPU routines go here.
LOWLEN EQU  BOARD-GPULOW
ANMROM EQU  ROMLOW+LOWLEN
       AORG ANMROM
       COPY "DSK2.ANIM"
GPUSIZ EQU  $-ROMLOW
```

Subtract `>2400` from `>3800` and you get `>1400`. Add that to `>6040` and there’s your **`>7440`**. Another game could put the frames somewhere else. SAVELG doesn’t have to know a thing about Kinetic.

### What does A AUTO do with that?

An origin outside the cartridge window tells SAVELG to append the code. The addresses in the code still point to where it runs. Back inside the window, `AORG ANMROM` puts the frames at the calculated address and SAVELG fills the gap with zeroes. The upper code follows the frames at `>7BC0`. The TI copies it separately to `>3E20`. MAIN figures both lengths, **GPUSIZ** and **HIGHSZ**, as it assembles.

### What happens if I add one more instruction?

I had 5,096 bytes of code in a 5,120-byte space. I added 24 bytes and it fit. I added one more word and SAVELG stopped before writing the cartridge.

```text
BANK 03 - DATA OVERLAP
CONFLICT AT >7440
EXCEEDS SPACE BY 2 BYTES
```

I’d find two bytes to save or move a routine up to the high section. I’ve got 36 bytes free up there. Moving ANIM alone would put the frames in the wrong place.

<div class="next kicker">KINETIC &nbsp; / &nbsp; ROOM WORKSHOP</div>

## Can I change a room with just the TI editor?

Let’s move the marble one square to the right in **Afterglass**, room 111. Watch the block below it.

<div class="shots"><img width="48%" src="screens/rift-111.png" alt="Afterglass with the marble on column 2"><img width="48%" src="screens/moved.png" alt="Edited Afterglass with the marble on column 3"></div>

1. Open **DSK2.BANK23** on a writable copy of **Kinetic.dsk**. On the computer it’s **Source/Bank23.asm**. Find the line below at `>6BE0` (line 206). Change only the first word from `>1400` to `>1C00`.
2. Save BANK23. Assemble **DSK2.MAIN** again and use either method on page 1 with your new OBJECT. If you edited the .asm file on the computer, use the **--source** command below.
3. Start the cartridge, tap **F** twice and press **Fire**. Before you move, hold **G**. You should see X = 0038 and Y = 0058. That’s 56 pixels over and 88 down.

```asm
       DATA >1400,>2C00,>0001,>0000,>0000,>0000,>0000,>0000
```

### How did I come up with those numbers?

I start counting at zero. Column 2 puts the marble 2 × 16 + 8 = 40 pixels over. At 128 units per pixel that’s `>1400`. Moving 16 pixels adds `>0800`. There’s your `>1C00`.

Start at `>6040`, skip five 512-byte rooms, then skip the 352-byte board and 64 bytes of text. You’re at `>6BE0`. Only one byte in the ROM changes, at file offset `>2EBE0`.

### What if I want to lay out a whole room?

For two screens, look at **Maps/arcturus.json**. I put **P** on the first map and **Q** on the second (`next`). For glass I’d start with **Maps/rift.json**. Keep the outside wall, one **@** for the marble and two of each core letter you use. Try **!** for glass, **~** for a pit and **U** for a bumper. Give each green marble **g** a lane and a pocket **o**. Use one gate **G** for the group. Add **X** if you want an exit.

### Can I assemble MAIN on my computer too?

Set **XAS99** to the full path of **xas99.py** from xdt99. For .asm edits run `py Build/build.py --source` from the unzipped folder. Look for **Build/Output/KINETIC8.bin**.

For map edits I leave off **--source**. That build uses Pillow and Node.js to regenerate the data. It’ll move the marble right back unless you move the **@** in the map too!

<div class="next kicker">KINETIC &nbsp; / &nbsp; THREE SCREENS</div>

## Where did I leave that question mark?

I wanted to be able to bump one on the first screen of **First Contact**, go through two spirals and find its mate on the third. I didn’t want to have to reload a map and figure out which coins you’d already picked up.

Look at **Maps/riker.json**. I put a **P** at column 14, row 5 of the first two boards and a **Q** at column 1, row 5 of the last two. From left to right I called the boards `map`, `next` and `last`. Here’s what happens in **Motion.asm** on the way over.

| What I did | Playing at `>3800` | Saved at `>3B60` | Saved at `>3CC0` |
|---|---|---|---|
| Loaded the room | First | Second | Third |
| Took the first spiral | Second | First | Third |
| Took the next one | Third | First | Second |

Follow **WARP** back the other way. **SIDE** at `>1EF8` holds 0, 352 or 704. I use the lower of the two offsets to pick the board to swap. **RELOC** fixes up the addresses of any open question marks that moved. The coin count and hammer stay put in video RAM.

### How much light do you want?

I use one byte per square at `>1F50–>1FFF`. Masks 1, 2 and 4 keep the three trails separate. With **fog** turned on, try setting **spotlight** to **square** or **cross** in a room with cracked floor **x**. The GPU reads 1 or 2 at **LAMP** and lights just nine squares or five. Leave **spotlight** out to keep a trail. A cracked square drops out as you leave it. It’s part of the board I swap, so it stays gone when you come back.

### Who’s listening to the joystick in room 150?

<div class="shots"><img width="48%" src="screens/incoming.png" alt="Eight directions received in All Good Things"><img width="48%" src="screens/final-150.png" alt="Riker finish screen after the last pair"></div>

The TI handles the signal in **Echo.asm** while the GPU waits. Look for **ORDER** to change the directions. **Radio.asm** has the messages. I kept the regular finish tune and added a little more music in **Coda.asm** for the last room.

### Where’s the source and what about cartridges?

I’ve included the Kinetic source under CPAL 1.0. See **LICENSE.txt**, including Exhibit B for the startup credit **(c) 2026 GitHub.com/hexbus**. If you plan to sell cartridges, I’d appreciate it if you’d [open an issue](https://github.com/hexbus/kinetic/issues/new) first. A GitHub handle is fine. It’s a courtesy, and the license stays the same.
