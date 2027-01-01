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

<div class="kicker">TI EDITOR/ASSEMBLER &nbsp; / &nbsp; 150-ROOM EDITION</div>

# Kinetic source guide

**(c) 2026 GitHub.com/hexbus** &nbsp; · &nbsp; **CPAL-1.0** &nbsp; · &nbsp; TMS9900 and F18A

I wanted to see how much of the work I could turn over to the F18A. Then I got to wondering about something else. Could I assemble the whole thing with the Editor/Assembler that TI sold for the 99/4A? The answer is yes, including the code that runs on the F18A!

## How do I make a cartridge?

If you’d just like to try it, I’ve already assembled all 31 object files for you. Unzip **Kinetic-EA.zip** into a working folder and run `py pack.py` there on Windows, or `python3 pack.py` on other systems. Save any previous copy of **KINETIC8.bin** first. That’s the name I use for the 256K non-inverted cartridge.

## What if I want to assemble it myself?

I used the 32K expansion and TI’s Editor/Assembler in JS99’er. Put Part A in **DSK1**, a writable disk in **DSK2** and **Kinetic-Source.dsk** in **DSK3**. The disks I’ve supplied are 360K images. Select **Assemble**.

| When the TI asks for | First time through | Then do the same for |
|---|---|---|
| Source file | DSK3.HOST | DSK3.GPU and DSK3.ANIM |
| Object file | DSK2.HOST | DSK2.GPU and DSK2.ANIM |
| Listing file | Leave blank | A listing is handy if you’re chasing a problem. |
| Options | R | Use register names and leave compression off. |

On the PC I called the files **Host.asm**, **Gpu.asm** and so on. On the TI I lopped off the .asm and used DISPLAY VARIABLE 80. I ran into one difference between the assemblers. TI wouldn’t let me put a `COPY` inside another `COPY`, so you’ll find all the includes in HOST and GPU.

### Do I have to do all 31 every time?

No. If you change room 111, for instance, swap in **Kinetic-Assets3.dsk** and assemble just **BANK23**. I put **BANK28** and **BANK29** on the Source disk. I’ll show you how on page 4. Export the object as raw **DIS/FIX 80**. Keep every space and leave off the transfer header and line breaks. Replace **Objects/BANK23.obj** and run the packer again.

I assembled all 31 with TI’s ASSM1 and ASSM2. The result matched my cross-assembled cartridge byte for byte. I’ve run all 150 rooms in JS99’er. I still need to try it on a physical TI.

**Source and license** &nbsp; I’ve included my source in **Kinetic-EA.zip** under the Common Public Attribution License 1.0. See **Manuals/LICENSE.txt**. Exhibit B requires prominent credit at startup for **(c) 2026 GitHub.com/hexbus**, including in Larger Works.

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

I put the same 64 bytes at the front of all 32 banks so I can start up in any one of them. That leaves me 8,128 bytes per bank.

| Bank | Contents | Source in the archive |
|---|---|---|
| 00 | TI program, level directory, text and 14 PSG cues | Source/Host.asm and its includes |
| 03 | Shared GPU program and 1,920 bytes of animation | Source/Gpu.asm and Source/Anim.asm |
| 04–05 | Title art, menu and room labels | Assets1 |
| 01–02, 06–15, 24–25 | Fourteen tile sets with palettes and sprite data | Assets1–3 |
| 16–23 | Fifteen room records per bank | Assets2 and Assets3 |
| 26–27 | Arcturus and Noelle, ten rooms apiece | Assets3 |
| 28–29 | Riker, six rooms in BANK28 and four in BANK29 | Source |
| 30–31 | Copies of bank 0 used for padding | Generated by pack.py |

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

> **If you change the GPU program**, keep the lower part below `>3800`. The upper part takes 444 bytes in this version. If you change its length, put the new byte count in HIGHSZ in **Levels.asm** and reassemble HOST.

<div class="next kicker">KINETIC &nbsp; / &nbsp; ROOM WORKSHOP</div>

## Can I change a room with just the TI editor?

Let’s move the marble one square to the right in **Afterglass**, room 111. Here’s what I started with on the left and what I got on the right. Compare the marble with the little square block below it.

<div class="shots"><img width="48%" src="screens/rift-111.png" alt="Afterglass with the marble on column 2"><img width="48%" src="screens/moved.png" alt="Edited Afterglass with the marble on column 3"></div>

1. Work on a copy of **Kinetic-Assets3.dsk**. Open BANK23 in the editor. On the PC it’s **Assets3/Bank23.asm**. Find the row below at `>6BE0`. Change just the first word from `>1400` to `>1C00`.
2. Assemble **DSK3.BANK23** with option R. Copy the object back as **Objects/BANK23.obj** and run the packer as I described on page 1.
3. Start the cartridge, tap **F** twice and press **Fire**. Before you move, hold **G**. You should see X = 0038 and Y = 0058. That’s 56 pixels over and 88 down.

```asm
       DATA >1400,>2C00,>0001,>0000,>0000,>0000,>0000,>0000
```

### How did I come up with those numbers?

I count the 16 columns and 11 rows starting at zero, including the border. The marble starts in column 2, so the center is 2 × 16 + 8, or 40 pixels over. I keep 128 units per pixel. That gives me 5,120, or `>1400`. Move over 16 pixels and add `>0800`. There’s your `>1C00`.

BANK23 starts at `>6040` and room 111 is the sixth room in it. Skip five 512-byte records to get to `>6A40`. Add 352 bytes for the board and 64 for the text and you’re at `>6BE0`. When I compared the two cartridge images, just one byte had changed, at file offset `>2EBE0`.

### What if I want to lay out a whole room?

For two screens, look at **Maps/arcturus.json**. I put **P** on the first map and **Q** on the second (`next`). For glass I’d start with **Maps/rift.json**. Keep the outside wall, one **@** for the marble and two of each core letter you use. Try **!** for glass, **~** for a pit and **U** for a bumper. Give each green marble **g** a lane and a pocket **o**. Use one gate **G** for the group. Add **X** if you want an exit.

In the ZIP, follow **Start.txt** and run `py Build/build.py` to turn your map into a cartridge. In my checkout I work in **tools/kinetic** and run `py build.py`, `py capacity.py` and `node verify.cjs --rift`. If you move a wall, you may have to change the joystick moves in **verify.cjs** too!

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
