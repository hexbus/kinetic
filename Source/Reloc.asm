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
GRESET  CLR  @HOVER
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
