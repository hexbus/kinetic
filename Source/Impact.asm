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
* Advance one axis. Probe the leading edge on either side of the centre.
AXIS   MOV  @4(R8),R10
       JEQ  AXEND
       MOV  *R8,R4
       A    R10,R4
       MOV  R4,R5
       MOV  R10,R10
       JLT  GBACK
       AI   R5,768
       JMP  EDGES
GBACK   AI   R5,-768
EDGES  MOV  *R9,R6
       AI   R6,-560
       DATA GCALL,TEST
       CI   R7,16
       JHE  BUMP
       AI   R6,1120
       DATA GCALL,TEST
       CI   R7,16
       JHE  BUMP
       MOV  R4,*R8
       A    R10,@ROLL
AXEND  DATA GRET
TEST   MOV  R5,R1
       MOV  R6,R2
       CI   R8,PX
       JEQ  XY
       MOV  R6,R1
       MOV  R5,R2
XY     DATA GCALL,INDEX
       AI   R3,BOARD
       MOV  *R3,R7
       CI   R7,88
       JL   ISFIT
       CI   R7,93
       JNE  PASS
       DATA GRET
ISFIT  CI   R7,68
       JL   USUAL
       CI   R7,73
       JLE  PASS
       DATA GRET
USUAL  EQU  $
       CI   R7,48
       JL   BASIC
       JEQ  PASS
       CI   R7,50
       JEQ  PASS
       CI   R7,63
       JEQ  PASS
       CI   R7,67
       JEQ  PASS
       CI   R7,53
       JL   SOLID
       CI   R7,56
       JH   SOLID
* A one-way passage only admits the matching approach. Once inside
* a marble may leave in any direction, including a safe retreat.
       MOV  @PX,R1
       MOV  @PY,R2
       MOV  R3,R0
       DATA GCALL,INDEX
       AI   R3,BOARD
       MOV  R3,R1
       MOV  R0,R3
       C    R1,R3
       JEQ  PASS
       MOV  R7,R2
       AI   R2,-53
       SLA  R2,1
       S    R1,R0
       C    R0,@DIRS(R2)
       JEQ  PASS
       DATA GRET
BASIC  CI   R7,22
       JEQ  PASS
       CI   R7,43
       JL   SOLID
       CI   R7,45
       JL   PASS
       JEQ  SOLID
       MOV  R7,R0
       A    @WHICH,R0
       CI   R0,46
       JNE  SOLID
PASS   CLR  R7
SOLID  EQU  $
       DATA GRET
BUMP   MOV  R10,R0
       NEG  R0
       SRA  R0,1
       MOV  R0,@4(R8)
       C    R3,@LAST
       JNE  TOUCH
       LI   R0,10
       MOV  R0,@LOCK
       DATA GRET
TOUCH  MOV  R3,@LAST
       LI   R0,10
       MOV  R0,@LOCK
       INC  @HITS
       CI   R7,93
       JNE  SOFTER
       B    @SPRING
SOFTER EQU  $
       CI   R7,68
       JL   GSTOCK
       B    @ACTION
GSTOCK  EQU  $
       CI   R7,48
       JL   SIMPLE
       B    @DEVICE
SIMPLE CI   R7,45
       JNE  STRIKE
       B    @RAFT
STRIKE CI   R7,21
       JEQ  BOX
       CI   R7,24
       JL   WALL
       CI   R7,26
       JLE  STONE
       CI   R7,33
       JEQ  FLIP
       CI   R7,34
       JEQ  FLIP
       CI   R7,40
       JEQ  SHEAR
       CI   R7,41
       JNE  WALL
       LI   R0,42
       JMP  LATCH
SHEAR  CLR  R0
LATCH  MOV  R0,*R3
       DATA GCALL,UNLOCK
       JMP  CHANGE
WALL   ABS  R10
       CI   R10,56
       JL   GQUIET
       MOV  @EVENT,R0
       JNE  GQUIET
       MOV  @COOL,R0
       JNE  GQUIET
       LI   R0,14
       CI   R7,18
       JEQ  CLACK
       CI   R7,19
       JEQ  CLACK
       LI   R0,1
       CI   R10,135
       JL   CLACK
       INC  R0
CLACK  MOV  R0,@EVENT
       LI   R0,10
       MOV  R0,@COOL
GQUIET  DATA GRET
*
BOX    CI   R8,PX
       JNE  WALL
       MOV  R10,R10
       JLT  WALL
       MOV  @2(R3),R0
       CI   R0,4
       JEQ  SOCKET
       CI   R0,5
       JNE  WALL
       LI   R0,21
       MOV  R0,@2(R3)
       LI   R0,3
       MOV  R0,@EVENT
       JMP  SLID
SOCKET LI   R0,22
       MOV  R0,@2(R3)
       DATA GCALL,UNLOCK
SLID   LI   R0,5
       MOV  R0,*R3
       JMP  CHANGE
FLIP   MOV  @OPEN,R0
       JNE  WALL
       LI   R0,67
       S    R7,R0
       MOV  R0,*R3
       LI   R0,4
       MOV  R0,@EVENT
       JMP  CHANGE
STONE  MOV  @MISS,R0
       JNE  GQUIET
       AI   R7,3
       MOV  R7,*R3
       MOV  @FIRST,R1
       JNE  MATCH
       MOV  R3,@FIRST
       AI   R7,-27
       SLA  R7,1
       MOV  @VOICES(R7),@EVENT
       JMP  CHANGE
MATCH  EQU  $
       C    R7,*R1
       JEQ  PAIR
       MOV  R3,@SECOND
       LI   R0,30
       MOV  R0,@MISS
       LI   R0,6
       MOV  R0,@EVENT
       JMP  CHANGE
PAIR   AI   R7,3
       MOV  R7,*R1
       MOV  R7,*R3
       CLR  @FIRST
       INC  @PAIRS
       LI   R0,9
       MOV  R0,@EVENT
CHANGE SETO @REDRAW
BURST  LI   R0,16
       MOV  R0,@DUST
       MOV  @SAT,@ORIGIN
       DATA GRET
* Move a loose crate one cell along the impact axis. Deck shades
* are cosmetic. A crate in a pit becomes a permanent crossing.
RAFT   LI   R1,2
       CI   R8,PX
       JEQ  SIGN
       LI   R1,32
SIGN   MOV  R10,R10
       JGT  AHEAD
       NEG  R1
AHEAD  A    R3,R1
       MOV  *R1,R2
       CI   R2,3
       JEQ  SINK
       CI   R2,1
       JLE  PUSH
       CI   R2,8
       JL   STUCK
       CI   R2,10
       JH   STUCK
PUSH   LI   R0,45
       LI   R2,3
       JMP  MOVED
SINK   LI   R0,22
       LI   R2,7
MOVED  MOV  R0,*R1
       CLR  *R3
       MOV  R2,@EVENT
       JMP  CHANGE
STUCK  B    @WALL
VOICES DATA 5,10,11
UNLOCK SETO @OPEN
       MOV  @GATE,R1
       CLR  *R1
       LI   R0,7
       MOV  R0,@EVENT
       DATA GRET
