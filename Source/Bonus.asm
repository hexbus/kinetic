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
* Slopes, boulders, pumps and pipe inventory. Setup counts jobs on the
* map.
* > v < ^ slopes 68-71. - straight pipe 72. L elbow 73.
* D boulder 74. O ring 75. Filled ring 76. p pump 77.
* t tank 78. Powered tank 79. n mount 80. Fittings 81-86.
PUMP   EQU  >1EEA
JOBS   EQU  >1EEC
MOVING EQU  >1ED0
STRIDE EQU  >1ED2
PERIOD EQU  >1ED4
SLOTS  EQU  >1ED6
BAG    EQU  >1ED8
* Four grades add downhill acceleration. Braking bypasses this routine.
SLOPE  CI   R4,68
       JL   GLEVEL
       CI   R4,71
       JH   GLEVEL
       MOV  R4,R1
       AI   R1,-68
       SLA  R1,1
       A    @GRADEX(R1),R5
       A    @GRADEY(R1),R6
GLEVEL  DATA GRET
GRADEX DATA 14,0,-14,0
GRADEY DATA 0,14,0,-14
*
* F cycles the queue. Its front piece is always the one installed.
ROLLS  EQU  $
       MOV  @PUMP,R0
       JEQ  ROLLON
       MOV  @INPUT,R0
       ANDI R0,256
       JEQ  LIFTED
       MOV  @HELD,R0
       JNE  ROLLON
       SETO @HELD
       MOV  @SLOTS,R0
       CI   R0,4
       JL   ROLLON
       MOV  @BAG,R7
       DATA GCALL,POP
       MOV  R7,R0
       DATA GCALL,TAKE
       SETO @REDRAW
       LI   R0,1
       MOV  R0,@EVENT
       JMP  ROLLON
LIFTED CLR  @HELD
* A rolling stone advances on a timer even when the player brakes.
ROLLON MOV  @MOVING,R4
       JEQ  STILL
       DEC  @PERIOD
       JNE  STILL
       MOV  R4,R5
       A    @STRIDE,R5
       MOV  *R5,R6
       CI   R6,75
       JEQ  SEAT
       CI   R6,87
       JEQ  SPLIT
       CI   R6,3
       JEQ  GSPLSH
       CI   R6,10
       JH   STOPIT
       MOV  @PX,R1
       MOV  @PY,R2
       DATA GCALL,INDEX
       AI   R3,BOARD
       C    R3,R5
       JEQ  STOPIT
       CLR  *R4
       LI   R0,74
       MOV  R0,*R5
       MOV  R5,@MOVING
       LI   R0,6
       MOV  R0,@PERIOD
       SETO @REDRAW
STILL  DATA GRET
GSPLSH LI   R0,22
       MOV  R0,*R5
       CLR  *R4
       JMP  HALTED
SEAT   LI   R0,76
       MOV  R0,*R5
       CLR  *R4
       CLR  @MOVING
       B    @SOLVED
SPLIT  CLR  *R5
HALTED SETO @REDRAW
STOPIT CLR  @MOVING
       LI   R0,2
       MOV  R0,@EVENT
       DATA GRET
*
ACTION CI   R7,74
       JNE  FIT
       MOV  @MOVING,R0
       JNE  STILL
       LI   R0,2
       CI   R8,PX
       JEQ  DIR
       LI   R0,32
DIR    MOV  R10,R10
       JGT  LAUNCH
       NEG  R0
LAUNCH MOV  R0,@STRIDE
       MOV  R3,@MOVING
       LI   R0,2
       MOV  R0,@PERIOD
       LI   R0,3
       B    @SIGNAL
* Pipe stock is conserved. One more tap after the last orientation
* removes the piece and puts it back at the end of the queue.
FIT    CI   R7,80
       JL   PLAIN
       CI   R7,86
       JH   PLAIN
       MOV  @PUMP,R0
       JEQ  PLAIN
       MOV  @CHRGD,R1
       JNE  PLAIN
       CI   R7,80
       JNE  ROTATE
       MOV  @SLOTS,R0
       JEQ  PLAIN
       MOV  @BAG,R7
       DATA GCALL,POP
       AI   R7,-72
       SLA  R7,1
       AI   R7,81
       JMP  ATTACH
ROTATE CI   R7,82
       JEQ  BAR
       CI   R7,86
       JEQ  BEND
       INC  R7
       JMP  ATTACH
BAR    LI   R0,72
       JMP  REMOVE
BEND   LI   R0,73
REMOVE DATA GCALL,TAKE
       LI   R7,80
ATTACH MOV  R7,*R3
       LI   R0,4
       MOV  R0,@EVENT
       SETO @REDRAW
       DATA GCALL,BURST
       JMP  TRACE
PLAIN  B    @WALL
CHRGD  EQU  >1EE8
TAKE   MOV  @SLOTS,R2
       MOV  R0,@BAG(R2)
       INCT @SLOTS
       DATA GRET
POP    DECT @SLOTS
       MOV  @SLOTS,R2
       JEQ  POPPED
       LI   R1,BAG
SHIFT  MOV  @2(R1),*R1
       INCT R1
       DECT R2
       JNE  SHIFT
POPPED DATA GRET
POCKET MOV  @PUMP,R0
       JEQ  POPPED
       LI   R1,>22CF
       LI   R0,>1E00
       MOVB R0,*R1+
       CLR  R2
ICON   CLR  R0
       C    R2,@SLOTS
       JHE  BLANK
       MOV  @BAG(R2),R0
       AI   R0,-63
       SWPB R0
BLANK  MOVB R0,*R1+
       INCT R2
       CI   R2,12
       JL   ICON
       DATA GRET
* Trace actual exits from the pump. 8 denotes a sealed side.
TRACE  MOV  @PUMP,R1
       CLR  R2
       LI   R4,176
FOLLOW DEC  R4
       JEQ  DEAD
       A    @DIRS(R2),R1
       MOV  *R1,R3
       CI   R3,78
       JEQ  POWER
       CI   R3,81
       JL   DEAD
       CI   R3,86
       JH   DEAD
       AI   R3,-81
       SLA  R3,3
       A    R2,R3
       MOV  @PATHS(R3),R2
       CI   R2,8
       JNE  FOLLOW
DEAD   DATA GRET
PATHS  DATA 0,8,4,8,8,2,8,6
       DATA 2,8,8,4
       DATA 6,4,8,8,8,0,6,8
       DATA 8,8,2,0
POWER  LI   R0,79
       MOV  R0,*R1
       SETO @CHRGD
SOLVED SETO @REDRAW
       DEC  @JOBS
       JEQ  ALLSET
       LI   R0,9
       MOV  R0,@EVENT
       DATA GRET
ALLSET B    @UNLOCK
