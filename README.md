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

I figured I’d try it with a couple of rooms. Well, I got a little carried away. There are 120 of them now, and the whole cartridge still fits in 256K!

<p align="center">
  <img src="Manuals/screens/title.png" width="47%" style="display:inline-block" alt="Kinetic title screen on the TI-99/4A">
  <img src="Manuals/screens/room-051.png" width="47%" style="display:inline-block" alt="Room 51, Turnstile, with a brass bar blocking the way">
</p>

## Want to try it?

[Download KINETIC8.bin](https://github.com/hexbus/kinetic/releases/download/v0.1.0/KINETIC8.bin) · [Player’s guide](Manuals/Player.pdf) · [Watch the last ten rooms in JS99’er](https://github.com/hexbus/kinetic/releases/download/v0.1.0/Kinetic-Rift.mp4)

You’ll need a TI-99/4A with an F18A, or you can try it in JS99’er with the F18A turned on. Load it as a non-inverted bank-switched cartridge and select **KINETIC**. You don’t need the 32K expansion to play.

Use joystick 1 or **E, S, D and X**. Roll into a question mark and find its mate. Let go of the stick and you’ll see why I put the brakes on the fire button! **Space** works, too. **R** starts the room over and **M** takes you back to the menu.

Try the end of the brass bar in **Turnstile**, above. To get there from room 1, tap down five times at the title screen and press Fire.

<p align="center">
  <img src="Manuals/screens/linked.png" width="47%" style="display:inline-block" alt="Room 109, Manifold, with the pipe connected and the gate open">
  <img src="Manuals/screens/rift-118.png" width="47%" style="display:inline-block" alt="Room 118, Quartet, with four green marbles controlled by one joystick">
</p>

**Manifold and Quartet.** How do you get four marbles into four different pockets with one joystick? From room 1, press **F** once for the ten Bonus rooms or twice for the ten Rift rooms.

## Can I assemble it on the TI?

That was the other thing I wanted to find out. I used TI’s Editor/Assembler in JS99’er to assemble all 27 modules, including the F18A code. The cartridge I made from those object files matched the cross-assembled version byte for byte.

I’ve included [the four TI disks](Disks), [my source guide](Manuals/Source.pdf) and [the build instructions](Start.txt). To pack the supplied objects, run `py pack.py` on Windows or `python3 pack.py` on other systems.

I’ve run all 120 rooms in JS99’er. I still need to try this build on a real TI. If you give it a shot, I’d love to hear which cartridge hardware and F18A version you used.

**(c) 2026 GitHub.com/hexbus** · My [source and disk images](https://github.com/hexbus/kinetic/releases/download/v0.1.0/Kinetic-EA.zip) are available under [CPAL 1.0](LICENSE.txt). See Exhibit B for the startup credit.
