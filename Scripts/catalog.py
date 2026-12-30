"""Build offline draft translations using Argos models and CTranslate2."""
import concurrent.futures, json, re, subprocess, zipfile
from pathlib import Path

languages = "fr es de it pb nl pl ar hi ja ko zh zt tr id sv".split()
codes = {"pb":"pt-BR", "zh":"zh-Hans", "zt":"zh-Hant"}
cache = Path.home()/".local/share/argos-translate/packages"
cache.mkdir(parents=True, exist_ok=True)

def fetch(lang):
    for folder in cache.glob("*en_"+lang+"*"):
        if (folder/"model/model.bin").exists() and any(folder.glob("*.model")):
            return folder
    url = next(row["links"][0] for row in index if row["from_code"]=="en" and row["to_code"]==lang)
    archive=cache/(lang+".zip")
    subprocess.run(["curl.exe","--retry","3","-fsSL",url,"-o",str(archive)],check=True)
    with zipfile.ZipFile(archive) as z:
        for member in z.namelist():
            if "/model/" in member or member.endswith(".model"):
                z.extract(member,cache)
    archive.unlink()
    return next(f for f in cache.glob("*en_"+lang+"*") if (f/"model/model.bin").exists())

def generate(lang, folder, keys):
    import ctranslate2, sentencepiece
    model=ctranslate2.Translator(str(folder/"model"),compute_type="int8",intra_threads=3)
    if (folder/"sentencepiece.model").exists():
        sp=sentencepiece.SentencePieceProcessor(model_file=str(folder/"sentencepiece.model"))
        encode=lambda s: sp.encode(s,out_type=str)
        decode=lambda tokens: "".join(tokens).replace("▁"," ").strip()
    else:
        from subword_nmt.apply_bpe import BPE
        from sacremoses import MosesTokenizer, MosesDetokenizer
        bpe=BPE(open(folder/"bpe.model",encoding="utf8"))
        mt=MosesTokenizer(lang="en")
        md=MosesDetokenizer(lang=lang)
        encode=lambda s:bpe.process_line(mt.tokenize(s,return_str=True)).split()
        decode=lambda tokens:md.detokenize(" ".join(tokens).replace("@@ ","").split())
    result=model.translate_batch([encode(k) for k in keys],beam_size=2,max_batch_size=16,max_decoding_length=95)
    return {k:decode(r.hypotheses[0]) or k for k,r in zip(keys,result)}

if __name__=="__main__":
    keys=sorted(set(re.findall(r'L\("([^"]+)"\)',"\n".join(p.read_text(encoding="utf8") for p in Path("CoinBriefAI").rglob("*.swift")))) |
                {"Language","System default","Read aloud","Stop reading","Voice unavailable","Reading voice","Automatic","DeFi","Offline","All","Read saved summary","Policy"})
    out=Path("CoinBriefAI/Resources/Translations.json")
    data=json.loads(out.read_text(encoding="utf8")) if out.exists() else {}
    data["en"]={k:k for k in keys}
    index=json.loads(subprocess.check_output(["curl.exe","-fsSL","https://raw.githubusercontent.com/argosopentech/argospm-index/main/index.json"]))
    with concurrent.futures.ThreadPoolExecutor(4) as pool:
        jobs={l:pool.submit(fetch,l) for l in languages}
        for lang,job in jobs.items():
            code=codes.get(lang,lang)
            previous = data.get(code,{})
            missing = [key for key in keys if key not in previous]
            if missing:
                previous.update(generate(lang,job.result(),missing))
            data[code]={k:previous[k] for k in keys}
    for source in ["terms","source-copy"]:
        rows=[r.split("|") for r in Path(f"Scripts/{source}.tsv").read_text(encoding="utf8").splitlines()]
        for code,*values in rows:
            data[code].update(dict(zip(rows[0][1:],values,strict=True)))
    data["tr"].update(dict(Official="Resmî",Risk="Risk",Website="Web sitesi",Classification="Sınıflandırma",Developing="Gelişiyor",Exchange="Borsa",High="Yüksek",Market="Piyasa",Reports="Raporlar",Standard="Standart",Trust="Güven"))
    data["ko"].update(dict(Edition="발행판",Figure="인물"))
    data["zh-Hant"].update({"Briefing unavailable":"無法載入簡報","Cautious":"謹慎","Live, chosen sources":"自選即時來源"})
    import store_terms
    store_terms.apply(data)
    for code,entries in data.items():
        entries["min"]="min" if code=="sv" else entries["min"]
        for key,value in entries.items():
            value=re.sub(r"(.{2,}?)\1{2,}$",r"\1",value.strip())
            entries[key]=value
            assert value and "<unk>" not in value and len(value)<len(key)*4+25,(code,key,value)
        assert set(entries)==set(keys)
        print(code,len(keys))
    out.write_text(json.dumps(data,ensure_ascii=False,indent=2)+"\n",encoding="utf8")
