* SPDX-License-Identifier: CPAL-1.0
* The contents of this file are subject to the Common Public Attribution
* License Version 1.0 (the "License"); you may not use this file except in
* compliance with the License. You may obtain a copy of the License at
* https://opensource.org/license/CPAL-1.0. The License is based on the
* Mozilla Public License Version 1.1 but Sections 14 and 15 have been added
* to cover use of software over a computer network and provide for limited
* attribution for the Original Developer. In addition, Exhibit A has been
* modified to be consistent with Exhibit B.
* Software distributed under the License is distributed on an "AS IS" basis,
* WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License
* for the specific language governing rights and limitations under the
* License.
* The Original Code is Kinetic for the TI-99/4A and F18A.
* The Initial Developer of the Original Code is hexbus. All portions of the
* code written by hexbus are Copyright (c) 2026 GitHub.com/hexbus. All Rights
* Reserved.
*
* Transfer control once per F press or after 30 frames of braking.
* Parked positions persist independently, without residual velocity.
RELAY  MOV  @INPUT,R0
       ANDI R0,>0110
       JNE  PRESS
       CLR  @HELD
       DATA GRET
PRESS  MOV  @HELD,R1
       JLT  GDONE
       CI   R0,16
       JNE  TRADE
       INC  R1
       MOV  R1,@HELD
       CI   R1,30
       JL   GDONE
TRADE  SETO @HELD
       MOV  @PX,R1
       MOV  @PY,R2
       MOV  @PARKX,@PX
       MOV  @PARKY,@PY
       MOV  R1,@PARKX
       MOV  R2,@PARKY
       INV  @WHICH
       CLR  @VX
       CLR  @VY
       CLR  @LAST
       LI   R0,13
       MOV  R0,@EVENT
       DATA GCALL,INDEX
       AI   R3,BOARD
       C    R3,@PAD
       JNE  GDONE
       MOV  @OPEN,R0
       JNE  GDONE
       DATA GCALL,UNLOCK
       SETO @REDRAW
GDONE   DATA GRET
*
* Centre cell byte offset. R1=x R2=y. Board has 16 columns.
INDEX  MOV  R2,R3
       SRL  R3,6
       ANDI R3,>01E0
       SRL  R1,10
       ANDI R1,>001E
       A    R1,R3
       DATA GRET
*
PHYS   EQU  $
       MOV  @PX,R1
       MOV  @PY,R2
       DATA GCALL,INDEX
       MOV  @SCENE(R3),R4
       MOV  @VX,R5
       MOV  @VY,R6
       MOV  @INPUT,R7
       MOV  R7,R0
       ANDI R0,16
       JEQ  DRIVE
       SRA  R5,1
       SRA  R6,1
       JMP  DAMP
DRIVE  EQU  $
       DATA GCALL,SLOPE
       CI   R4,11
       JNE  WEST
       AI   R5,15
WEST   CI   R4,2
       JNE  FORCE
       AI   R5,-15
FORCE  MOV  @MAGX,R0
       JEQ  DIRECT
       S    @PX,R0
       MOV  @MAGY,R1
       S    @PY,R1
       MOV  @ANCHOR,R2
       JEQ  MAGNET
       MOV  @OPEN,R2
       JNE  DIRECT
       JMP  PULL
MAGNET MOV  R0,R2
       ABS  R2
       MOV  R1,R3
       ABS  R3
       A    R3,R2
       CI   R2,6800
       JH   DIRECT
* Reduce attraction near the centre.
       MOV  @OPEN,R2
       JEQ  PULL
       MOV  @LASER,R2
       JNE  PULL
       NEG  R0
       NEG  R1
PULL   SRA  R0,9
       SRA  R1,9
       A    R0,R5
       A    R1,R6
DIRECT DATA GCALL,STEER
DAMP   LI   R0,3
       CI   R4,6
       JNE  GNORM
       LI   R0,5
GNORM MOV  R5,R1
       DATA GCALL,LIMIT
       MOV  R1,@VX
       MOV  R6,R1
       DATA GCALL,LIMIT
       MOV  R1,@VY
       LI   R1,2
       MOV  R1,@STEPS
