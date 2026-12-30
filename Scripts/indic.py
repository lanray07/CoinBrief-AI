"""Draft Indic strings using local IndicTrans2 and restore target scripts."""
import json, sys, re
from pathlib import Path
import ctranslate2, sentencepiece

root = Path(sys.argv[1])
sys.path.append(str(root/"lib"))
from indicnlp.transliterate.unicode_transliterate import UnicodeIndicTransliterator

tags = dict(gu="guj_Gujr",kn="kan_Knda",ml="mal_Mlym",mr="mar_Deva",
            ory="ory_Orya",pa="pan_Guru",ta="tam_Taml",te="tel_Telu",bn="ben_Beng",ur="urd_Arab")
tags["or"] = tags.pop("ory")
keys=list(json.loads(Path("CoinBriefAI/Resources/Translations.json").read_text(encoding="utf8"))["en"])
model=root/"indic"
sp=sentencepiece.SentencePieceProcessor(model_file=str(model/"vocab/model.SRC"))
translator=ctranslate2.Translator(str(model),compute_type="int8",intra_threads=5)
for code,tag in tags.items():
    sentences=[["eng_Latn",tag]+sp.encode(k,out_type=str) for k in keys]
    result=translator.translate_batch(sentences,beam_size=2,max_batch_size=32,max_decoding_length=100)
    data={}
    for k,row in zip(keys,result):
        value="".join(row.hypotheses[0]).replace("▁"," ").strip()
        if code not in ("ur","mr"):
            value=UnicodeIndicTransliterator.transliterate(value,"hi",code)
        data[k]=re.sub(r" +([.,?!])",r"\1",value)
    (root/(code+"-indic.json")).write_text(json.dumps(data,ensure_ascii=False),encoding="utf8")
    print(code, data["Language"],flush=True)
