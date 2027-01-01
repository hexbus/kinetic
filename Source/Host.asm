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
* (c) 2026 GitHub.com/hexbus
* Assemble DSK3.HOST with option R. The GPU is a separate object.
* The TI reads controls and plays the PSG. The F18A runs the room.
* Bank 0 hosts the TI code. Bank 3 holds GPU code and animation.
* Banks 4 and 5 hold the title and menu. Maps use 16-23 and 26-29.
* Tile sets occupy banks 1, 2, 6-15, 24 and 25.
* Kinetic. 32 x 8K standard non-inverted ROM. No expansion RAM required.
LEVEL  EQU  >8340
SOUND  EQU  >8342
PRIOR  EQU  >8344
PREV   EQU  >8346
COUNT  EQU  >8348
MODE   EQU  >834A
DELAY  EQU  >834C
XFER   EQU  >8380
       AORG >6000
       DATA >AA01,0,0,MENU,0,0,0,0
MENU   DATA 0,ENTRY
       BYTE 7
       TEXT 'KINETIC'
       EVEN
ENTRY  LIMI 0
       LWPI >8300
       MOVB R0,@>6000
       JMP  START
       AORG >6040
START  LI   R8,>8C02
       LI   R9,>8C00
       LI   R10,>8400
       LI   R1,CSTART
       LI   R2,XFER
CLOOP  MOV  *R1+,*R2+
       CI   R1,CEND
       JL   CLOOP
* Unlock VR57 twice then validate F18A status 1.
       LI   R1,INIT
       LI   R2,IEND-INIT
SETUP  MOVB *R1+,*R8
       DEC  R2
       JNE  SETUP
       MOVB @>8802,R0
       ANDI R0,>E000
       CI   R0,>E000
       JEQ  BEGIN
       B    @NOVDP
BEGIN  LI   R1,CONFIG
       LI   R2,CFGEND-CONFIG
CFG    MOVB *R1+,*R8
       DEC  R2
       JNE  CFG
       CLR  @LEVEL
       CLR  @ENCORE
       CLR  @MODE
       JMP  LOAD
* R1 = bank-select address. R2 = ROM pointer. R3 = byte count.
* This routine runs from scratchpad while the cartridge window is
* absent.
CSTART MOVB R0,*R1
TRANS  MOVB *R2+,*R9
       DEC  R3
       JNE  TRANS
       MOVB R0,@>6000
       B    *R11
CEND   EQU  $
ADDR   SWPB R0
       MOVB R0,*R8
       SWPB R0
       MOVB R0,*R8
       B    *R11
QUIET  LI   R0,>9FBF
       MOVB R0,*R10
       SWPB R0
       MOVB R0,*R10
       LI   R0,>DFFF
       MOVB R0,*R10
       SWPB R0
       MOVB R0,*R10
       CLR  @SOUND
       CLR  @PRIOR
       B    *R11
*
LOAD   BL   @QUIET
       LI   R0,>8F00
       BL   @ADDR
       LI   R0,>8182
       BL   @ADDR
       LI   R0,>B800
       BL   @ADDR
       LI   R0,>4000
       BL   @ADDR
       LI   R1,>6008
       MOV  @MODE,R4
       JEQ  ART
       CI   R4,3
       JEQ  ART
       MOV  @LEVEL,R4
       SLA  R4,1
       MOV  @LEVELS(R4),R1
ART    LI   R2,>6040
       LI   R3,>1E00
       BL   @XFER
       LI   R0,>6300
       BL   @ADDR
       LI   R3,256
       BL   @XFER
       LI   R0,>AFC0
       BL   @ADDR
       LI   R3,128
       BL   @XFER
       LI   R0,>AF00
       BL   @ADDR
       LI   R0,>5E00
       BL   @ADDR
       LI   R0,>D000
       MOVB R0,*R9
       CLR  @COUNT
       CLR  @DELAY
       SETO @PREV
       MOV  @MODE,R0
       JEQ  SPLASH
       CI   R0,3
       JEQ  SPLASH
       LI   R0,>6400
       BL   @ADDR
       LI   R1,>6006
       LI   R2,>6040
       LI   R3,GPUSIZ
       BL   @XFER
