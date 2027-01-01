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

<div class="kicker">TI-99/4A &nbsp; / &nbsp; F18A &nbsp; / &nbsp; 150 ROOMS</div>

# Kinetic player’s guide

**(c) 2026 GitHub.com/hexbus** &nbsp; · &nbsp; **CPAL-1.0** &nbsp; · &nbsp; 256K cartridge

While I was watching somebody play OxyD Magnum, I got to wondering how much of that sort of game I could do on the TI with an F18A. I figured I’d try two rooms. Well, I got a little carried away!

<div class="shots"><img width="48%" src="screens/title.png" alt="Kinetic title screen with First Light selected"><img width="48%" src="screens/first-light.png" alt="First Light starts with the silver marble between four question marks"></div>

## How do I get started?

You’ll need an F18A. In JS99’er, enable it and load **KINETIC8.bin** as a non-inverted, bank-switched cartridge. Select **KINETIC** from the TI menu. You won’t need the 32K expansion to play.

| What I want to do | Keyboard | Joystick 1 |
|---|---|---|
| Back up or go ahead one room at the title | S or D | Left or right |
| Back up or go ahead ten rooms | E or X | Up or down |
| Start the room I’ve picked | Space | Fire |
| Roll the marble | E up, X down, S left, D right | Push the stick |
| Put on the brakes | Space | Fire |
| Restart the room / return to the title | R / M | Use the keyboard |
| Change sets / swap marbles / cycle pipes | F | Hold Fire to swap marbles |
| Show the GPU counter, X, Y and hits | Hold G | Use the keyboard |

## Let’s try First Light

1. See the question mark up near the top? Roll into it. That’s your first core. Tap Fire to slow down.
2. Bump the lower-right one. **PAIRS** changes to **1/2**. Mismatched cores cover up again.
3. Match the two on the left. You’ll hear a little tune and be on your way to room 2.

I’ve included my **CPAL-1.0** source in **Kinetic-EA.zip**. See **Manuals/LICENSE.txt** for the license and Exhibit B.

<div class="next kicker">KINETIC &nbsp; / &nbsp; ROOMS 2–20</div>

## Where did I put the other half of the pair?

Count the question marks in **Over the Sill**. There are only two on the first screen, and they don’t match. So how are you going to get two pairs out of that?

<div class="shots"><img width="48%" src="screens/sill.png" alt="Room 2, west side, with the blue door on the right"><img width="48%" src="screens/beyond.png" alt="The other half of room 2, with a return door on the left"></div>

Bump the upper-left block in the first picture. Go down around the end of the wall and roll through the blue door on the right. You’re still in room 2. The TI remembers which core you uncovered on the other screen.

Try the lower-right block in the second picture. Once you’ve made that match, bump the remaining block and come back through the door. I’ll let you take it from there.

### How do I get across a hole in the floor?

In **Updraft** I put a wing on each side of the gap. Line up with one and roll straight across. The wing wears off, so save the sightseeing for the other side. In **Thin Ice** the pieces fall away behind you. Wait a few seconds and they’ll come back.

By **Pontoon** you can make your own bridge. Get behind the wooden crate and push it into the gap. If the crate ends up against the wrong wall, **R** will put everything back where it started.

### I’ve matched everything. Why am I still here?

Look at the bottom line. In **Foundry**, for instance, you also have to push the box onto the ring. Once you’ve opened the gate and made all three pairs, roll into the green exit at the far right. Rooms without an exit finish on their own.

| Room | Something to try |
|---|---|
| 7 · Elastic | Stretch the tether far enough to reach the scissors. |
| 8 · Polarity | Bump the magnet. Now try rolling back toward it. |
| 9–10 · Mirrors | Approach a mirror from the side away from the beam. Tap it to turn the beam toward the receiver. |
| 11 · Transmission | You come out of a violet portal with the speed you had going in. Keep a thumb on Fire. |

### How do I get through that wall in Relay?

