#!/usr/bin/env python3
from pathlib import Path
from urllib.request import Request,urlopen
import sys
URL="https://nnty.fun/downloads/music/ftp.modland.com/pub/modules/Screamtracker%203/Purple%20Motion/starshine.s3m"
out=Path(__file__).with_name("music.s3m")
req=Request(URL,headers={"User-Agent":"ShockScene/1.1"})
try:
    data=urlopen(req,timeout=30).read()
except Exception as e:
    print(f"download failed: {e}",file=sys.stderr); raise SystemExit(1)
if len(data)<96 or data[44:48]!=b"SCRM":
    print("download did not validate as S3M (missing SCRM signature)",file=sys.stderr); raise SystemExit(2)
out.write_bytes(data)
print(f"installed {out} ({len(data)} bytes)")
