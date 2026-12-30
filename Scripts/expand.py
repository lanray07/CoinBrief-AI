"""Generate additional translation drafts outside the project, one file per language."""
import sys
import catalog as c

root = c.Path(sys.argv[1])
keys = list(c.json.loads(c.Path("CoinBriefAI/Resources/Translations.json").read_text(encoding="utf8"))["en"])
for lang in sys.argv[2:]:
    out = root / (lang + ".json")
    if out.exists():
        continue
    folder = next(p for base in [root, c.cache] for p in base.glob("*en_"+lang+"*")
                  if (p/"model/model.bin").exists() and any(p.glob("*.model")))
    values = c.generate(lang, folder, keys)
    out.write_text(c.json.dumps(values, ensure_ascii=False), encoding="utf8")
    print(lang, flush=True)
