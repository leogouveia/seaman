#!/usr/bin/env python3
"""Compresses a file into Mozilla's LZ4 format (mozLz40\\0 + size + LZ4 block).

Used to (re)generate test fixtures with an independent, reference LZ4
implementation (python-lz4, a binding to the official liblz4):

    python3 tool/gen_mozlz4_fixture.py test/fixtures/mozilla/search.json \
        test/fixtures/mozilla/search.json.mozlz4

`lz4.block.compress(store_size=True)` prepends the uncompressed size as a
32-bit little-endian integer, which is exactly the Mozilla header after the
magic.
"""
import sys

import lz4.block

MAGIC = b"mozLz40\0"


def main() -> None:
    source, target = sys.argv[1:3]
    with open(source, "rb") as f:
        data = f.read()
    with open(target, "wb") as f:
        f.write(MAGIC + lz4.block.compress(data, store_size=True))


if __name__ == "__main__":
    main()