TWICE  LI   R8,PX
       LI   R9,PY
       DATA GCALL,AXIS
       LI   R8,PY
       LI   R9,PX
       DATA GCALL,AXIS
       DEC  @STEPS
       JNE  TWICE
       MOV  @PX,R1
       MOV  @PY,R2
       DATA GCALL,INDEX
       DATA GCALL,TREAD1
       DATA GCALL,FLOOR1
       MOV  @SCENE(R3),R0
       CI   R0,7
       JNE  CHECK
FINISH SETO @WON
       CLR  @INPUT
       CLR  @DBGON
       LI   R0,72
       MOV  R0,@EVENT
       LI   R0,120
       MOV  R0,@SLEEP
       DATA GCALL,BURST
       DATA GRET
CHECK  CI   R0,3
       JNE  RAYS
       MOV  @HOVER,R1
       JEQ  FALL
       DATA GRET
RAYS   CI   R0,12
       JEQ  HBEAM
       CI   R0,13
       JNE  SAFE
       MOV  @PX,R1
       JMP  BEAM
HBEAM  MOV  @PY,R1
BEAM   ANDI R1,>07FF
       AI   R1,-1024
       ABS  R1
       CI   R1,800
       JH   SAFE
FALL   LI   R0,60
       MOV  R0,@SLEEP
       LI   R0,12
       MOV  R0,@EVENT
       DATA GCALL,BURST
SAFE   DATA GRET
* Fire a burst over a new matched core every 16 ticks. Only the
* active page is visible. Finish has at least one matched core.
SALUTE MOV  @DUST,R1
       JNE  SHINE
       MOV  @SPARK,R1
       LI   R3,176
SEEK   INCT R1
       CI   R1,352
       JL   PROBE
       CLR  R1
PROBE  MOV  @BOARD(R1),R2
       CI   R2,30
       JL   MORE
       CI   R2,32
       JLE  FOUND
MORE   DEC  R3
       JNE  SEEK
SHINE  DATA GRET
FOUND  MOV  R1,@SPARK
       MOV  R1,R2
       ANDI R2,>001E
       SLA  R2,3
       ANDI R1,>01E0
       SLA  R1,7
       SOC  R2,R1
       MOV  R1,@ORIGIN
       LI   R1,16
       MOV  R1,@DUST
       DATA GRET
* Keep the last bridge square intact under a resting ball.
FLOOR1 EQU  $
       MOV  @HOVER,R0
       JEQ  ICE
       DEC  @HOVER
ICE    MOV  @THAW,R0
       JEQ  TREAD
       DEC  @THAW
       JNE  TREAD
       LI   R1,>39E0
       MOV  @BRIDGE,R2
       LI   R0,14
MEND   MOV  *R1+,R4
       MOV  R0,*R4
       DEC  R2
       JNE  MEND
       SETO @REDRAW
TREAD  MOV  R3,R1
       AI   R1,BOARD
       MOV  @ONICE,R2
       JEQ  FLOOR
       C    R1,R2
       JEQ  GROUND
       LI   R0,3
       MOV  R0,*R2
       CLR  @ONICE
       SETO @REDRAW
* No repair list means the hole remains until a room restart.
       MOV  @BRIDGE,R0
       JNE  REFILL
       LI   R0,2
       MOV  R0,@EVENT
       JMP  FLOOR
REFILL LI   R0,180
       MOV  R0,@THAW
       MOV  @EVENT,R0
       JNE  FLOOR
       LI   R0,1
       MOV  R0,@EVENT
FLOOR  MOV  @WINGS,R0
       CI   R0,2
       JNE  COMMON
       MOV  *R1,R0
       CI   R0,14
       JNE  GROUND
       LI   R0,43
       S    @WHICH,R0
       MOV  R0,*R1
       SETO @REDRAW
       LI   R0,1
       MOV  R0,@EVENT
       DEC  @GINK
       JNE  GROUND
       DATA GCALL,UNLOCK
       DATA GRET
