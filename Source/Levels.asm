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
HIGHSZ EQU 342
GPUSIZ EQU 7040
NROOMS EQU 120
LEVELS DATA >6002,>6004,>600C,>6004,>6002,>6002,>6002,>6002
       DATA >6004,>6004,>600C,>600C,>600C,>600E,>600E,>600E
       DATA >600E,>600E,>600E,>600E,>6010,>6010,>6010,>6010
       DATA >6010,>6010,>6010,>6010,>6010,>6010,>6012,>6012
       DATA >6012,>6012,>6012,>6012,>6012,>6012,>6012,>6012
       DATA >6014,>6014,>6014,>6014,>6014,>6014,>6014,>6014
       DATA >6014,>6014,>6016,>6016,>6016,>6016,>6016,>6016
       DATA >6016,>6016,>6016,>6016,>6018,>6018,>6018,>6018
       DATA >6018,>6018,>6018,>6018,>6018,>6018,>601A,>601A
       DATA >601A,>601A,>601A,>601A,>601A,>601A,>601A,>601A
       DATA >601C,>601C,>601C,>601C,>601C,>601C,>601C,>601C
       DATA >601C,>601C,>601E,>601E,>601E,>601E,>601E,>601E
       DATA >601E,>601E,>601E,>601E,>6030,>6030,>6030,>6030
       DATA >6030,>6030,>6030,>6030,>6030,>6030,>6032,>6032
       DATA >6032,>6032,>6032,>6032,>6032,>6032,>6032,>6032
BANKS DATA >6020,>6020,>6020,>6020,>6020,>6020,>6020,>6020
       DATA >6020,>6020,>6020,>6020,>6020,>6020,>6020,>6022
       DATA >6022,>6022,>6022,>6022,>6022,>6022,>6022,>6022
       DATA >6022,>6022,>6022,>6022,>6022,>6022,>6024,>6024
       DATA >6024,>6024,>6024,>6024,>6024,>6024,>6024,>6024
       DATA >6024,>6024,>6024,>6024,>6024,>6026,>6026,>6026
       DATA >6026,>6026,>6026,>6026,>6026,>6026,>6026,>6026
       DATA >6026,>6026,>6026,>6026,>6028,>6028,>6028,>6028
       DATA >6028,>6028,>6028,>6028,>6028,>6028,>6028,>6028
       DATA >6028,>6028,>6028,>602A,>602A,>602A,>602A,>602A
       DATA >602A,>602A,>602A,>602A,>602A,>602A,>602A,>602A
       DATA >602A,>602A,>602C,>602C,>602C,>602C,>602C,>602C
       DATA >602C,>602C,>602C,>602C,>602C,>602C,>602C,>602C
       DATA >602C,>602E,>602E,>602E,>602E,>602E,>602E,>602E
       DATA >602E,>602E,>602E,>602E,>602E,>602E,>602E,>602E
OFFSET DATA >6040,>6240,>65A0,>67A0,>69A0,>6BA0,>6DA0,>6FA0
       DATA >71A0,>73A0,>75A0,>77A0,>79A0,>7BA0,>7DA0,>6040
       DATA >6240,>6440,>6640,>6840,>6A40,>6C40,>6E40,>7040
       DATA >7240,>7440,>7640,>7840,>7A40,>7C40,>6040,>6240
       DATA >6440,>6640,>6840,>6A40,>6C40,>6E40,>7040,>7240
       DATA >7440,>7640,>7840,>7A40,>7C40,>6040,>6240,>6440
       DATA >6640,>6840,>6A40,>6C40,>6E40,>7040,>7240,>7440
       DATA >7640,>7840,>7A40,>7C40,>6040,>6240,>6440,>6640
       DATA >6840,>6A40,>6C40,>6E40,>7040,>7240,>7440,>7640
       DATA >7840,>7A40,>7C40,>6040,>6240,>6440,>6640,>6840
       DATA >6A40,>6C40,>6E40,>7040,>7240,>7440,>7640,>7840
       DATA >7A40,>7C40,>6040,>6240,>6440,>6640,>6840,>6A40
       DATA >6C40,>6E40,>7040,>7240,>7440,>7640,>7840,>7A40
       DATA >7C40,>6040,>6240,>6440,>6640,>6840,>6A40,>6C40
       DATA >6E40,>7040,>7240,>7440,>7640,>7840,>7A40,>7C40
PAGES DATA >0000,>0160,>0000,>0000,>0000,>0000,>0000,>0000
       DATA >0000,>0000,>0000,>0000,>0000,>0000,>0000,>0000
       DATA >0000,>0000,>0000,>0000,>0000,>0000,>0000,>0000
       DATA >0000,>0000,>0000,>0000,>0000,>0000,>0000,>0000
       DATA >0000,>0000,>0000,>0000,>0000,>0000,>0000,>0000
       DATA >0000,>0000,>0000,>0000,>0000,>0000,>0000,>0000
       DATA >0000,>0000,>0000,>0000,>0000,>0000,>0000,>0000
       DATA >0000,>0000,>0000,>0000,>0000,>0000,>0000,>0000
       DATA >0000,>0000,>0000,>0000,>0000,>0000,>0000,>0000
       DATA >0000,>0000,>0000,>0000,>0000,>0000,>0000,>0000
       DATA >0000,>0000,>0000,>0000,>0000,>0000,>0000,>0000
       DATA >0000,>0000,>0000,>0000,>0000,>0000,>0000,>0000
       DATA >0000,>0000,>0000,>0000,>0000,>0000,>0000,>0000
       DATA >0000,>0000,>0000,>0000,>0000,>0000,>0000,>0000
       DATA >0000,>0000,>0000,>0000,>0000,>0000,>0000,>0000
