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
* One joystick tilts up to four separate lanes. Each ball has its
* own x,y,vx,vy. X=0 marks a captured ball. The last capture hands
* control back to the silver marble on the next frame.
REMAIN EQU  >1EF2
ENDORB EQU  >1EF4
ORBS   EQU  >1F00
SWARM  LI   R12,ORBS
EACH   MOV  *R12,R1
       JEQ  LATER
       MOV  @4(R12),R5
       MOV  @6(R12),R6
       MOV  @INPUT,R7
       MOV  R7,R0
       ANDI R0,16
       JEQ  TILT
       SRA  R5,1
       SRA  R6,1
       JMP  SLOW
TILT   DATA GCALL,STEER
SLOW   LI   R0,3
       MOV  R5,R1
       DATA GCALL,LIMIT
       MOV  R1,@4(R12)
       MOV  R6,R1
       DATA GCALL,LIMIT
       MOV  R1,@6(R12)
       MOV  R12,R8
       MOV  R12,R9
       INCT R9
       DATA GCALL,LANE
       INCT R8
       DECT R9
       DATA GCALL,LANE
       MOV  *R12,R1
       MOV  @2(R12),R2
       DATA GCALL,INDEX
       MOV  @BOARD(R3),R0
       CI   R0,94
       JNE  LATER
       MOV  *R12,R1
       DATA GCALL,INSIDE
       JH   LATER
       MOV  @2(R12),R1
       DATA GCALL,INSIDE
       JH   LATER
       LI   R0,95
       MOV  R0,@BOARD(R3)
       CLR  *R12
       DEC  @REMAIN
       DATA GCALL,SOLVED
LATER  AI   R12,8
       C    R12,@ENDORB
       JL   EACH
       DATA GRET
INSIDE ANDI R1,2047
       AI   R1,-1024
       ABS  R1
       CI   R1,704
       DATA GRET
*
* Shorter steps and a four-pixel radius keep a green marble in
* its lane. A pocket stays traversable after it has caught a ball.
LANE   MOV  @4(R8),R10
       JEQ  HALT1
       MOV  *R8,R4
       A    R10,R4
       MOV  R4,R1
       MOV  R10,R10
       JLT  LESSER
       AI   R1,512
       JMP  EDGE
LESSER AI   R1,-512
EDGE   MOV  *R9,R2
       C    R8,R12
       JEQ  SAMPLE
       MOV  R1,R2
       MOV  *R9,R1
SAMPLE DATA GCALL,INDEX
       MOV  @BOARD(R3),R7
       CI   R7,3
       JEQ  BOUNCE
       CI   R7,16
       JL   TRAVEL
       CI   R7,94
       JHE  TRAVEL
BOUNCE NEG  R10
       SRA  R10,1
       MOV  R10,@4(R8)
       MOV  @COOL,R0
       JNE  HALT1
       MOV  @EVENT,R0
       JNE  HALT1
       ABS  R10
       CI   R10,42
       JL   HALT1
       LI   R0,1
       MOV  R0,@EVENT
       LI   R0,12
       MOV  R0,@COOL
HALT1  DATA GRET
TRAVEL MOV  R4,*R8
       DATA GRET
*
* Use four sprite slots while the silver ball is parked. Restore
* normal particles automatically when the last pocket fills.
GREENS MOV  @REMAIN,R0
       JEQ  HALT1
       LI   R1,ORBS
       LI   R2,SAT+12
SHOWN  MOV  *R1,R3
       JEQ  TUCKED
       SRL  R3,7
       AI   R3,-8
       MOV  @2(R1),R4
       SLA  R4,1
       ANDI R4,>FF00
       AI   R4,>F800
       SOC  R3,R4
       MOV  R4,*R2+
       LI   R4,>3C0C
       MOV  R4,*R2+
TUCKED AI   R1,8
       C    R1,@ENDORB
       JL   SHOWN
       LI   R0,>D000
       MOV  R0,*R2
       DATA GRET
