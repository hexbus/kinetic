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
* Host side of the signal puzzle. No GPU wake while the lock is on.
* COMMS = 1 playing, 2 waiting for directions, 3 waiting for release.
* TAP advances one word for each accepted direction.
COMMS  EQU  >834E
TAP    EQU  >8350
PAUSE  EQU  >8352
PASSED EQU  >8354
ENCORE EQU  >8356
*
ARM    CLR  @COMMS
       MOV  @LEVEL,R0
       CI   R0,SIGLVL
       JNE  ARMED
       MOV  @PASSED,R0
       JNE  ARMED
       BL   @REPEAT
ARMED  B    @ON
REPEAT MOV  R11,R14
       LI   R0,1
       MOV  R0,@COMMS
       CLR  @TAP
       LI   R0,30
       MOV  R0,@PAUSE
       LI   R1,RADIO
       BL   @PANEL
       B    *R14
*
DECODE CI   R0,2
       JEQ  LISTEN
       JH   UNKEY
       DEC  @PAUSE
       JNE  RADIOW
       MOV  @TAP,R3
       CI   R3,16
       JEQ  INVITE
       LI   R0,26
       MOV  R0,@PAUSE
       BL   @ARROW
       JMP  RADIOW
INVITE CLR  @TAP
       INC  @COMMS
       LI   R1,RADIO+32
       BL   @PANEL
       JMP  RADIOW
* Use the same rising edges for joystick 1 and E S D X.
LISTEN MOV  R6,R1
       ANDI R1,16
       JNE  AGAIN
       ANDI R6,15
       JEQ  RADIOW
       MOV  @TAP,R3
       ANDI R5,15
       C    R5,@ORDER(R3)
       JNE  MISSED
       BL   @ARROW
       MOV  @TAP,R0
       CI   R0,16
       JNE  RADIOW
       INC  @COMMS
       LI   R0,32
       MOV  R0,@PAUSE
       LI   R1,RADIO+64
       BL   @SAY
       CLR  @PRIOR
       LI   R0,7
       BL   @ASK
       JMP  RADIOW
MISSED CLR  @PRIOR
       LI   R0,6
       BL   @ASK
AGAIN  BL   @REPEAT
RADIOW B    @MUSIC
UNKEY  MOV  @PAUSE,R0
       JEQ  READY1
       DEC  @PAUSE
       JMP  RADIOW
READY1 ANDI R5,15
       JNE  RADIOW
       SETO @PASSED
* Reload to restore the name table. Retain success across falls.
       B    @LOAD
*
* Each lamp on rows 4 and 5 is a two by two F18A metatile.
ARROW  MOV  R11,R13
       LI   R0,>6084
       A    R3,R0
       MOV  R3,R1
       SRL  R1,1
       A    R1,R0
       BL   @ADDR
       MOV  @SIGNS(R3),R1
       MOVB R1,*R9
       SWPB R1
       MOVB R1,*R9
       AI   R0,32
       BL   @ADDR
       SWPB R1
       AI   R1,>0202
       MOVB R1,*R9
       SWPB R1
       MOVB R1,*R9
       CLR  @PRIOR
       MOV  @TONES(R3),R0
       BL   @ASK
       INCT @TAP
       B    *R13
*
PANEL  MOV  R11,R13
       BL   @SAY
       LI   R0,>6080
       BL   @ADDR
       LI   R2,64
       CLR  R1
WIPE   MOVB R1,*R9
       DEC  R2
       JNE  WIPE
       LI   R0,>6220
       BL   @ADDR
       LI   R1,RADIO+96
       BL   @LINE32
       B    *R13
SAY    MOV  R11,R12
       LI   R0,>6040
       BL   @ADDR
       MOV  R12,R11
LINE32 LI   R2,32
PRINT1 MOVB *R1+,*R9
       DEC  R2
       JNE  PRINT1
       B    *R11
ORDER  DATA 4,4,8,8,1,2,1,2
SIGNS  DATA >D0D1,>D0D1,>CCCD,>CCCD
       DATA >4849,>6C6D,>4849,>6C6D
TONES  DATA 10,10,5,5,11,10,11,10
