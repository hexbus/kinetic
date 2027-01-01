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

While I was watching somebody play [OxyD Magnum](https://youtu.be/Y5vDmzpOvLc), I got to wondering how much of a game like that I could do on the TI. What if I used the F18A as a coprocessor and let it figure out where the marble was going to wind up?

I figured I’d try it with a couple of rooms. Well, I got a little carried away. There are 140 of them now, and the whole cartridge still fits in 256K!

<p align="center">
  <img src="Manuals/screens/title.png" width="47%" style="display:inline-block;width:36%;margin:0 6pt" alt="Kinetic title screen on the TI-99/4A">
  <img src="Manuals/screens/room-051.png" width="47%" style="display:inline-block;width:36%;margin:0 6pt" alt="Room 51, Turnstile, with a brass bar blocking the way">
</p>

## Want to try it?

[Make the 140-room cartridge](Start.txt) · [Player’s guide](Manuals/Player.pdf) · [Watch the ten Rift rooms in JS99’er](https://github.com/hexbus/kinetic/releases/download/v0.1.0/Kinetic-Rift.mp4)

Download this branch and run `py pack.py` on Windows or `python3 pack.py` on other systems. I’ve included the assembled objects so you can make **KINETIC8.bin** right away. Save any old copy first.

You’ll need a TI-99/4A with an F18A, or you can try it in JS99’er with the F18A turned on. Load it as a non-inverted bank-switched cartridge and select **KINETIC**. You don’t need the 32K expansion to play.

Use joystick 1 or **E, S, D and X**. Roll into a question mark and find its mate. Let go of the stick and you’ll see why I put the brakes on the fire button! **Space** works, too. **R** starts the room over and **M** takes you back to the menu.

Try the end of the brass bar in **Turnstile**, above. To get there from room 1, tap down five times at the title screen and press Fire.

<p align="center">
  <img src="Manuals/screens/linked.png" width="47%" style="display:inline-block;width:36%;margin:0 6pt" alt="Room 109, Manifold, with the pipe connected and the gate open">
  <img src="Manuals/screens/rift-118.png" width="47%" style="display:inline-block;width:36%;margin:0 6pt" alt="Room 118, Quartet, with four green marbles controlled by one joystick">
</p>

**Manifold and Quartet.** How do you get four marbles into four different pockets with one joystick? From room 1, press **F** once for the ten Bonus rooms or twice for the ten Rift rooms.

## What did I do with that extra 48K?

Remember going through the door in room 2 and finding the other half of the puzzle? I wanted to do a few more like that. Now there are six two-screen puzzles apiece in **Arcturus** and **Noelle**. That used up two 8K banks. I’ve still got 32K to play with!

<p align="center">
  <img src="Manuals/screens/room-121.png" width="47%" style="display:inline-block;width:36%;margin:0 6pt" alt="Star Ferry with the purple spiral leading to the other screen">
  <img src="Manuals/screens/light-wave.png" width="47%" style="display:inline-block;width:36%;margin:0 6pt" alt="The glass breaking up behind the marble in Lights Out">
</p>

From room 1, tap **F** three times for **Arcturus** or four times for **Noelle**. The purple spiral in **Star Ferry** takes you to the other screen. In **Night Shift**, try coming back through it and see what the flashlight remembers. If you want to try **Lights Out**, go one room to the right from there. Turn the sound up for that one!

## Can I assemble it on the TI?

That was the other thing I wanted to find out. I used TI’s Editor/Assembler in JS99’er to assemble all 29 modules, including the F18A code. The cartridge I made from those object files matched the cross-assembled version byte for byte.

I’ve included [the four TI disks](Disks), [my source guide](Manuals/Source.pdf) and [the build instructions](Start.txt).

I’ve run all 140 rooms in JS99’er. I still need to try this build on a real TI. If you give it a shot, I’d love to hear which cartridge hardware and F18A version you used.

**(c) 2026 GitHub.com/hexbus** · My [source](Source) and [disk images](Disks) are available under [CPAL 1.0](LICENSE.txt). See Exhibit B for the startup credit.
