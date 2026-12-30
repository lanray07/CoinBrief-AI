"""Validate store listings and the assembled device galleries for one release."""
import csv
import hashlib
import sys
from pathlib import Path

headlines = list(csv.reader(Path("Scripts/gallery.tsv").read_text(encoding="utf8").splitlines(),delimiter="|"))
with Path("Docs/LocalizedListings.tsv").open(encoding="utf8",newline="") as stream:
    rows=list(csv.DictReader(stream,delimiter="\t"))
assert len(rows)==len(headlines)==50
assert len({r["Locale"] for r in rows})==50
assert {r["Locale"] for r in rows}=={h[0] for h in headlines}
notes=list(csv.reader(Path("Docs/WhatsNew-1.1.tsv").read_text(encoding="utf8").splitlines(),delimiter="\t"))
assert len(notes)==50 and {lang for lang,_ in notes}=={h[0] for h in headlines}
assert all(0<len(note.strip())<=4000 for _,note in notes)
for row in rows:
    assert all(s and s.strip() and "\ufffd" not in s for s in row.values()),row["Locale"]
    assert len(row["Subtitle"])<=30 and len(row["Keywords"].encode())<=100,row["Locale"]
    assert len(row["Description"])<=4000,row["Locale"]
print("50 complete listing drafts; locale sets match")
if len(sys.argv)==1:
    raise SystemExit("Supply gallery directory or --listings-only")
if sys.argv[1]=="--listings-only":
    raise SystemExit(0)

from PIL import Image, ImageStat
root=Path(sys.argv[1])
for row in rows:
    for device,size in {"iPad":(2064,2752),"iPhone":(1320,2868)}.items():
        folder=root/row["Locale"]/device
        hashes=set()
        for name in ["01-Sources","02-Profile","03-Trust"]:
            path=folder/(name+".png")
            with Image.open(path) as im:
                assert im.format=="PNG" and im.size==size and im.mode=="RGB",path
                im.thumbnail((160,320))
                body=im.crop((im.width//6,im.height//3,im.width*5//6,im.height*9//10))
                assert max(ImageStat.Stat(body).stddev)>3,path
                hashes.add(hashlib.sha256(body.tobytes()).digest())
        assert len(hashes)==3,folder
print("300 correctly sized opaque screenshots; distinct nonblank UI per set")