* Stage animation frames in GPU RAM before their buffer is reused.
       LI   R0,>B624
       BL   @ADDR
       LI   R0,>B700
       BL   @ADDR
       LI   R0,>8F02
       BL   @ADDR
STAGED MOVB @>8802,R0
       JLT  STAGED
* Animations now live in GRAM. Finish loading the same engine in
* every room, above the alternate board. R2 advanced during copy.
       LI   R0,>7E20
       BL   @ADDR
       LI   R1,>6006
       LI   R3,HIGHSZ
       BL   @XFER
       LI   R0,>7800
       BL   @ADDR
       MOV  @LEVEL,R4
       SLA  R4,1
       MOV  @BANKS(R4),R1
       MOV  @OFFSET(R4),R2
       LI   R3,512
       BL   @XFER
       MOV  @PAGES(R4),R3
       JEQ  NOALT
       LI   R0,>7B60
       BL   @ADDR
       BL   @XFER
NOALT  LI   R0,>B801
       BL   @ADDR
       LI   R0,>8F02
       BL   @ADDR
BOOTED MOVB @>8802,R0
       JLT  BOOTED
       LI   R0,>8F00
       BL   @ADDR
       B    @ARM
SPLASH LI   R0,>6000
       BL   @ADDR
       LI   R1,>600A
       LI   R2,>6040
       MOV  @MODE,R0
       JEQ  FRONT
       MOV  @ENCORE,R0
       JEQ  STDEND
       LI   R2,FINART
       JMP  FRONT
STDEND AI   R2,768
FRONT  LI   R3,768
       BL   @XFER
       MOV  @MODE,R0
       JNE  CHIME
       BL   @LABEL
CHIME  MOV  @ENCORE,R0
       JEQ  NORMAL
       CLR  @ENCORE
       LI   R0,CODA
       MOV  R0,@SOUND
       JMP  ON
NORMAL LI   R0,4
       BL   @ASK
ON     LI   R0,>81C2
       BL   @ADDR
       MOVB @>8802,R0
FRAME  MOVB @>8802,R0
       JLT  VSYNC
       JMP  FRAME
VSYNC  INC  @COUNT
       BL   @SCAN
       MOV  R5,R6
       SZC  @PREV,R6
       MOV  R5,@PREV
       MOV  @MODE,R0
       JEQ  MENUIN
       CI   R0,3
       JEQ  MENUIN
       MOV  @DELAY,R0
       JNE  WAIT2
       B    @ACTIVE
WAIT2  DEC  @DELAY
       JEQ  ADVANC
       LI   R0,>B801
       BL   @ADDR
       B    @MUSIC
ADVANC INC  @LEVEL
       MOV  @LEVEL,R0
       CI   R0,100
       JEQ  ENDING
       CI   R0,110
       JEQ  ENDING
       CI   R0,120
       JEQ  ENDING
       CI   R0,130
       JEQ  ENDING
       CI   R0,140
       JEQ  ENDING
       CI   R0,NROOMS
       JL   RELOAD
       SETO @ENCORE
ENDING CLR  @LEVEL
       LI   R0,3
       MOV  R0,@MODE
       JMP  RELOAD
MENUIN MOV  R6,R1
       ANDI R1,16
       JNE  GO
       MOV  @MODE,R0
       JNE  PULSE
       MOV  R6,R1
       ANDI R1,256
       JEQ  ARROWS
       MOV  @LEVEL,R0
       CI   R0,100
       JL   OPTIN
       CI   R0,110
       JL   TORIFT
       CI   R0,120
       JL   TOARCT
       CI   R0,130
       JL   TONOEL
       CI   R0,140
       JHE  FIRST1
       LI   R0,140
       JMP  SELECT
