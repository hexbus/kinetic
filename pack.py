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

def words(raw, path):
    """Keep record order. Unlike a RAM loader, do not merge repeated addresses."""
    if len(raw) % 80 or not raw.startswith(b'0'):
        raise ValueError(f'{path} needs an uncompressed DIS/FIX 80 object, option R')
    pos = None
    for index in range(0, len(raw), 80):
        row = raw[index:index+80]
        if row.startswith(b':'):
            return
        offset = 13 if index == 0 else 0
        while offset < 76:
            tag = chr(row[offset])
            offset += 1
            value = int(row[offset:offset+4], 16)
            if tag == '7':
                if (sum(row[:offset]) + value) & 0xffff or row[offset+4:offset+5] != b'F':
                    raise ValueError(f'{path} bad checksum at record {index//80 + 1}')
                break
            if tag == '9':
                pos = value
            elif tag == 'B' and pos is not None:
                yield pos, value
                pos += 2
            else:
                raise ValueError(f'{path} unexpected tag {tag} at record {index//80 + 1}')
            offset += 4
        else:
            raise ValueError(f'{path} missing checksum')
    raise ValueError(f'{path} missing final record')


def read_object(path, base, limit):
    data = bytearray(limit)
    end = 0
    for address, value in words(path.read_bytes(), path):
        pos = address - base
        if not 0 <= pos <= limit - 2:
            raise ValueError(f'{path} address outside this module')
        data[pos:pos+2] = value.to_bytes(2, 'big')
        end = max(end, pos+2)
    if not end:
        raise ValueError(f'{path} has no data')
    return bytes(data[:end])


def disk_object(image):
    """Find OBJECT on a sector dump, walking the TI file's allocation chain."""
    sectors = int.from_bytes(image[10:12], 'big')
    if sectors * 256 != len(image) or not 0 < sectors <= 6400:
        raise ValueError('Use a sector image or export OBJECT as TIFILES')
    for i in range(256, 512, 2):
        fdr = int.from_bytes(image[i:i+2], 'big') * 256
        if image[fdr:fdr+10] == b'OBJECT    ':
            break
    else:
        raise ValueError('No OBJECT on this disk. Use the output disk after assembly.')
    entry = image[fdr:fdr+256]
    length = int.from_bytes(entry[14:16], 'big')
    pieces = bytearray()
    used = 0
    for i in range(28, 256, 3):
        a, b, c = entry[i:i+3]
        start = (a | (b & 15) << 8) * (4 if sectors > 3200 else 1)
        end = ((b >> 4) | c << 4) + 1
        if start < 2 or not used < end <= length or start + end - used > sectors:
            raise ValueError('Invalid OBJECT sector chain')
        pieces.extend(image[start*256:(start+end-used)*256])
        used = end
        if used == length:
            return fixed80(entry[12], entry[13], entry[17], entry[18:20], pieces)
    raise ValueError('Incomplete OBJECT file')