You don’t have to. Press **F** or hold **Fire** for about half a second. Now you’re running the other marble! Try the top left with one and the bottom right with the other. In **Spectrum**, cross your own color. In **Ink Run**, paint every dot. In **Night Watch**, park one on the ring before you switch. Tap Fire briefly to brake.

<div class="next kicker">KINETIC &nbsp; / &nbsp; ROOMS 21–100</div>

## What happens if I bump this?

I tried to give you a chance to play with each new gadget before you’d need two or three of them to get through a room. If you’d like to see what a particular one does, you can go right to it from the title screen.

<div class="shots"><img width="48%" src="screens/room-051.png" alt="The brass turnstile closes the passage in room 51"><img width="48%" src="screens/room-072.png" alt="A column of three lamps in room 72"></div>

### Try these two with the joystick

**Turnstile, room 51.** Starting at room 1, tap down five times at the title screen and press Fire. Try pushing on the middle of the brass bar. Now move up a square and bump the end of it. See how it swings around the center? Make sure there’s room for both ends to turn.

**Triplet, room 72.** Press **M** to get back to the menu. From 51 go ahead ten rooms twice and one more to the right. I put three lamps in a row. A tap changes the lamp you hit and the lamps immediately above, below, left and right. Which one would you hit to turn all three on at once?

### A few hints before you get stuck

| Rooms | What to watch for |
|---|---|
| 21–30 | Each lock costs you a coin. Check what’s on the far side before you spend your last one. |
| 31–40 | Pick up the hammer to break cracked bricks. A charge can reach cracked bricks diagonally, too. |
| 41–50 | Enter a one-way arrow from the tail. If you can’t get back, look for a way to reverse the arrows. |
| 51–60 | Watch where the ends of a bar will land. You may need to move another bar first. |
| 61–70 | Watch both sets of bars when you hit a switch. You may have just closed the opening you came through. |
| 71–80 | You can turn a light off just as easily as you turned it on. Try working in from the ends. |
| 81–90 | Explore a little at a time. Once you’ve seen part of a dark room, it stays visible. |
| 91–100 | Before you take a one-way passage, check for a coin, a hammer or a bridge you’ll need on the way back. |

> **Try this with the sound up.** Give an ordinary wall a light tap, back up and hit it with a good running start. I wanted you to be able to hear how hard you’d hit something. The TI’s sound chip also gives the different cores their own notes.

<div class="next kicker">KINETIC &nbsp; / &nbsp; BONUS AND RIFT</div>

## How do I get to the other 50 rooms?

I left the ending at room 100. From **First Light** on the title screen, tap **F** once for **Bonus** or twice for **Rift**, then press **Fire**. Each set has its own finish. If you’ve already picked a room, **F** takes you to the beginning of the next set and eventually back to room 1.

### Bonus · 101–110

The arrows in **Gradient** point downhill. Let go of the stick on one and see where you wind up. In **Dog Watch**, bump the boulder to the right. The wall stops it in line with the ring. Now get underneath it and give it another push. Your brake won’t stop a boulder once it’s rolling.

<div class="shots"><img width="48%" src="screens/bag.png" alt="Manifold with four pipe pieces in the inventory"><img width="48%" src="screens/linked.png" alt="The completed run of pipe and a green check mark"></div>

**How do I get the water turned on?** In the picture on the left I’ve picked up four pieces of pipe in **Manifold**. See the **>** beside the room name?

1. Roll over the gold pieces to pick them up. Tap **F** until the piece you want is next to the pointer.
2. Bump a plus sign to put it in. Back off and bump it again to turn it.
3. Wrong piece? Keep turning it. After the last position it goes back in your bag. Connect the pump to the tank and you’ll see the green check in the picture on the right.

### Rift · 111–120

**Didn’t the floor used to come back?** The blue glass in **Afterglass** cracks as soon as you roll onto it. The crack travels along the bridge even if you stop. In **Last Train**, save one bridge for the trip back. If you fall, the glass comes back. The purple bumpers in **Recoil** give you quite a kick.

