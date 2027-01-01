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
*
* Four moving glints and a pulse on the orange and teal palette banks.
SPRITE EQU  $
       MOV  @PX,R1
       SRL  R1,7
       AI   R1,-8
       MOV  @PY,R2
       SLA  R2,1
       ANDI R2,>FF00
       AI   R2,>F800
       SOC  R1,R2
       MOV  R2,@SAT
       MOV  @ROLL,R3
       SLA  R3,1
       ANDI R3,>1C00
       LI   R0,>C000
       MOV  R0,@SAT+4
       MOV  R0,@SAT+8
       MOV  @WINGS,R0
       CI   R0,2
       JNE  LONE
       MOV  @SLEEP,R0
       JNE  NOHALO
       MOV  @SAT,@SAT+8
       LI   R0,>380E
       MOV  R0,@SAT+10
NOHALO MOV  @PARKX,R1
       SRL  R1,7
       AI   R1,-8
       MOV  @PARKY,R2
       SLA  R2,1
       ANDI R2,>FF00
       AI   R2,>F800
       SOC  R1,R2
       MOV  R2,@SAT+4
       LI   R1,6
       LI   R2,8
       MOV  @WHICH,R0
       JEQ  GOLD
       LI   R1,8
       LI   R2,6
GOLD   MOV  R2,@SAT+6
       A    R1,R3
       JMP  BALL
LONE   ORI  R3,14
       MOV  @HOVER,R0
       JEQ  BALL
       CI   R0,32
       JH   SKY
       ANDI R0,4
       JEQ  BALL
SKY    AI   R3,-2
BALL   MOV  R3,@SAT+2
       MOV  @SLEEP,R0
       JEQ  FX
       LI   R2,>C000
       MOV  R2,@SAT
FX     MOV  @TICKS,R6
       SRL  R6,1
       ANDI R6,30
       MOV  @ORANGE(R6),@>503A
       MOV  @AQUA(R6),@>504A
       DATA GCALL,ANIMAT
       MOV  @DUST,R0
       JEQ  NODUST
       DEC  @DUST
       LI   R1,16
       S    R0,R1
       MOV  R1,R3
       SRL  R3,2
       SLA  R3,10
       AI   R3,>2006
       MOV  @WON,R0
       JEQ  SHARDS
       AI   R3,2
       SLA  R1,1
SHARDS EQU  $
       MOV  R1,R4
       SWPB R4
       MOV  @ORIGIN,R2
       MOV  R2,R5
       A    R1,R5
       MOV  R5,@SAT+12
       MOV  R3,@SAT+14
       MOV  R2,R5
       S    R1,R5
       MOV  R5,@SAT+16
       MOV  R3,@SAT+18
       MOV  R2,R5
       A    R4,R5
       MOV  R5,@SAT+20
       MOV  R3,@SAT+22
       S    R4,R2
       MOV  R2,@SAT+24
       MOV  R3,@SAT+26
       LI   R1,>D000
       MOV  R1,@SAT+28
       DATA GRET
NODUST MOV  @ANCHOR,R0
       JEQ  HIDE
       MOV  @OPEN,R0
       JNE  HIDE
       MOV  @SLEEP,R0
       JNE  HIDE
       MOV  @PX,R1
       MOV  @PY,R2
       MOV  @MAGX,R3
       MOV  @MAGY,R4
       S    R1,R3
       S    R2,R4
       SRA  R3,3
       SRA  R4,3
       LI   R5,SAT+12
       LI   R6,>3C0C
DOT    A    R3,R1
       A    R4,R2
       MOV  R1,R7
       SRL  R7,7
       AI   R7,-8
       MOV  R2,R8
       SLA  R8,1
       ANDI R8,>FF00
       AI   R8,>F800
       SOC  R7,R8
       MOV  R8,*R5+
       MOV  R6,*R5+
       CI   R5,SAT+40
       JL   DOT
       LI   R0,>D000
       MOV  R0,*R5
       DATA GRET
HIDE   LI   R0,>D000
       MOV  R0,@SAT+12
       DATA GRET
ORANGE DATA >F61,>F71,>F82,>F93,>FA4,>FC5,>FD6,>FE7
       DATA >FD6,>FC5,>FB4,>FA3,>F92,>F82,>F71,>F61
AQUA   DATA >5FF,>4EF,>3EF,>2DE,>1BD,>0AC,>09B,>08A
       DATA >09B,>0AC,>1BD,>2DE,>3EF,>4EF,>5FF,>7FF
* Animate one metatile every other tick. The tile generator shares
* shapes across all occurrences and across the two sets of palettes.
ANIMAT EQU  $
       MOV  @TICKS,R1
       ANDI R1,1
       JNE  SKIP
       MOV  @ANIMPT,R2
       MOV  @ANIMTO(R2),R3
       MOV  @ANIMS,R1
       AI   R1,IMAGES
       LI   R4,3
PLANE  LI   R5,16
WORDS  MOV  *R1+,*R3+
       DEC  R5
       JNE  WORDS
       AI   R3,>07E0
       DEC  R4
       JNE  PLANE
       INCT R2
       CI   R2,10
       JL   SAME
       CLR  R2
SAME   MOV  R2,@ANIMPT
       AI   R1,-IMAGES
       CI   R1,1920
       JL   NEXT
       CLR  R1
NEXT   MOV  R1,@ANIMS
SKIP   DATA GRET
ANIMPT EQU  >1EAC
ANIMS  EQU  >1EAE
ANIMTO DATA >0420,>0440,>0260,>0380,>03A0
* Hold G to view actual GPU state. Hex fields, no CPU-side counters.
DEBUG  MOV  @INPUT,R1
       ANDI R1,64
       JNE  DIAG
       MOV  @DBGON,R1
       JEQ  OFF
       CLR  @DBGON
       B    @HINTLN
OFF    DATA GRET
DBGON  EQU  >1EB0
DIAG   SETO @DBGON
       LI   R1,DBGTXT
       LI   R2,>22E0
       LI   R3,16
DTEXT  MOV  *R1+,*R2+
       DEC  R3
       JNE  DTEXT
       MOV  @TICKS,R1
       LI   R2,>22E4
       DATA GCALL,HEX
       MOV  @PX,R1
       SRL  R1,7
       LI   R2,>22EC
       DATA GCALL,HEX
       MOV  @PY,R1
       SRL  R1,7
       LI   R2,>22F4
       DATA GCALL,HEX
       MOV  @HITS,R1
       LI   R2,>22FC
HEX    LI   R3,4
DIG    SRC  R1,12
       MOV  R1,R4
       ANDI R4,15
       AI   R4,16
       CI   R4,26
       JL   NUM
       AI   R4,7
NUM    SWPB R4
       MOVB R4,*R2+
       DEC  R3
       JNE  DIG
       DATA GRET