def fixed80(flags, per_sector, size, records, data):
    count = int.from_bytes(records, 'little')
    if flags & 0x83 or per_sector != 3 or size != 80:
        raise ValueError('Expected DISPLAY FIXED 80 records')
    if not count or len(data) < ((count-1)//3)*256 + (1+(count-1)%3)*80:
        raise ValueError('Truncated OBJECT')
    # Three 80-byte records per 256-byte sector. Ignore the unused 16 bytes.
    return b''.join(data[i:i+240] for i in range(0,len(data),256))[:80*count]


def assembled_banks(path):
    raw = path.read_bytes()
    if raw.startswith(b'\x07TIFILES'):
        raw = fixed80(raw[10], raw[11], raw[13], raw[14:16], raw[128:])
    elif raw[13:16] == b'DSK':
        raw = disk_object(raw)
    banks = []
    # Each HEADER starts at >6000. GPU instructions use their execution
    # addresses. ANIM is now assembled at its actual cartridge address.
    gpu = [(0x6000,0x6040,0), (0x2400,0x3800,64),
           (0x7440,0x7bc0,64+5120), (0x3e20,0x4000,64+7040)]
    for addr, value in words(raw, path):
        if addr == 0x6000:
            if len(banks) >= 30:
                raise ValueError('Too many cartridge banks')
            banks.append(bytearray(8192))
            last = -2
            if len(banks) == 4:
                segments = [0]*4
        if not banks:
            raise ValueError('Use the combined object assembled from MAIN')
        layout = gpu if len(banks) == 4 else [(0x6000,0x8000,0)]
        if len(banks)==4 and 0xa000 <= addr < 0xa780:
            # Compatibility with the earlier local preview's animation tag.
            addr = 0x7440 + addr - 0xa000
        for part,(low,high,start) in enumerate(layout):
            if low <= addr < high and addr % 2 == 0:
                offset = start + addr - low
                break
        else:
            raise ValueError(f'Address >{addr:04X} outside bank {len(banks)-1}')
        if offset <= last:
            raise ValueError('Overlapping object data')
        if len(banks) == 4:
            segments[part] += 2
        banks[-1][offset:offset+2] = value.to_bytes(2,'big')
        last = offset
    if len(banks) != 30:
        raise ValueError(f'Expected 30 banks from MAIN, got {len(banks)}')
    if segments[0] != 64 or segments[2] != 1920 or not min(segments):
        raise ValueError('Incomplete GPU program or animation')
    if banks[0][:2] != b'\xaa\x01' or any(b[:64] != banks[0][:64] for b in banks):
        raise ValueError('Missing or inconsistent cartridge headers')
    return banks


def main_object(path):
    banks = assembled_banks(path)
    return b''.join(banks + [banks[0], banks[0]])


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

def save_input(path, match_release=False):
    # SAVELARGE 0.1 mode B writes a copy of bank zero in the final bank.
    # v0.2.1 also needs the same bytes in the next-to-last bank.
    banks = assembled_banks(path)
    if match_release:
        banks.append(banks[0])
    data = b''.join(banks)
    header = bytearray(128)
    header[:8] = b'\x07TIFILES'
    header[8:10] = (len(data)//256).to_bytes(2, 'big')
    header[10:14] = bytes([0, 2, 0, 128])
    header[14:16] = (len(data)//128).to_bytes(2, 'little')
    header[16:26] = b'KINETIC   '
    return bytes(header) + data


if __name__ == '__main__':
    args = sys.argv[1:]
    match_release = args[:1] == ['--savelarge-021']
    native = match_release or args[:1] == ['--savelarge']
    if native:
        args = args[1:]
    if len(args) > 2 or args[:1] in (['-h'], ['--help']):
        sys.exit('Usage: python pack.py [--savelarge | --savelarge-021] [OBJECT-or-disk [output]]')
    # With no arguments use the TI assembly included in the download.
    # Give an explicit filename to pack edits or an older object directory.
    folder = Path(args[0]) if args else Path(__file__).resolve().parent/'Test'/'Assembled.dsk'
    if not args and not folder.is_file():
        sys.exit('Supply OBJECT or the disk you saved after assembling MAIN.')
    target = Path(args[1]) if len(args) > 1 else Path('KINETIC' if native else 'KINETIC8.bin')
    try:
        if target.resolve() == folder.resolve():
            raise ValueError('Choose a different output filename')
        if native:
            image = save_input(folder, match_release)
        else:
            image = cartridge(folder) if folder.is_dir() else main_object(folder)
    except (OSError, ValueError) as exc:
        sys.exit(f'Cannot pack cartridge: {exc}')
    target.write_bytes(image)
    if native:
        print(f'{target}: {(len(image)-128)//1024} KiB DIS/FIX 128 plus TIFILES header. Use SAVELARGE mode B.')
    else:
        print(f'Packed {len(image)} bytes into {target}')