**Why won’t my silver marble move?** Starting with **Cue Ball**, you have to sink the little green marbles first. One joystick moves all of them. Try going right in **Split**. The top one drops in its pocket and stays there. Now go left for the other one. By **Quartet** you’re steering four at once. Be ready to brake when you get control of the silver one again.

> **Coming back later?** Jot down the room number. You can pick it again at the title screen. To jump from room 1 to room 150, tap left once.

<div class="next kicker">KINETIC &nbsp; / &nbsp; ARCTURUS AND NOELLE</div>

## What did I do with the last 48K?

I used 16K for these two sets and 16K for Riker. I liked going back through that door in room 2, so I put six two-screen puzzles in each of these sets. **R** starts both sides over.

### Arcturus · 121–130

From **First Light**, tap **F** three times and hit Fire. You’ll start in **Star Ferry**.

<div class="shots challenge"><img width="48%" src="screens/room-121.png" alt="Star Ferry with a coin above the marble and a spiral on the right"><img width="48%" src="screens/room-128.png" alt="Bank Shot with two boulders and two rings"></div>

See that purple spiral on the right? Find the coin, open the lock and bump a question mark before you go through. The TI remembers the one you picked. In **Borrowed Time**, try taking something back with you.

**Bank Shot** had me thinking about how to stop the rocks. See the little brown block to the right of the top one? Knock the rock into it. Now get above the rock. I’ll let you figure out the rest.

### Noelle · 131–140

Tap **F** four times from room 1. If you’re already in Arcturus, once will do it.

<div class="shots challenge"><img width="48%" src="screens/room-131-east.png" alt="Part of the second screen uncovered in First Sight"><img width="48%" src="screens/light-wave.png" alt="A glass bridge breaking up behind the marble in Glass Heart"></div>

In **First Sight**, look around and come back through the spiral. See how much of the first screen you can still see?

Turn up the sound in **Glass Heart**. When you hear that first crack, you might want to let go of the brake!

In **Cold Feet** and **Trust Fall** the light follows you. By **Forever Yours** you can barely see the next square. You can stop on a cracked tile. Once you roll off, it’s gone. Save a way back!

<div class="next kicker">KINETIC &nbsp; / &nbsp; RIKER</div>

## How about one more screen?

Tap **F** five times from room 1 and hit **Fire**. You’re in **First Contact**, room 141. I put three screens in every one of the last ten rooms. Look in the lower right corner to see which one you’re on.

<div class="shots"><img width="48%" src="screens/room-141-page-3.png" alt="The third screen of First Contact with two pairs matched"><img width="48%" src="screens/room-145-page-2.png" alt="The second screen of 5 of 10 with a row of lights above the wall"></div>

**What’s that little face next to FIRST CONTACT?** That’s my attempt at drawing a coin in eight pixels! The 1 beside it means I’ve got one left. The blue hammer came from the second screen. Just bump the cracked wall with it. I let you keep the hammer.

### Where did I see the other one?

Try bumping a question mark on the first screen and taking the spiral on the right. Go all the way across the middle screen and take the next one. Your first pick is still open. If you guess wrong, go back through the spirals on the left and have another look.

**5 of 10** has five locks. I even gave you five coins. I counted them twice.

### Do I have to do all that in the dark?

You do in **Nagilum**. Take your time coming out of a spiral. You’re still rolling at the same speed you went in. I’d keep a thumb on the fire button.

### All Good Things...

If you’d like to skip ahead to room 150, tap **left once** from room 1 and hit **Fire**. Wait for the TI to finish playing the signal. When it asks you to repeat it, tap out the directions on joystick 1 or use **E, X, S and D**. Let the stick come back to center between taps, even if the next arrow points the same way.

Miss one? I’ll play it again. You can also hit **Fire** to hear it again. Once you’ve got it, you can fall in a hole or hit **R** without having to do it over. Going back to the title screen is another story.

> **Past, Present and Future.** Count how many trips you’ll have to make before you use up a bridge. And leave the sound turned up for the last pair. I saved a little something for the end.
