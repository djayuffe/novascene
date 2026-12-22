#!/usr/bin/env python3
"""Fetch the show's music from Modland into assets/music/. Files already there are kept.

  assets/fetch_music.py            all tracks
  assets/fetch_music.py --list     show the catalogue
  assets/fetch_music.py 1 4 9      only these

The music belongs to its authors. It is downloaded for playback, never committed.
"""
import pathlib, sys, time
from urllib.parse import quote
from urllib.request import Request, urlopen

BASES = ("https://ftp.modland.com/pub/modules/", "https://nnty.fun/downloads/music/ftp.modland.com/pub/modules/")
OUT = pathlib.Path(__file__).resolve().parent / "music"
S3M, MOD, XM = "Screamtracker 3", "Protracker", "Fasttracker 2"
# format, artist, file on Modland, bytes, title
TRACKS = [
    (S3M, "Purple Motion", "starshine.s3m", 299411, "Starshine"),
    (MOD, "Captain", "space_debris.mod", 347582, "Space Debris"),
    (XM, "Elwood", "deadlock.xm", 505489, "Dead Lock"),
    (MOD, "Jester", "elysium.mod", 129430, "Elysium"),
    (S3M, "Skaven", "catch that goblin!!.s3m", 481939, "Catch That Goblin"),
    (MOD, "Lizardking", "l.k's doskpop.mod", 158438, "Doskpop"),
    (S3M, "Necros", "point of departure.s3m", 443136, "Point of Departure"),
    (S3M, "Purple Motion", "satellite one.s3m", 39778, "Satellite One"),
    (XM, "Jogeir Liljedahl", "imaginary voyage.xm", 975279, "Imaginary Voyage"),
    (MOD, "Jester", "stardust memories.mod", 153676, "Stardust Memories"),
    (S3M, "Skaven", "ice frontier.s3m", 235521, "Ice Frontier"),
    (XM, "Radix", "rainy summerdays.xm", 20005, "Rainy Summerdays"),
    (MOD, "Captain", "beyond music.mod", 402166, "Beyond Music"),
    (XM, "Elwood", "sweet dreams.xm", 700313, "Sweet Dreams"),
    (S3M, "Necros", "mechanism eight.s3m", 745436, "Mechanism Eight"),
    (MOD, "Lizardking", "trans atlantic.mod", 315418, "Trans Atlantic"),
]

def valid(data, fmt, size):
    magic = {S3M: data[44:48] == b"SCRM", XM: data[:17] == b"Extended Module: ",
             MOD: data[1080:1084] in (b"M.K.", b"M!K!", b"FLT4", b"4CHN", b"6CHN", b"8CHN")}[fmt]
    return magic and len(data) == size

def main(args):
    if "--list" in args:
        for i, (fmt, artist, _, size, title) in enumerate(TRACKS, 1):
            print(f"{i:2}  {artist} - {title}  ({fmt}, {size // 1024} KiB)")
        return 0
    try:
        want = {int(a) for a in args} or set(range(1, len(TRACKS) + 1))
    except ValueError:
        print(__doc__, file=sys.stderr); return 2
    OUT.mkdir(exist_ok=True)
    have = 0
    for i, (fmt, artist, name, size, title) in enumerate(TRACKS, 1):
        if i not in want:
            continue
        dst = OUT / f"{i:02} {artist} - {title}{pathlib.Path(name).suffix}"
        if dst.exists() and dst.stat().st_size == size:
            have += 1; continue
        why = ""
        for base in BASES:
            try:
                data = urlopen(Request(base + quote(f"{fmt}/{artist}/{name}"), headers={"User-Agent": "NovaScene/5"}), timeout=30).read(size + 1)
                if valid(data, fmt, size):
                    tmp = dst.with_suffix(".part"); tmp.write_bytes(data); tmp.replace(dst)
                    print(f"  {dst.name}"); have += 1; break
                why = "unexpected contents"
            except Exception as e:
                why = str(e)
        else:
            print(f"  skipped {artist} - {title}: {why}", file=sys.stderr)
        time.sleep(0.2)
    print(f"music: {have} of {len(want & set(range(1, len(TRACKS) + 1)))} tracks in {OUT}")
    return 0 if have else 1

if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
