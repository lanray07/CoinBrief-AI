"""Check catalogue completeness independently of the translation toolchain."""
import json, plistlib, re, unicodedata
import store_terms
from pathlib import Path

resources = Path("CoinBriefAI/Resources")
catalog = json.loads((resources/"Translations.json").read_text(encoding="utf8"))
expected={code:dict(table) for code,table in catalog.items()}
store_terms.apply(expected)
assert expected == catalog, "Apply Scripts/store_terms.py to restore reviewed store vocabulary"
bundle = plistlib.loads((resources/"Info.plist").read_bytes())["CFBundleLocalizations"]
rows = [line.split("|") for line in Path("Scripts/gallery.tsv").read_text(encoding="utf8").splitlines()]
def language(code):
    if code.startswith(("pt-", "zh-")):
        return code
    return "nb" if code == "no" else code.split("-")[0]
assert len(rows) == len({r[0] for r in rows}) == 50
assert all(len(r)==4 and all(r) for r in rows)
assert len(bundle) == len(catalog) == 45
assert set(bundle) == set(catalog) == {language(r[0]) for r in rows}
keys = set(catalog["en"])
used = {key for file in Path("CoinBriefAI").rglob("*.swift")
        for key in re.findall(r'L\("([^"]+)"\)',file.read_text(encoding="utf8"))}
assert used <= keys, used-keys
for code, table in catalog.items():
    assert set(table)==keys, code
    for key,value in table.items():
        assert not re.search(r"&\s*\w+\s*;|(.{2,}?)\1{2,}",value), (code,key)
        assert value.strip() and not re.search(r"<unk>|@ (?:item|action|info)|City name|\ufffd",value), (code,key)
        if key.startswith("Payment is charged"):
            digits = "".join(str(unicodedata.decimal(c)) for c in value if c.isdecimal())
            assert "24" in digits, (code,value)
print(len(rows),"store locales;", len(catalog),"interface locales;",len(keys),"keys;",len(used),"literal references")
