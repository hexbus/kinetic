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
* Walk the map once. No level numbers in the engine. Build the list
* of breakable panels and count all the things that hold a gate shut.
* Room symbols and logical tile numbers for Rift
* ! glass 88, cracking 89-91, spreading 92, U bumper 93
* o pocket 94, filled 95, g green marble spawn 96
* G gate, X exit, @ silver ball, ~ pit, a/b/c matching cores
* Each green marble needs a pocket and its own walled lane.
* Scan once at startup. R5 reads the board. R6 and R7 build lists.
PANELS EQU  >1F20
ENDLST EQU  >1EEE
WAVE   EQU  >1EF0
MAPINI EQU  $
       LI   R5,BOARD
       LI   R6,PANELS
       LI   R7,ORBS
MAPROW MOV  *R5,R0
       CI   R0,88
       JNE  NONICE
       MOV  R5,*R6+
       JMP  ONWARD
NONICE CI   R0,96
       JNE  CHECKP
       MOV  R5,R1
       AI   R1,-BOARD
       MOV  R1,R2
       ANDI R1,30
       SLA  R1,10
       AI   R1,1024
       ANDI R2,>1E0
       SLA  R2,6
       AI   R2,1024
       MOV  R1,*R7+
       MOV  R2,*R7+
       CLR  *R7+
       CLR  *R7+
       CLR  *R5
       INC  @REMAIN
       JMP  TASK
CHECKP CI   R0,77
       JNE  ISGOAL
       MOV  R5,@PUMP
       JMP  ONWARD
ISGOAL CI   R0,75
       JEQ  TASK
       CI   R0,78
       JNE  ONWARD
TASK   INC  @JOBS
ONWARD INCT R5
       CI   R5,HUD
       JL   MAPROW
       MOV  R6,@ENDLST
       MOV  R7,@ENDORB
       DATA GRET
*
* Spring bumpers reverse the incoming component and add a kick.
SPRING LI   R0,-320
       MOV  R10,R10
       JGT  KICK
       NEG  R0
KICK   MOV  R0,@4(R8)
       LI   R0,13
       B    @SIGNAL
*
* A pressure crack spreads to neighbours every 14 frames. Newly
* reached panels wait one tick in state 92 so scan order never
* favours right/down propagation. Falling restores the entire span.
TREAD1 MOV  @BOARD(R3),R0
       CI   R0,88
       JNE  INTACT
       LI   R0,89
       MOV  R0,@BOARD(R3)
       SETO @REDRAW
       MOV  @WAVE,R0
       JNE  INTACT
       LI   R0,14
       MOV  R0,@WAVE
       LI   R0,1
       MOV  R0,@EVENT
INTACT DATA GRET
SPREAD MOV  @WAVE,R0
       JEQ  INTACT
       DEC  @WAVE
       JNE  INTACT
       LI   R1,PANELS
       LI   R6,14
CRACK  MOV  *R1+,R2
       MOV  *R2,R0
       CI   R0,89
       JL   CHKNXT
       CI   R0,92
       JEQ  CHKNXT
       MOV  R6,@WAVE
       INC  *R2
       CI   R0,91
       JNE  RIPPLE
       LI   R0,3
       MOV  R0,*R2
       LI   R0,2
       MOV  R0,@EVENT
       JMP  CHKNXT
RIPPLE LI   R3,DIRS
       LI   R4,4
NEARBY MOV  R2,R5
       A    *R3+,R5
       MOV  *R5,R0
       CI   R0,88
       JNE  SIDE2
       LI   R0,92
       MOV  R0,*R5
SIDE2  DEC  R4
       JNE  NEARBY
CHKNXT C    R1,@ENDLST
       JL   CRACK
       LI   R1,PANELS
IGNITE MOV  *R1+,R2
       MOV  *R2,R0
       CI   R0,92
       JNE  NEXT1
       LI   R0,89
       MOV  R0,*R2
NEXT1  C    R1,@ENDLST
       JL   IGNITE
       SETO @REDRAW
       DATA GRET
REPAIR CLR  @WAVE
       LI   R1,PANELS
       LI   R0,88
MEND2  C    R1,@ENDLST
       JHE  INTACT
       MOV  *R1+,R2
       MOV  R0,*R2
       SETO @REDRAW
       JMP  MEND2
