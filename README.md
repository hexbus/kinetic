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

# Kinetic for the TI-99/4A

**You’ll need an F18A to play. No 32K memory expansion required.**

I was watching somebody play [OxyD Magnum](https://youtu.be/Y5vDmzpOvLc) and got to wondering how much of that sort of game I could do on the TI. What if I let the F18A figure out where the marble was going to wind up? I figured I’d try two rooms. Well, I got a little carried away. All **150 rooms** fit in a **256K cartridge**!

<p align="center">
  <img src="Manuals/screens/title.png" width="47%" style="display:inline-block;width:31%;margin:0 6pt" alt="Kinetic title screen on the TI-99/4A">
  <img src="Manuals/screens/room-051.png" width="47%" style="display:inline-block;width:31%;margin:0 6pt" alt="Room 51, Turnstile, with a brass bar blocking the way">
</p>

## Want to try it?

[Download KINETIC8.bin (v0.2.2, 150 rooms)](https://github.com/hexbus/kinetic/releases/download/v0.2.2/KINETIC8.bin) · [Player’s guide](Manuals/Player.pdf) · [Source, TI disks and manuals](https://github.com/hexbus/kinetic/releases/download/v0.2.2/Kinetic-EA.zip) · [Build instructions](Start.txt)

**Already playing v0.2.1?** You’re all set. I changed how I assemble the game in v0.2.2. The cartridge is identical, right down to the last byte.

Load **KINETIC8.bin** as a non-inverted, bank-switched cartridge. In JS99’er, turn on the F18A. Select **KINETIC** from the TI menu and tap **S** at room 1. You should see **150**. If you see **120**, grab the cartridge above.

Tap **D** to get back to room 1 and press **Fire** or **Space**. Use joystick 1 or **E, S, D and X** to bump a question mark and find its mate. Let go of the stick and you’ll see why I put the brakes on **Fire** and **Space**! **R** starts the room over.

## How do I get to the other sets?

Tap **F** on the title screen for the next set. After Riker you’re back at room 1. Press **Fire** or **Space** to start.

| Set | Rooms | First room | F taps from room 1 |
|---|---|---|---|
| Main game | 1–100 | First Light | 0 |
| Bonus | 101–110 | Gradient | 1 |
| Rift | 111–120 | Afterglass | 2 |
| Arcturus | 121–130 | Star Ferry | 3 |
| Noelle | 131–140 | First Sight | 4 |
| Riker | 141–150 | First Contact | 5 |

**Want to try the last room first?** Go left from room 1 to wrap around to 150.

| From room 1 | Keyboard | Joystick 1 |
|---|---|---|
| 130 · Fare Trade | S, E, E | Left, Up, Up |
| 140 · Forever Yours | S, E | Left, Up |
| 150 · All Good Things... | S | Left |

**S/D** (left/right) moves one room. **E/X** (up/down) moves ten. **M** takes you back to the title at your current room.

## What did I get myself into?

<p align="center">
  <img src="Manuals/screens/linked.png" width="47%" style="display:inline-block;width:31%;margin:0 6pt" alt="Room 109, Manifold, with the pipe connected and the gate open">
  <img src="Manuals/screens/rift-118.png" width="47%" style="display:inline-block;width:31%;margin:0 6pt" alt="Room 118, Quartet, with four green marbles controlled by one joystick">
</p>

In **Manifold** I’ve finally got the pipe connected. In **Quartet** I’ve got four marbles and one joystick. [Watch the ten Rift rooms in JS99’er](https://github.com/hexbus/kinetic/releases/download/v0.2.2/Kinetic-Rift.mp4).

<p align="center">
  <img src="Manuals/screens/room-121.png" width="47%" style="display:inline-block;width:31%;margin:0 6pt" alt="Star Ferry with the purple spiral leading to the other screen">
  <img src="Manuals/screens/light-wave.png" width="47%" style="display:inline-block;width:31%;margin:0 6pt" alt="The glass breaking up behind the marble in Glass Heart">
</p>

I put six two-screen puzzles apiece in **Arcturus** and **Noelle**. Go through the spiral in **First Sight** and come back. See what the flashlight remembers? Turn up the sound for **Glass Heart**.

<p align="center">
  <img src="Manuals/screens/room-141-page-3.png" width="47%" style="display:inline-block;width:31%;margin:0 6pt" alt="Screen three of First Contact with a coin and hammer in the inventory">
  <img src="Manuals/screens/room-145-page-2.png" width="47%" style="display:inline-block;width:31%;margin:0 6pt" alt="The lights in room 145, 5 of 10">
</p>

Every room in **Riker** has three screens. Bump a question mark in **First Contact** and see how far you have to go to find its mate. In **5 of 10** I gave you five coins for five locks. I’ll let you count the lights.

## Can I assemble it on the TI?

Yep! I wanted to type in **one filename** and let the TI do the rest. Take a look at [MAIN](Source/Main.asm). Those are good old TI `COPY` statements. Even the code that runs on the F18A goes through TI’s assembler.

Unzip **Kinetic-EA.zip** and follow [Start.txt](Start.txt) for the disk swaps. You’ll need **32K expansion RAM to assemble it** and room for an 847,280-byte object file. In Editor/Assembler option **2**, assemble **DSK2.MAIN** to **DSK3.OBJECT**. Leave the listing blank and use **R**. When you get `0000 ERRORS`, pick one way to finish.

* **On the TI** I use option **3** to load **DSK2.SAVELARGE** from the included [SAVER disk](Disks/Saver.dsk). Run **SAVELG**, choose **A** for automatic placement and answer **Y** for 256K with the bank copy.
* **On the computer** I save the disk with OBJECT as **MyBuild.dsk** and run `py pack.py MyBuild.dsk`. If you just want to try it, run `py pack.py` and it’ll use the copy I already assembled. On a Mac or Linux use `python3` in place of `py`.

I compared all 32 banks from [SAVELARGE](https://github.com/hexbus/savelarge) in JS99’er with the ones from the packer. They match. I’ve played Kinetic on my TI. I’ve tested the new assembly process in JS99’er so far.

[Source guide](Manuals/Source.pdf) · [Bank and room directory](BankMap.txt) · [TI disks](Disks) · [Room maps](Maps)

## Commercial cartridge sales

If you’re planning to make Kinetic cartridges for sale, I’d appreciate it if you’d [open an issue on GitHub](https://github.com/hexbus/kinetic/issues/new?title=Kinetic%20cartridge%20sales) first and let me know how to reach you. Issues are public, so a GitHub handle is fine. This is a courtesy request and doesn’t change the terms of CPAL 1.0.

**(c) 2026 GitHub.com/hexbus** · I’ve released Kinetic under [CPAL 1.0](LICENSE.txt). See Exhibit B for the startup credit.
