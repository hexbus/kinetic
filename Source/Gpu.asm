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
* Kinetic - one F18A engine for every room.
* Assemble DSK3.GPU with option R. See Host for the TMS9900 side.
* E/A emits these words for instructions executed only by the GPU.
GCALL  EQU  >0CA0   F18A call with a symbolic address word
GRET   EQU  >0C00   F18A return
* DATA GCALL,PHYS is CALL @PHYS. DATA GRET returns to the caller.
* R15 is the private F18A stack in GRAM.
*
* VRAM map
* >0000..>1DFF  tile and sprite patterns
* >1E00..>1FFF  sprites, game state, green marbles, glass list
* >2000..>23FF  screen and tile attributes
* >2400..>37FF  shared GPU program, low part
* >3800..>39FF  board and room parameters
* >3A00..>3B5F  visible tiles and beam traces
* >3B60..>3E1F  two inactive screens, 352 bytes each
* >3E20..>3FFF  shared GPU program, high part
* >4000..>47FF  GPU RAM, animation frames then stack
*
* One VR56 wake = one control packet. Only the host writes INPUT.
* Position units 1/128 pixel. Velocities are per half frame.
INPUT  EQU  >1E80
TICKS  EQU  >1E82
PX     EQU  >1E84
PY     EQU  >1E86
VX     EQU  >1E88
VY     EQU  >1E8A
EVENT  EQU  >1E8C
PAIRS  EQU  >1E8E
FIRST  EQU  >1E90
SECOND EQU  >1E92
MISS   EQU  >1E94
OPEN   EQU  >1E96
LAST   EQU  >1E98
LOCK   EQU  >1E9A
SLEEP  EQU  >1E9C
DUST   EQU  >1E9E
ORIGIN EQU  >1EA0
REDRAW EQU  >1EA2
STEPS  EQU  >1EA4
ROLL   EQU  >1EA6
COOL   EQU  >1EA8
HITS   EQU  >1EAA
HOVER  EQU  >1EB2
ONICE  EQU  >1EB4
THAW   EQU  >1EB6
LAND   EQU  >1EB8
PORTAL EQU  >39B0
ANCHOR EQU  >39B8
PAGES  EQU  >39BA
BRIDGE EQU  >39BC
WINGS  EQU  >39BE
WON    EQU  >1EBA
SPARK  EQU  >1EBC
WHICH  EQU  >1EBE
HELD   EQU  >1EC0
PARKX  EQU  >39E0
PARKY  EQU  >39E2
INK    EQU  >39E8
PAD    EQU  >39EA
* One bit per screen in each byte of the 176-byte light map.
LIGHT  EQU  >1F50
* Zero remembers the trail. 1 lights nine tiles, 2 lights five.
LAMP   EQU  >1EF6
SIDE   EQU  >1EF8   Active screen offset 0, 352 or 704
STASH  EQU  >3B60   Left and right swap slots
FOG    EQU  >1EC8
CENTRE EQU  >1ECA
CX     EQU  >1ECC
CY     EQU  >1ECE
EQUIPS EQU  >1EC6
WALLET EQU  >1EC2
MALLET EQU  >1EC4
SAT    EQU  >1E00
BOARD  EQU  >3800
HUD    EQU  >3960
SPAWN  EQU  >39A0
NEED   EQU  >39A4
GATE   EQU  >39A6
EXIT   EQU  >39A8
LASER  EQU  >39AA
MAGX   EQU  >39AC
MAGY   EQU  >39AE
HINT   EQU  >39C0
SCENE  EQU  >3A00
       AORG >2400
IMAGES EQU  >4000
* Keep animated patterns below the GPU stack. Host waits for this IDLE
* before copying room data over the tail of the staging buffer.
BOOT   LI   R1,BOARD
       LI   R2,IMAGES
       LI   R3,960
STAGE  MOV  *R1+,*R2+
       DEC  R3
       JNE  STAGE
       IDLE
       LI   R15,>47F0
       LI   R1,INPUT
       LI   R2,64
ZERO   CLR  *R1+
       DEC  R2
       JNE  ZERO
       MOV  @>39FE,R0
       CI   R0,>4C54
       JNE  VISIBL
       MOV  @>39FC,@LAMP
       LI   R0,>0100
       MOV  R0,@FOG
       LI   R2,LIGHT
       LI   R1,88
UNSEEN CLR  *R2+
       DEC  R1
       JNE  UNSEEN
