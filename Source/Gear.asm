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
* Extended terrain uses logical IDs independent of the 48 metatile
* slots.
SURVEY MOV  @FOG,R0
       JEQ  SEEN1
       MOV  @PX,R1
       MOV  @PY,R2
       DATA GCALL,INDEX
       C    R3,@CENTRE
       JEQ  SEEN1
       MOV  R3,@CENTRE
       SETO @REDRAW
       MOV  R3,R1
       ANDI R1,30
       SRL  R1,1
       SRL  R3,5
       LI   R0,16
       S    R1,R0
       MOV  R0,@CX
       LI   R0,11
       S    R3,R0
       MOV  R0,@CY
SEEN1  DATA GRET
SYMTAB DATA 4,5,21,33,34,11,35,2
       DATA 36,37,38,39,40,41,42,43
       DATA 44,46,47,1
       DATA 11,35,2,36,4,5,21,33
       DATA 34,37,38,39,40,41,42,43
       DATA 44,45,46,47
       DATA 37,38,39,40,38,41,42,43
DEVICE CI   R7,49
       JNE  ROCK
       MOV  @WALLET,R0
       JEQ  KNOCK
       DEC  @WALLET
       JMP  GERASE
ROCK   CI   R7,51
       JNE  BLAST
       MOV  @MALLET,R0
       JEQ  KNOCK
GERASE  CLR  *R3
       LI   R0,7
       JMP  SIGNAL
KNOCK  B    @WALL
BLAST  CI   R7,52
       JNE  PIVOT
* A charge breaks only adjacent fractured walls, including diagonals.
       LI   R4,16
CRUSH  DECT R4
       MOV  @AROUND(R4),R1
       A    R3,R1
       MOV  *R1,R0
       CI   R0,51
       JNE  KEEP
       CLR  *R1
KEEP   MOV  R4,R4
       JNE  CRUSH
       CLR  *R3
       LI   R0,2
SIGNAL MOV  R0,@EVENT
       B    @CHANGE
AROUND DATA -34,-32,-30,-2,2,30,32,34
PIVOT  CI   R7,59
       JL   KNOCK
       CI   R7,60
       JH   LEVER
* A strike on the free end turns the entire beam a quarter-turn.
       LI   R4,2
       LI   R5,32
       LI   R6,57
       CI   R7,59
       JNE  VERT
       LI   R7,60
       JMP  HORIZ
VERT   EQU  $
       LI   R4,32
       LI   R5,2
       LI   R6,58
       LI   R7,59
HORIZ  MOV  R3,R1
       S    R4,R1
       C    *R1,R6
       JEQ  HUB
       A    R4,R3
       MOV  R3,R1
HUB    MOV  R1,R2
       MOV  R1,R3
       A    R5,R2
       S    R5,R3
       MOV  *R2,R0
       CI   R0,10
       JH   KNOCK
       MOV  *R3,R0
       CI   R0,10
       JH   KNOCK
       MOV  R7,*R2
       MOV  R7,*R3
       LI   R0,115
       S    R6,R0
       MOV  R0,*R1
       MOV  R1,R2
       S    R4,R1
       A    R4,R2
       CLR  *R1
       CLR  *R2
       LI   R0,4
       JMP  SIGNAL
LEVER  CI   R7,61
       JEQ  PHASE
       CI   R7,66
       JEQ  REV
       CI   R7,64
       JL   KNOCK
* A lamp flips itself and its four immediate neighbours.
       LI   R4,10
LIGHTS DECT R4
       MOV  @PLUS(R4),R1
       A    R3,R1
       MOV  *R1,R0
       CI   R0,64
       JL   UNLIT
       CI   R0,65
       JH   UNLIT
       LI   R0,129
       S    *R1,R0
       MOV  R0,*R1
UNLIT  MOV  R4,R4
       JNE  LIGHTS
       LI   R1,BOARD
FIND   MOV  *R1+,R0
       CI   R0,64
       JEQ  GCLICK
       CI   R1,HUD
       JL   FIND
       DATA GCALL,UNLOCK
       B    @CHANGE
PLUS   DATA 0,-2,2,-32,32
PHASE  LI   R4,62
       LI   R5,63
       JMP  GSCAN
REV    LI   R4,53
       LI   R5,56
GSCAN   LI   R1,BOARD
TOG    MOV  *R1,R0
       C    R0,R4
       JL   SKIPIT
       C    R0,R5
       JH   SKIPIT
       CI   R4,62
       JNE  GARROW
       LI   R0,125
       S    *R1,R0
       JMP  STORE
GARROW  AI   R0,-53
       LI   R2,2
       XOR  R2,R0
       AI   R0,53
STORE  MOV  R0,*R1
SKIPIT INCT R1
       CI   R1,HUD
       JL   TOG
GCLICK  LI   R0,4
       B    @SIGNAL
