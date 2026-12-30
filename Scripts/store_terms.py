from pathlib import Path
import json

def apply(data):
    rows=[line.split("|") for line in Path("Scripts/store-terms.tsv").read_text(encoding="utf8").splitlines()]
    for lang,*values in rows[1:]:
        d=data[lang]
        d.update(dict(zip(rows[0][1:],values,strict=True)))
        d["Pro is active."]=d["Pro active"]
        d["Trust"]=d["Trust Centre"]
        d["Public Record"]=d["Public record"]
        d["Legal And Safety"]=d["Legal and Safety"]
    corrections={
        "es":{"Legal and Safety":"Información legal y seguridad","Research Queue":"Lista de investigación","Research guardrail":"Límite de investigación","Saved Research":"Investigaciones guardadas","Sentiment":"Sentimiento","Standard Apple EULA":"Licencia estándar de Apple"},
        "de":{"Source Desk":"Quellenübersicht"},
        "ar":{"No trading, exchange, custody, staking, lending, price targets, portfolio management, investment advice, or buy/sell/hold recommendations.":"لا نقدّم خدمات التداول أو التبادل أو الحفظ أو التحصيص أو الإقراض أو إدارة المحافظ، ولا أسعاراً مستهدفة أو نصائح استثمارية أو توصيات بالشراء أو البيع أو الاحتفاظ.","Regulatory and institutional updates from primary sources.":"مستجدات الجهات التنظيمية والمؤسسات من مصادرها الأصلية.","The URL is not a supported RSS or Atom feed.":"الرابط لا يشير إلى خلاصة RSS أو Atom مدعومة."},
        "tr":{"Open original source":"Asıl kaynağı aç","Sentiment":"Duygu","Share story source":"Haber kaynağını paylaş","Source update":"Kaynak güncellemesi","Source-backed":"Kaynaklı","Syndicated feed":"Haber akışı","Verification":"Doğrulama"},
        "id":{"Evening brief":"Ringkasan malam","Refresh briefing":"Perbarui ringkasan"},
        "sv":{"Loading briefing story":"Läser in artikel","Refresh briefing":"Uppdatera översikten","Saved Research":"Sparat material","Sentiment":"Stämningsläge","Share story source":"Dela artikelns källa","Standard Apple EULA":"Apples standardlicens"},
        "cs":{"Source Library":"Knihovna zdrojů","What we do not do":"Co neděláme","Start Briefing":"Otevřít přehled","Official":"Oficiální"},
        "da":{"Privacy Policy":"Privatlivspolitik","Standard Apple EULA":"Apples standardlicens"},
        "fi":{"Standard Apple EULA":"Applen vakiolisenssi","Start Briefing":"Avaa katsaus"},
        "he":{"Notifications":"התראות","Published":"פורסם","Publisher":"מפרסם","Enabled":"פעילים","Public record":"רשומה ציבורית","Start Briefing":"פתיחת התקציר"},
        "hu":{"What we do not do":"Amit nem teszünk","Standard Apple EULA":"Az Apple szabványos licencszerződése","Start Briefing":"Összefoglaló megnyitása"},
        "ms":{"Research":"Penyelidikan","Official":"Rasmi","Public record":"Rekod awam","Website":"Laman web"},
        "nb":{"Public record":"Offentlig dokument","Standard Apple EULA":"Apples standardlisens"},
        "pt-PT":{"Official":"Oficial","Research":"Investigação","Website":"Site"},
        "ro":{"Standard Apple EULA":"Licența standard Apple"},
        "sl":{"Standard Apple EULA":"Standardna licenca Apple"},
        "uk":{"Official":"Офіційне джерело","Enabled":"Увімкнено","Start Briefing":"Відкрити зведення"},
        "vi":{"Website":"Trang web","Enabled":"Đã bật"},
        "ca":{"Start Briefing":"Obre el resum"},
        "or":{"Official":"ଆଧିକାରିକ"},
        "pa":{"Official":"ਅਧਿਕਾਰਤ"},
        "gu":{"Public record":"જાહેર નોંધ"},
    }
    for code,entries in corrections.items():
        assert entries.keys() <= data["en"].keys()
        data[code].update(entries)
        data[code]["Public Record"]=data[code]["Public record"]
        data[code]["Legal And Safety"]=data[code]["Legal and Safety"]
    for line in Path("Scripts/trust.tsv").read_text(encoding="utf8").splitlines():
        lang, summaries, labels, limits = line.split("|")
        data[lang].update({"Source-backed summaries":summaries,"Verification labels":labels,"Automation limits":limits})

if __name__=="__main__":
    path=Path("CoinBriefAI/Resources/Translations.json")
    data=json.loads(path.read_text(encoding="utf8"))
    apply(data)
    path.write_text(json.dumps(data,ensure_ascii=False,indent=2)+"\n",encoding="utf8")