TONOEL LI   R0,130
       JMP  SELECT
TOARCT LI   R0,120
       JMP  SELECT
TORIFT LI   R0,110
       JMP  SELECT
OPTIN  LI   R0,100
       JMP  SELECT
FIRST1 CLR  R0
       JMP  SELECT
ARROWS ANDI R6,15
       JEQ  PULSE
       MOV  @LEVEL,R0
       CI   R6,4
       JL   SINGLE
       JEQ  TENUP
       AI   R0,10
       CI   R0,NROOMS
       JL   SELECT
       AI   R0,-NROOMS
       JMP  SELECT
TENUP  AI   R0,-10
       JGT  SELECT
       JEQ  SELECT
       AI   R0,NROOMS
       JMP  SELECT
SINGLE EQU  $
       CI   R6,1
       JEQ  BACK
       INC  R0
       CI   R0,NROOMS
       JL   SELECT
       CLR  R0
       JMP  SELECT
BACK   DEC  R0
       JGT  SELECT
       JEQ  SELECT
       LI   R0,NROOMS-1
SELECT MOV  R0,@LEVEL
       BL   @LABEL
       LI   R0,1
       BL   @ASK
       JMP  PULSE
GO     CLR  @PASSED
       LI   R0,1
       MOV  R0,@MODE
RELOAD B    @LOAD
PULSE  MOV  @COUNT,R1
       SRL  R1,1
       ANDI R1,30
       LI   R0,>AFB5
       BL   @ADDR
       MOV  @GLOW(R1),R0
       MOVB R0,*R9
       SWPB R0
       MOVB R0,*R9
       LI   R0,>AF00
       BL   @ADDR
       JMP  MUSIC
ACTIVE EQU  $
       MOV  R6,R1
       ANDI R1,128
       JEQ  RESET
       CLR  @MODE
       JMP  RELOAD
RESET  MOV  R6,R1
       ANDI R1,32
       JNE  RELOAD
       MOV  @COMMS,R0
       JEQ  POLL
       B    @DECODE
POLL   EQU  $
* Only read the event after the GPU has retired its last step.
       LI   R0,>8F02
       BL   @ADDR
BUSY   MOVB @>8802,R4
       JLT  BUSY
       LI   R0,>8F00
       BL   @ADDR
       SRL  R4,8
* After the fall tune, reload both boards for single-use floors.
       CI   R4,73
       JEQ  RELOAD
       CI   R4,72
       JNE  SUBMIT
       LI   R0,8
       BL   @ASK
       LI   R0,120
       MOV  R0,@DELAY
       LI   R0,>62E0
       BL   @ADDR
       LI   R1,WONMSG
       LI   R2,32
CLEAR  MOVB *R1+,*R9
       DEC  R2
       JNE  CLEAR
       JMP  MUSIC
SUBMIT LI   R0,>5E80
       BL   @ADDR
       ANDI R5,>015F
       MOVB R5,*R9
       SWPB R5
       MOVB R5,*R9
       LI   R0,>B801
       BL   @ADDR
       MOV  R4,R0
       JEQ  MUSIC
       BL   @ASK
MUSIC  BL   @PLAY
       B    @FRAME
*
LABEL  MOV  R11,R13
       LI   R0,>6240
       BL   @ADDR
       LI   R1,>600A
       MOV  @LEVEL,R2
       SLA  R2,5
       AI   R2,>6640
       LI   R3,32
       BL   @XFER
       B    *R13
* Priorities keep quiet contacts from interrupting puzzle feedback.
ASK    EQU  $
       CI   R0,14
       JH   IGNORE
       DEC  R0
       SLA  R0,1
       MOV  R0,R1
       MOV  @RANK(R1),R2
       C    R2,@PRIOR
       JL   IGNORE
       MOV  R2,@PRIOR
       MOV  @SOUNDS(R1),R1
       AI   R1,SOUNDS
       MOV  R1,@SOUND
