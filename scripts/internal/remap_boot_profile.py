#!/usr/bin/env python3
"""Rebuild the ART boot image profile for the jars that ended up in the ROM.

A profile refers to classes and methods by their index in one exact dex file and stores
that file's checksum. Every rebuilt framework jar gets new checksums and indexes, and ART
then silently ignores the profile for it: the framework runs in the interpreter. This maps
every entry by name from the stock jars to the jars in the work dir. Inline caches are tied
to exact code offsets, so they are kept only for dex files that did not change.
"""

import argparse
import os
import struct
import sys
import zipfile
import zlib

MAGIC = b"pro\0"
BOOT_VERSION = b"016\0"
DEX_FILES, EXTRA_DESCRIPTORS, CLASSES, METHODS = range(4)
FLAG_HOT = 1


class Dex:
    def __init__(self, data, crc):
        self.data = data
        self.crc = crc
        (self.n_strings, self.o_strings, self.n_types, self.o_types, _, self.o_protos,
         _, _, self.n_methods, self.o_methods, n_defs, o_defs) = struct.unpack_from("<12I", data, 0x38)
        self.types = [self._string(struct.unpack_from("<I", data, self.o_types + 4 * i)[0])
                      for i in range(self.n_types)]
        self.type_ids = {name: i for i, name in enumerate(self.types)}
        self.defined = {self.types[struct.unpack_from("<I", data, o_defs + 32 * i)[0]] for i in range(n_defs)}
        self._protos = {}
        self._method_ids = None

    def _string(self, index):
        pos = struct.unpack_from("<I", self.data, self.o_strings + 4 * index)[0]
        while self.data[pos] & 0x80:
            pos += 1
        pos += 1
        return self.data[pos:self.data.index(b"\0", pos)]

    def _proto(self, index):
        if index not in self._protos:
            _, ret, params = struct.unpack_from("<3I", self.data, self.o_protos + 12 * index)
            args = ()
            if params:
                count = struct.unpack_from("<I", self.data, params)[0]
                args = struct.unpack_from("<%dH" % count, self.data, params + 4)
            self._protos[index] = (self.types[ret], tuple(self.types[a] for a in args))
        return self._protos[index]

    def method(self, index):
        cls, proto, name = struct.unpack_from("<HHI", self.data, self.o_methods + 8 * index)
        return self.types[cls], self._string(name), self._proto(proto)

    @property
    def method_ids(self):
        if self._method_ids is None:
            self._method_ids = {self.method(i): i for i in range(self.n_methods)}
        return self._method_ids


def load_jar(path):
    with zipfile.ZipFile(path) as jar:
        result = {}
        for info in jar.infolist():
            if info.filename.startswith("classes") and info.filename.endswith(".dex"):
                result[info.filename] = Dex(jar.read(info), info.CRC)
        return result


def key_parts(key):
    jar, _, inner = key.partition("!")
    return jar, inner or "classes.dex"


def make_key(jar, inner):
    return jar if inner == "classes.dex" else jar + "!" + inner


