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
* Build a transient collision and drawing plane. Beam traces never
* destroy
* the underlying map. Rotate / and backslash by directional lookup.
PAINT  CLR  @REDRAW
       MOV  @OPEN,R0
       JEQ  FRESH
       MOV  @PAIRS,R1
       C    R1,@NEED
       JNE  FRESH
       MOV  @EXIT,R2
       JNE  GOAL
       DATA GCALL,FINISH
       JMP  FRESH
GOAL   LI   R0,7
       MOV  R0,*R2
FRESH  LI   R1,BOARD
       LI   R2,SCENE
       LI   R3,176
CLONE  MOV  *R1+,*R2+
       DEC  R3
       JNE  CLONE
       MOV  @LASER,R1
       JEQ  DRAW
       MOV  @OPEN,R0
       JNE  DRAW
       AI   R1,SCENE-BOARD
       CLR  R2
       LI   R7,176
RAY    DEC  R7
       JEQ  DRAW
       A    @DIRS(R2),R1
       MOV  *R1,R3
       CI   R3,33
       JEQ  SLASH
       CI   R3,34
       JEQ  OTHER
       CI   R3,36
       JEQ  LIT
       CI   R3,16
       JHE  DRAW
       MOV  @BEAMS(R2),*R1
       JMP  RAY
SLASH  MOV  @TURNA(R2),R2
       JMP  RAY
OTHER  MOV  @TURNB(R2),R2
       JMP  RAY
LIT    LI   R0,37
       MOV  R0,@BOARD-SCENE(R1)
       DATA GCALL,UNLOCK
       DATA GCALL,BURST
       JMP  PAINT
DIRS   DATA 2,32,-2,-32
BEAMS  DATA 12,13,12,13
TURNA  DATA 6,4,2,0
TURNB  DATA 2,0,6,4
*
* Four sequential 8x8 names per metatile. Write pairs in a single MOV.
DRAW   LI   R8,LIGHT
       LI   R1,SCENE
       LI   R2,>2000
       LI   R4,11
LINE   LI   R5,16
TILE   MOV  *R1+,R3
       MOV  @FOG,R0
       JEQ  SEEN
       MOV  @LAMP,R7
       JNE  NARROW
       MOVB *R8,R6
       COC  R0,R6
       JEQ  SEEN
       MOV  R4,R0
       S    @CY,R0
       ABS  R0
       CI   R0,2
       JH   DARK
       MOV  R5,R0
       S    @CX,R0
       ABS  R0
       CI   R0,2
       JH   DARK
       SOCB @FOG,*R8
       JMP  SEEN
* Leave the green lanes lit until play returns to the silver ball.
* Use distance from its current square. Never set a visited bit.
NARROW MOV  @REMAIN,R0
       JNE  SEEN
       MOV  @WON,R0
       JNE  SEEN
       MOV  R4,R6
       S    @CY,R6
       ABS  R6
       CI   R6,1
       JH   DARK
       MOV  R5,R0
       S    @CX,R0
       ABS  R0
       CI   R7,2
       JNE  SQUARE
       A    R6,R0
SQUARE CI   R0,1
       JLE  SEEN
DARK   CLR  *R2
       CLR  @32(R2)
       JMP  ADVANC
SEEN   EQU  $
       CI   R3,4
       JNE  DOOR
       MOV  @WINGS,R0
       CI   R0,1
       JNE  MAP
       LI   R3,43
DOOR   CI   R3,15
       JNE  MAP
* Only the original door artwork uses tile 44. Keep the spiral
* for the other banks where that slot holds a lamp.
       MOV  @PAGES,R0
       CI   R0,1
       JNE  MAP
       LI   R3,44
MAP    CI   R3,48
       JL   RAW
       AI   R3,-48
       SLA  R3,1
       MOV  @SYMTAB(R3),R3
RAW    SLA  R3,2
       AI   R3,64
       MOV  R3,R0
       SWPB R0
       A    R3,R0
       INC  R0
       MOV  R0,*R2
       AI   R0,>0202
       MOV  R0,@32(R2)
ADVANC INC  R8
       INCT R2
       DEC  R5
       JNE  TILE
       AI   R2,32
       DEC  R4
       JNE  LINE
       MOV  @PAIRS,R0
       AI   R0,16
       SWPB R0
       MOVB R0,@>22DC
       DATA GCALL,POCKET
       MOV  @WALLET,R0
       JNE  NEWHUD
       MOV  @MALLET,R0
       JNE  NEWHUD
       MOV  @EQUIPS,R0
       JEQ  HINTLN
NEWHUD SETO @EQUIPS
       MOV  @WALLET,R0
       JNE  BALANC
       MOVB R0,@>22D2
       JMP  NOCOIN
BALANC EQU  $
       AI   R0,16
       SWPB R0
       LI   R1,>0400
       MOVB R1,@>22D2
NOCOIN MOVB R0,@>22D3
       MOV  @MALLET,R0
       JEQ  NOHAM
       LI   R0,>0600
NOHAM  MOVB R0,@>22D4
HINTLN LI   R1,HINT
       MOV  @GATE,R0
       JEQ  MSG
       MOV  @OPEN,R0
       JEQ  MSG
       LI   R1,HUD+32
       MOV  @PAIRS,R0
       C    R0,@NEED
       JNE  MSG
       LI   R1,READY
MSG    LI   R2,>22E0
       LI   R3,16
WRITE  MOV  *R1+,*R2+
       DEC  R3
       JNE  WRITE
       DATA GRET
