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
NOVDP  BL   @QUIET
       LI   R1,STOCK
       LI   R2,16
STINIT MOVB *R1+,*R8
       DEC  R2
       JNE  STINIT
       LI   R0,>4000
       BL   @ADDR
       CLR  R1
       LI   R2,768
ERASE  MOVB R1,*R9
       DEC  R2
       JNE  ERASE
       LI   R1,>F100
       LI   R2,32
INK    MOVB R1,*R9
       DEC  R2
       JNE  INK
       LI   R0,>4380
       BL   @ADDR
       LI   R1,>D000
       MOVB R1,*R9
       LI   R0,>4800
       BL   @ADDR
       LI   R1,FONT
       LI   R2,512
GLYPH  MOVB *R1+,*R9
       DEC  R2
       JNE  GLYPH
       LI   R0,>4160
       BL   @ADDR
       LI   R1,WARNTX
       LI   R2,32
WARN   MOVB *R1+,*R9
       DEC  R2
       JNE  WARN
       LI   R0,>81C0
       BL   @ADDR
HALT   JMP  HALT
STOCK  BYTE 0,>80,>80,>81,0,>82,12,>83
       BYTE 1,>84,7,>85,0,>86,>01,>87
WARNTX EQU  $
