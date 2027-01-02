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
* Assemble MAIN to OBJECT, blank listing, option R.
* Run SAVELG on OBJECT and choose A for automatic placement.
* Each AORG >6000 starts another 8K cartridge bank.
* See BANKMAP for every room address and tile set.
* Bank 00. TI code, room directory, PSG music, effects and warning font
MENU   EQU  >6010
ENTRY  EQU  >601C
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.HOST"
       COPY "DSK2.LEVELS"
       COPY "DSK2.ECHO"
RADIO  EQU  $
       COPY "DSK2.RADIO"
CODA   EQU  $
       COPY "DSK2.CODA"
WONMSG EQU  $
       COPY "DSK2.CLEAR"
       COPY "DSK2.NOF18A"
       COPY "DSK2.WARN"
FONT   EQU  $
       COPY "DSK2.FONT"
SOUNDS EQU  $
       COPY "DSK2.SOUND"
* Bank 01. Tile set 01. Rooms 1,5-8
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK01"
* Bank 02. Tile set 02. Rooms 2,4,9-10
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK02"
* Bank 03. F18A code, ANIM frames and upper F18A code
       AORG >6000
       COPY "DSK2.HEADER"
* $ is the next address. After the 64-byte header it is >6040.
ROMLOW EQU  $
* The GPU runs this at >2400. Mode A appends it after HEADER.
       AORG >2400
GPULOW EQU  $
       COPY "DSK2.GPU"
       COPY "DSK2.MOTION"
       COPY "DSK2.IMPACT"
       COPY "DSK2.VIDEO"
READY  EQU  $
       COPY "DSK2.READY"
       COPY "DSK2.SPRITES"
       COPY "DSK2.GEAR"
       COPY "DSK2.GLASS"
       COPY "DSK2.BONUS"
DBGTXT EQU  $
       COPY "DSK2.DEBUG"
* The host copies one block from ROMLOW to GPULOW. The GPU
* expects ANIM at BOARD (>3800) before room data goes there.
* Keep the same distance between the two in ROM and VRAM.
LOWLEN EQU  BOARD-GPULOW
ANMROM EQU  ROMLOW+LOWLEN
* >6040 + (>3800 - >2400) = >7440. SAVELG fills any gap.
* A shorter routine leaves more room. Never grow past BOARD.
       AORG ANMROM
       COPY "DSK2.ANIM"
GPUSIZ EQU  $-ROMLOW
* R2 now points just past ANIM. Append the high code here.
* Second code region follows both inactive screens.
       AORG >3E20
       COPY "DSK2.GREENS"
       COPY "DSK2.RELOC"
HIGHSZ EQU  $->3E20
* Bank 04. Title and ending graphics, sprites, attributes and palette
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK04"
* Bank 05. Title, finish, 150 menu labels and the Riker finale
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK05"
* Bank 06. Tile set 03. Rooms 3,11-13,126
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK06"
* Bank 07. Tile set 04. Rooms 14-20
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK07"
* Bank 08. Tile set 05. Rooms 21-30,121,141,145
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK08"
* Bank 09. Tile set 06. Rooms 31-40,123,143
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK09"
* Bank 10. Tile set 07. Rooms 41-50
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK10"
* Bank 11. Tile set 08. Rooms 51-60,125,136,146
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK11"
* Bank 12. Tile set 09. Rooms 61-70,129,133,142
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK12"
* Bank 13. Tile set 10. Rooms 71-80,135,147
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK13"
* Bank 14. Tile set 11. Rooms 81-90,127,131,138,144,149
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK14"
* Bank 15. Tile set 12. Rooms 91-100,130,140,148,150
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK15"
* Bank 16. Rooms 1-15 / FIRST LIGHT to DOGLEG
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK16"
* Bank 17. Rooms 16-30 / RELAY to ROYAL MINT
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK17"
* Bank 18. Rooms 31-45 / MALLET to RATCHET
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK18"
* Bank 19. Rooms 46-60 / THE SLUICE to CLOCK TOWER
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK19"
* Bank 20. Rooms 61-75 / VIOLET HOUR to TOUCHSTONE
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK20"
* Bank 21. Rooms 76-90 / MORSE to POLAR NIGHT
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK21"
* Bank 22. Rooms 91-105 / STILE AND KEY to DOG WATCH
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK22"
* Bank 23. Rooms 106-120 / QUARRY to BREAKWATER
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK23"
* Bank 24. Tile set 13. Rooms 101-110,128,137
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK24"
* Bank 25. Tile set 14. Rooms 111-120,122,124,132,134,139
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK25"
* Bank 26. Rooms 121-130 Arcturus / STAR FERRY to FARE TRADE
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK26"
* Bank 27. Rooms 131-140 Noelle / FIRST SIGHT to FOREVER YOURS
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK27"
* Bank 28. Rooms 141-146 Riker / FIRST CONTACT to THE PEGASUS
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK28"
* Bank 29. Rooms 147-150 Riker / TIME SQUARED to ALL GOOD THINGS...
       AORG >6000
       COPY "DSK2.HEADER"
       COPY "DSK2.BANK29"
* SAVELG copies bank 00 into spare banks 30 and 31.
       END