VISIBL MOV  @GATE,R0
       JNE  GATED
       SETO @OPEN
GATED  EQU  $
       DATA GCALL,MAPINI
       DATA GCALL,RESET
       LI   R0,>D000
       MOV  R0,@SAT+12
       LI   R0,HUD
       LI   R1,>22C0
       LI   R2,32
HEADER MOV  *R0+,*R1+
       DEC  R2
       JNE  HEADER
       DATA GCALL,SURVEY
       DATA GCALL,PAINT
       DATA GCALL,SPRITE
       DATA GCALL,GREENS
       CLR  R0
       MOVB R0,@>B000
WAIT   IDLE
       INC  @TICKS
       CLR  @EVENT
       MOV  @COOL,R0
       JEQ  NOCOOL
       DEC  @COOL
NOCOOL MOV  @LOCK,R0
       JEQ  NOLK
       DEC  @LOCK
       JNE  NOLK
       CLR  @LAST
NOLK   MOV  @MISS,R0
       JEQ  NOMISS
       DEC  @MISS
       JNE  NOMISS
       MOV  @FIRST,R1
       MOV  @SECOND,R2
       LI   R0,3
       S    R0,*R1
       S    R0,*R2
       CLR  @FIRST
       CLR  @SECOND
       SETO @REDRAW
NOMISS MOV  @WON,R0
       JEQ  MORTAL
       DATA GCALL,SALUTE
       JMP  TAIL
MORTAL MOV  @SLEEP,R0
       JEQ  LIVE
       DEC  @SLEEP
       JNE  TAIL
* A lost crossing requires both original boards, including inventory.
       MOV  @LAMP,R0
       JEQ  PATCH
       LI   R0,73
       MOV  R0,@EVENT
       JMP  TAIL
PATCH  DATA GCALL,REPAIR
       DATA GCALL,RESET
       DATA GCALL,SURVEY
       MOV  @REDRAW,R0
       JEQ  TAIL
       DATA GCALL,PAINT
       JMP  TAIL
LIVE   MOV  @WINGS,R0
       CI   R0,2
       JNE  SOLO
       DATA GCALL,RELAY
SOLO   EQU  $
       DATA GCALL,ROLLS
       MOV  @REMAIN,R0
       JEQ  SILVER
       DATA GCALL,SWARM
       JMP  RENDER
SILVER DATA GCALL,SPREAD
       DATA GCALL,PHYS
RENDER EQU  $
       DATA GCALL,SURVEY
       MOV  @REDRAW,R0
       JEQ  TAIL
       DATA GCALL,PAINT
TAIL   DATA GCALL,SPRITE
       DATA GCALL,GREENS
       DATA GCALL,DEBUG
       MOV  @EVENT,R0
       SWPB R0
       MOVB R0,@>B000
       JMP  WAIT
*
       COPY "DSK3.MOTION"
       COPY "DSK3.IMPACT"
       COPY "DSK3.VIDEO"
READY  EQU  $
       COPY "DSK3.READY"
       COPY "DSK3.SPRITES"
       COPY "DSK3.GEAR"
       COPY "DSK3.GLASS"
       COPY "DSK3.BONUS"
DBGTXT EQU  $
       COPY "DSK3.DEBUG"
* Second code region follows both inactive screens.
       AORG >3E20
       COPY "DSK3.GREENS"
* R6 is the start of the slot we just swapped. R2 is its end.
* Ignore a remembered core on the untouched third board.
RELOC  MOV  R6,R7
       AI   R7,-BOARD
       LI   R1,FIRST
FIXPTR MOV  *R1,R0
       JEQ  EMPTY
       CI   R0,HUD
       JL   HIDEPT
       C    R0,R6
       JL   EMPTY
       C    R0,R2
       JHE  EMPTY
       S    R7,R0
       JMP  EMPTY
HIDEPT A    R7,R0
EMPTY  MOV  R0,*R1+
       CI   R1,MISS
       JL   FIXPTR
       DATA GRET
*
RESET  CLR  @HOVER
       CLR  @LAND
       MOV  @WHICH,R0
       JEQ  HOME
       MOV  @PARKX+4,@PX
       MOV  @PARKY+4,@PY
       JMP  STOP
HOME   MOV  @SPAWN,@PX
       MOV  @SPAWN+2,@PY
STOP   EQU  $
       CLR  @VX
       CLR  @VY
       CLR  @LAST
       CLR  @LOCK
       DATA GRET
*
       END
