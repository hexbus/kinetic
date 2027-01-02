"""Cartridge transport for JS99'er. Keep TI file data separate from disk metadata."""
from pathlib import Path
import argparse
import struct

# 80 tracks x 2 sides x 36 sectors. JS99'er uses four sectors per
# allocation unit and per cluster at this size. For Generic FDC only.
SECTORS = 5760


def blank():
    d = bytearray(SECTORS * 256)
    d[:10] = b"SLWORK    "
    d[10:20] = struct.pack(">HB3scBBB", SECTORS, 36, b"DSK", b" ", 80, 2, 3)
    d[56] = 1
    d[236:256] = bytes([255]) * 20
    return d


def pack(data):
    if not 0 < len(data) <= 1048576:
        raise ValueError("input must be 1 byte through 1 MiB")
    # JS99'er reads both records in the final sector. Do not introduce
    # zero bytes into the unused portion of a cartridge bank.
    data = data + b"\xff" * (-len(data) % 256)
    n = len(data) // 256
    d = blank()
    d[:10] = b"SLINPUT   "
    d[256:258] = b"\0\x04"
    p = 4 * 256
    d[p:p+10] = b"RAW       "
    d[p+13] = 2
    struct.pack_into(">H", d, p+14, n)
    d[p+17] = 128
    struct.pack_into("<H", d, p+18, n*2)
    d[p+28:p+31] = bytes([2, ((n-1) & 15) << 4, (n-1) >> 4])
    d[2048:2048+len(data)] = data
    for au in range(2 + (n+3)//4):
        d[56+au//8] |= 1 << (au % 8)
    return d


def _read_image(d, name):
    sectors = int.from_bytes(d[10:12], "big")
    if d[13:16] != b"DSK" or len(d) != sectors*256 or sectors > 6400:
        raise ValueError("unsupported or truncated disk")
    cluster = 4 if sectors > 3200 else 1
    for i in range(256, 512, 2):
        p = int.from_bytes(d[i:i+2], "big") * 256
        if not p:
            break
        if d[p:p+10].rstrip() != name.encode("ascii"):
            continue
        n = int.from_bytes(d[p+14:p+16], "big")
        if d[p+12] & 1:
            length = (n-1)*256 + (d[p+16] or 256)
            if length <= 0 or length % 8192:
                raise ValueError("expected raw PROGRAM banks, not an E/A 5 file")
        else:
            if d[p+12] & 0x82 or d[p+17] != 128 or d[p+13] != 2:
                raise ValueError("expected DIS/FIX 128 or raw PROGRAM")
            count = int.from_bytes(d[p+18:p+20], "little")
            if not count or (count+1)//2 != n:
                raise ValueError("invalid record count")
            length = count*128
        data = bytearray()
        prev = 0
        for j in range(p+28, p+254, 3):
            start = (d[j] + ((d[j+1] & 15) << 8)) * cluster
            end = (d[j+1] >> 4) + (d[j+2] << 4) + 1
            if start < 2 or not prev < end <= n or start + end-prev > sectors:
                raise ValueError("invalid file extent")
            data.extend(d[start*256:(start+end-prev)*256])
            if end == n:
                return p, bytes(data[:length])
            prev = end
        raise ValueError("incomplete file")
    raise ValueError("file not found")


def extract(d, name):
    return _read_image(d, name)[1]


def program(d, name):
    """Return a new disk with the selected DF128 ROM marked as PROGRAM."""
    p, raw = _read_image(d, name)
    if d[p+12] & 1 or len(raw) % 8192 or len(raw) > 1048576:
        raise ValueError("expected a DIS/FIX 128 cartridge of whole banks up to 1 MiB")
    copy = bytearray(d)
    copy[p+12] |= 1
    copy[p+13] = 0
    copy[p+16:p+20] = bytes(4)
    if extract(copy, name) != raw:
        raise ValueError("PROGRAM conversion changed the ROM")
    return bytes(copy)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    cmds = parser.add_subparsers(dest="action", required=True)
    for action in ("import", "export", "program"):
        cmd = cmds.add_parser(action)
        cmd.add_argument("source", type=Path)
        if action != "import":
            cmd.add_argument("name")
        cmd.add_argument("output", type=Path)
    args = parser.parse_args()
    data = args.source.read_bytes()
    if args.action == "import":
        result = pack(data)
    else:
        convert = program if args.action == "program" else extract
        result = convert(data, args.name.upper())
    with args.output.open("xb") as f:
        f.write(result)
    print(f"{args.output}  {len(result):,} bytes")