IGNORE B    *R11
RANK   DATA 1,1,2,3,3,4,5,9
       DATA 5,3,3,9,4,1
PLAY   MOV  @SOUND,R1
       JEQ  DONE
       CLR  R2
       MOVB *R1+,R2
       CI   R2,>FF00
       JNE  RUN
       CLR  @PRIOR
       CLR  @SOUND
       JMP  DONE
RUN    CI   R2,>FD00
       JNE  MAIN
       MOVB *R1+,R2
       SRL  R2,8
CLICK  MOVB *R1+,*R10
       DEC  R2
       JNE  CLICK
       LI   R2,220
HOLD   DEC  R2
       JNE  HOLD
       MOVB *R1+,R2
MAIN   SRL  R2,8
       JEQ  SAVE
PACKET MOVB *R1+,*R10
       DEC  R2
       JNE  PACKET
SAVE   MOV  R1,@SOUND
DONE   B    *R11
* CRU column scan. Space/fire = brake. R = reset room.
SCAN   MOV  R11,R14
       CLR  R5
       CLR  R0
       BL   @COLUMN
       TB   4
       JEQ  JOY
       ORI  R5,16
JOY    LI   R0,>0600
       BL   @COLUMN
       TB   3
       JEQ  LEFT
       ORI  R5,16
LEFT   TB   4
       JEQ  RIGHT
       ORI  R5,1
RIGHT  TB   5
       JEQ  DOWN
       ORI  R5,2
DOWN   TB   6
       JEQ  UP
       ORI  R5,8
UP     TB   7
       JEQ  KEYS
       ORI  R5,4
KEYS   LI   R0,>0100
       BL   @COLUMN
       TB   8
       JEQ  KEYX
       ORI  R5,1
KEYX   TB   10
       JEQ  KEYD
       ORI  R5,8
KEYD   LI   R0,>0200
       BL   @COLUMN
       TB   8
       JEQ  KEYE
       ORI  R5,2
KEYE   TB   9
       JEQ  KEYR
       ORI  R5,4
KEYR   LI   R0,>0300
       BL   @COLUMN
       TB   9
       JEQ  KEYM
       ORI  R5,32
KEYM   TB   3
       JEQ  KEYF
       ORI  R5,128
KEYF   TB   8
       JEQ  DBG
       ORI  R5,256
DBG    LI   R0,>0400
       BL   @COLUMN
       TB   8
       JEQ  RETURN
       ORI  R5,64
RETURN B    *R14
COLUMN LI   R12,>0024
       LDCR R0,3
       CLR  R12
       B    *R11
INIT   BYTE >1C,>B9,>1C,>B9,>01,>8F
IEND   EQU  $
CONFIG BYTE >82,>81,0,>80,8,>82,>8C,>83
       BYTE 0,>84,>3C,>85,3,>86,1,>87
       BYTE 1,>B0,>80,>9D,>3B,>B1,0,>B2
       BYTE >1F,>9E,0,>8F
CFGEND EQU  $
GLOW   DATA >086,>097,>0A8,>0B9,>0CA,>0DB,>0EC,>0FD
       DATA >4FE,>0FD,>0EC,>0DB,>0CA,>0B9,>0A8,>097
       COPY "DSK3.LEVELS"
       COPY "DSK3.ECHO"
RADIO  EQU  $
       COPY "DSK3.RADIO"
CODA   EQU  $
       COPY "DSK3.CODA"
WONMSG EQU  $
       COPY "DSK3.CLEAR"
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
       COPY "DSK3.WARN"
FONT   EQU  $
       COPY "DSK3.FONT"
SOUNDS EQU  $
       COPY "DSK3.SOUND"
       END
*
