# SPDX-License-Identifier: CPAL-1.0
# The contents of this file are subject to the Common Public Attribution
# License Version 1.0 (the "License"); you may not use this file except in
# compliance with the License. You may obtain a copy of the License at
# https://opensource.org/license/CPAL-1.0. The License is based on the
# Mozilla Public License Version 1.1 but Sections 14 and 15 have been added
# to cover use of software over a computer network and provide for limited
# attribution for the Original Developer. In addition, Exhibit A has been
# modified to be consistent with Exhibit B.
# Software distributed under the License is distributed on an "AS IS" basis,
# WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License
# for the specific language governing rights and limitations under the
# License.
# The Original Code is Kinetic for the TI-99/4A and F18A.
# The Initial Developer of the Original Code is hexbus. All portions of the
# code written by hexbus are Copyright (c) 2026 GitHub.com/hexbus. All Rights
# Reserved.
#
"""Pack the absolute, uncompressed TI Editor/Assembler objects for Kinetic."""
from pathlib import Path
import sys

def read_object(path, base, limit):
    """Read fixed 80-byte records with the absolute tags emitted by this game."""
    raw = path.read_bytes()
    if len(raw) % 80 or not raw.startswith(b'0'):
        raise ValueError(f'{path} needs raw DIS/FIX 80 records, option R')
    data = bytearray(limit)
    end = 0
    pos = None
    for index in range(0, len(raw), 80):
        row = raw[index:index+80]
        if row.startswith(b':'):
            if not end:
                raise ValueError(f'{path} has no data')
            return bytes(data[:end])
        offset = 13 if row.startswith(b'0') else 0
        while offset < 76:
            tag = chr(row[offset])
            offset += 1
            if tag == 'F':
                break
            value = int(row[offset:offset+4], 16)
            if tag == '7':
                if (sum(row[:offset]) + value) & 0xffff:
                    raise ValueError(f'{path} bad checksum at record {index//80 + 1}')
                break
            if tag == '9':
                pos = value - base
            elif tag == 'B' and pos is not None and 0 <= pos <= limit - 2:
                data[pos:pos+2] = value.to_bytes(2, 'big')
                pos += 2
                end = max(end, pos)
            else:
                raise ValueError(f'{path} tag {tag} or address outside this module')
            offset += 4
    raise ValueError(f'{path} missing final record')

def cartridge(folder):
    host = read_object(folder/'HOST.obj', 0x6000, 8192)
    gpu = read_object(folder/'GPU.obj', 0x2400, 7168)
    anim = read_object(folder/'ANIM.obj', 0x6040, 1920)
    if len(anim) != 1920 or len(gpu) <= 0x1a20 or any(gpu[0x1400:0x1a20]):
        raise ValueError('Check VRAM layout and animation length')
    # The host stages animation in the gap before loading the high code.
    # The low part is always padded up to the board address at >3800.
    payload = gpu[:0x1400] + anim + gpu[0x1a20:]
    banks = [host.ljust(8192, bytes(1))]
    for bank in range(1, 30):
        if bank == 3:
            data = payload
        else:
            data = read_object(folder/f'BANK{bank:02}.obj', 0x6040, 8128)
        # Every bank contains the same TI startup header and jump to bank 0.
        banks.append(host[:64] + data.ljust(8128, bytes(1)))
    return b''.join(banks + [banks[0]] * (32 - len(banks)))

if __name__ == '__main__':
    folder = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).parent/'Objects'
    target = Path(sys.argv[2]) if len(sys.argv) > 2 else Path('KINETIC8.bin')
    image = cartridge(folder)
    target.write_bytes(image)
    print(f'Packed {len(image)} bytes into {target}')