COMMON MOV  *R1,R0
       CI   R0,72
       JL   NOITEM
       CI   R0,73
       JH   NOITEM
       DATA GCALL,TAKE
       JMP  PICKUP
NOITEM EQU  $
       CI   R0,67
       JNE  REGLR
       CLR  @FOG
       CLR  *R1
       SETO @REDRAW
       LI   R0,13
       MOV  R0,@EVENT
       DATA GRET
REGLR  CI   R0,48
       JEQ  EARN
       CI   R0,50
       JNE  NOTOOL
       SETO @MALLET
       JMP  PICKUP
EARN   INC  @WALLET
PICKUP CLR  *R1
       LI   R0,5
       MOV  R0,@EVENT
       SETO @REDRAW
       DATA GRET
NOTOOL CI   R0,15
       JEQ  WARP
       CLR  @LAND
       CI   R0,14
       JNE  WING
       MOV  R1,@ONICE
WING   CI   R0,4
       JNE  GROUND
       MOV  @WINGS,R0
       JEQ  GROUND
       MOV  @HOVER,R0
       CI   R0,119
       JEQ  FLOAT
       LI   R0,13
       MOV  R0,@EVENT
FLOAT  LI   R0,120
       MOV  R0,@HOVER
GROUND DATA GRET
* Portals preserve both velocity components. On crossing screens the
* active board trades places with its neighbour in the chosen slot.
WARP   MOV  @LAND,R0
       JNE  GROUND
       SETO @LAND
       MOV  R3,R4
       MOV  @PORTAL,R1
       MOV  @PORTAL+2,R2
       DATA GCALL,INDEX
       LI   R1,PORTAL
       C    R3,R4
       JNE  DEST
       AI   R1,4
DEST   MOV  *R1+,@PX
       MOV  *R1,@PY
       MOV  @GPAGES,R0
       JEQ  ARRIVE
* At the middle board, slot zero holds the west screen and slot
* one holds the east. Use the lower screen number for either trip.
       MOV  @SIDE,R6
       MOV  @FOG,R0
       LI   R7,>0100
       CI   R1,PORTAL+2
       JEQ  WESTWD
       MOV  R6,R1
       AI   R1,352
       SLA  R0,1
       JMP  SWSIDE
WESTWD AI   R6,-352
       MOV  R6,R1
       SRL  R0,1
       NEG  R7
SWSIDE MOV  R1,@SIDE
       MOV  R0,@FOG
       CLR  @CENTRE
       MOV  @GPAGES,R0
       CI   R0,3
       JNE  SLOTSW
       A    R7,@HINT+28
SLOTSW AI   R6,STASH
       MOV  R6,R2
       LI   R1,BOARD
       LI   R4,176
SWAP   MOV  *R1,R0
       MOV  *R2,*R1+
       MOV  R0,*R2+
       DEC  R4
       JNE  SWAP
       DATA GCALL,RELOC
ARRIVE LI   R0,13
       MOV  R0,@EVENT
       SETO @REDRAW
       DATA GCALL,BURST
       MOV  R4,R3
       DATA GRET
* Joystick acceleration shared by silver and green marbles.
STEER  EQU  $
       MOV  R7,R0
       ANDI R0,1
       JEQ  GRIGHT
       AI   R5,-24
GRIGHT  MOV  R7,R0
       ANDI R0,2
       JEQ  NORTH
       AI   R5,24
NORTH  MOV  R7,R0
       ANDI R0,4
       JEQ  SOUTH
       AI   R6,-24
SOUTH  ANDI R7,8
       JEQ  GOTDIR
       AI   R6,24
GOTDIR DATA GRET
* Drag symmetric around zero.
LIMIT  MOV  R1,R2
       ABS  R2
       CI   R2,4
       JH   COAST
       CLR  R1
       DATA GRET
COAST  DEC  R2
       SRL  R2,0
       INC  R2
       MOV  R1,R1
       JLT  NEGVEL
       S    R2,R1
       CI   R1,154
       JLE  FINE
       LI   R1,154
FINE   DATA GRET
NEGVEL A    R2,R1
       CI   R1,-154
       JGT  FINE
       LI   R1,-154
       DATA GRET
*