class Profile:
    """dexes: key -> [crc, type count, method count, {class index}, {flag: {method index}},
    {method index: (inline cache count, raw inline caches)}]"""

    def __init__(self):
        self.dexes = {}
        self.extra = []

    def entry(self, key, crc, types, methods):
        return self.dexes.setdefault(key, [crc, types, methods, set(), {}, {}])

    @classmethod
    def parse(cls, raw):
        if raw[:8] != MAGIC + BOOT_VERSION:
            raise ValueError("not a boot image profile")
        sections = {}
        for i in range(struct.unpack_from("<I", raw, 8)[0]):
            kind, offset, size, inflated = struct.unpack_from("<4I", raw, 12 + 16 * i)
            data = raw[offset:offset + size]
            sections[kind] = zlib.decompress(data) if inflated else data
        self = cls()
        data, pos, order = sections[DEX_FILES], 2, []
        for _ in range(struct.unpack_from("<H", data)[0]):
            crc, types, methods, length = struct.unpack_from("<IIIH", data, pos)
            pos += 14
            order.append(self.entry(data[pos:pos + length].decode(), crc, types, methods))
            pos += length
        data, pos = sections.get(EXTRA_DESCRIPTORS, b"\0\0"), 2
        for _ in range(struct.unpack_from("<H", data)[0]):
            length = struct.unpack_from("<H", data, pos)[0]
            self.extra.append(data[pos + 2:pos + 2 + length])
            pos += 2 + length
        data, pos = sections.get(CLASSES, b""), 0
        while pos < len(data):
            dex, count = struct.unpack_from("<HH", data, pos)
            pos += 4
            index = 0
            for diff in struct.unpack_from("<%dH" % count, data, pos):
                index = (index + diff) & 0xffff
                order[dex][3].add(index)
            pos += 2 * count
        data, pos = sections.get(METHODS, b""), 0
        while pos < len(data):
            dex, size, flags = struct.unpack_from("<HIH", data, pos)
            pos += 6
            end = pos + size
            pos += 2
            entry = order[dex]
            names = [1 << b for b in range(1, 16) if flags & (1 << b)]
            bits = int.from_bytes(data[pos:pos + (len(names) * entry[2] + 7) // 8], "little")
            pos += (len(names) * entry[2] + 7) // 8
            for i, flag in enumerate(names):
                part = (bits >> (i * entry[2])) & ((1 << entry[2]) - 1)
                text = bin(part)[:1:-1]
                members = {n for n, bit in enumerate(text) if bit == "1"}
                if members:
                    entry[4][flag] = members
            hot, index = set(), 0
            while flags & FLAG_HOT and pos < end:
                diff, caches = struct.unpack_from("<HH", data, pos)
                pos += 4
                index += diff
                hot.add(index)
                start = pos
                for _ in range(caches):  # dex pc, then the number of types or a marker (6, 7)
                    pos += 3 + (2 * data[pos + 2] if data[pos + 2] < 6 else 0)
                if caches:
                    entry[5][index] = (caches, data[start:pos])
            if hot:
                entry[4][FLAG_HOT] = hot
            if pos != end:
                raise ValueError("method section does not add up")
        return self

    def serialize(self):
        keys = list(self.dexes)
        dex_files = struct.pack("<H", len(keys))
        classes, methods = b"", b""
        for number, key in enumerate(keys):
            crc, n_types, n_methods, class_set, flags, caches = self.dexes[key]
            name = key.encode()
            dex_files += struct.pack("<IIIH", crc, n_types, n_methods, len(name)) + name
            if class_set:
                ordered, last = sorted(class_set), 0
                classes += struct.pack("<HH", number, len(ordered))
                for index in ordered:
                    classes += struct.pack("<H", index - last)
                    last = index
            if flags:
                names = sorted(flag for flag in flags if flag != FLAG_HOT)
                bits = bytearray((len(names) * n_methods + 7) // 8)
                for i, flag in enumerate(names):
                    for index in flags[flag]:
                        bit = i * n_methods + index
                        bits[bit // 8] |= 1 << (bit % 8)
                body = struct.pack("<H", sum(flags)) + bytes(bits)
                last = 0
                for index in sorted(flags.get(FLAG_HOT, ())):
                    count, raw = caches.get(index, (0, b""))
                    body += struct.pack("<HH", index - last, count) + raw
                    last = index
                methods += struct.pack("<HI", number, len(body)) + body
        extra = struct.pack("<H", len(self.extra))
        for name in self.extra:
            extra += struct.pack("<H", len(name)) + name
        sections = [(DEX_FILES, dex_files, False), (EXTRA_DESCRIPTORS, extra, True),
                    (CLASSES, classes, True), (METHODS, methods, True)]
        sections = [s for s in sections if s[1] and not (s[0] == EXTRA_DESCRIPTORS and not self.extra)]
        offset = 12 + 16 * len(sections)
        head, payload = MAGIC + BOOT_VERSION + struct.pack("<I", len(sections)), b""
        for kind, data, packed in sections:
            stored = zlib.compress(data, 9) if packed else data
            head += struct.pack("<4I", kind, offset + len(payload), len(stored), len(data) if packed else 0)
            payload += stored
        return head + payload


def remap(profile, stock_dir, rom_dir):
    result = Profile()
    result.extra = list(profile.extra)
    jars, mapped, lost = {}, 0, 0
    for key, entry in profile.dexes.items():
        crc, n_types, n_methods, class_set, flags, _ = entry
        jar, inner = key_parts(key)
        rom_jar = os.path.join(rom_dir, jar)
        stock_jar = os.path.join(stock_dir, jar)
        if not os.path.isfile(rom_jar):  # lives in an apex, or was removed
            result.dexes[key] = entry
            continue
        if jar not in jars:
            jars[jar] = (load_jar(stock_jar), load_jar(rom_jar))
        stock, rom = jars[jar]
        if inner in rom and rom[inner].crc == crc:
            result.dexes[key] = entry
            continue
        source = stock.get(inner)
        if source is None or source.crc != crc:
            raise ValueError("%s does not belong to the stock %s" % (key, jar))
        owner = {name: part for part, dex in rom.items() for name in dex.defined}

        def target(part):
            dex = rom[part]
            return result.entry(make_key(jar, part), dex.crc, dex.n_types, dex.n_methods)

        for index in class_set:
            name = source.types[index] if index < n_types else profile.extra[index - n_types]
            part = owner.get(name)
            if part is None and name.startswith(b"["):
                element = name.lstrip(b"[")
                part = owner.get(element, inner if inner in rom else "classes.dex")
            if part is None:
                lost += 1
                continue
            number = rom[part].type_ids.get(name)
            if number is None:
                if name not in result.extra:
                    result.extra.append(name)
                number = rom[part].n_types + result.extra.index(name)
            target(part)[3].add(number)
            mapped += 1
        for flag, indexes in flags.items():
            for index in indexes:
                method = source.method(index)
                part = owner.get(method[0])
                number = rom[part].method_ids.get(method) if part else None
                if number is None:
                    lost += 1
                    continue
                target(part)[4].setdefault(flag, set()).add(number)
                mapped += 1
    return result, mapped, lost


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--profile", required=True, help="stock boot-image.prof")
    parser.add_argument("--stock", required=True, help="stock framework directory")
    parser.add_argument("--rom", required=True, help="framework directory of the ROM")
    parser.add_argument("--output", required=True)
    args = parser.parse_args()

    with open(args.profile, "rb") as f:
        profile = Profile.parse(f.read())
    result, mapped, lost = remap(profile, args.stock, args.rom)
    if lost > (mapped + lost) // 20:
        sys.exit("ERROR: %d of %d profile entries have no match in the ROM" % (lost, mapped + lost))
    data = result.serialize()
    if Profile.parse(data).dexes != result.dexes:
        sys.exit("ERROR: the written profile does not read back")
    with open(args.output, "wb") as f:
        f.write(data)
    print("Boot profile: %d entries moved to the rebuilt jars, %d dropped" % (mapped, lost))


if __name__ == "__main__":
    main()
