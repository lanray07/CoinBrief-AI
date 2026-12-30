"""Merge offline draft files into the localisation QA branch, not a signed build."""
import json, re, sys, plistlib
import store_terms
from pathlib import Path

root=Path(sys.argv[1])
resources=Path("CoinBriefAI/Resources")
out=resources/"Translations.json"
data=json.loads(out.read_text(encoding="utf8"))
def read(file):
    return json.loads(file.read_text(encoding="utf8"))
rows=[r.split("|") for r in Path("Scripts/navigation.tsv").read_text(encoding="utf8").splitlines()]
for code,*values in rows[1:]:
    src=root/(code+"-indic.json")
    if not src.exists():
        src=root/(code.split("-")[0]+".json")
    table=read(src)
    for k,v in table.items():
        v=re.sub(r"@ (item|action|info).*","",v)
        v=re.sub(r"(?i)\b([^\W\d_]+)(?: +\1)+\b",r"\1",v)
        table[k]=v.strip().replace("Appleपल","Apple")
    table.update(dict(zip(rows[0][1:],values,strict=True)))
    data[code]=table
data["hr"]=read(Path("Scripts/hr.json"))
data["ca"].update({"Cautious":"Prudent","Routine":"Habitual","Source Desk":"Tauler de fonts",
                   "Research guardrail":"Límit de la recerca","Automatically tagged":"Etiquetat automàticament",
                   "Refresh briefing":"Actualitza el resum","Weekly":"Setmanal"})
data["el"]["Setup"]="Ρύθμιση"
data["he"].update({"Cautious":"זהיר","Sentiment":"מגמה"})
data["ms"].update({"Allow Notifications":"Benarkan pemberitahuan","Evidence record":"Rekod bukti","Setup":"Persediaan","min":"min"})
for lang,disclaimer in {
    "ur":"CoinBrief AI صرف خبریں، تعلیم اور تحقیق فراہم کرتا ہے۔ یہ مالیات، سرمایہ کاری، قانون، ٹیکس، اکاؤنٹنگ، تجارت، بروکریج، تحویل، تبادلے، قرض یا اسٹیکنگ کے بارے میں مشورہ نہیں دیتا۔",
    "bn":"CoinBrief AI কেবল সংবাদ, শিক্ষা ও গবেষণার জন্য। এটি অর্থ, বিনিয়োগ, আইন, কর, হিসাবরক্ষণ, লেনদেন, ব্রোকারেজ, হেফাজত, বিনিময়, ঋণ বা স্টেকিং সংক্রান্ত পরামর্শ দেয় না।",
    "ms":"CoinBrief AI hanya menyediakan berita, pendidikan dan penyelidikan. Tiada nasihat kewangan, pelaburan, undang-undang, cukai, perakaunan, dagangan, pembrokeran, penjagaan aset, pertukaran, pinjaman atau staking diberikan."
}.items():
    data[lang][next(k for k in data["en"] if k.startswith("CoinBrief AI provides"))]=disclaimer
data["ur"][next(k for k in data["en"] if k.startswith("No trading,"))]="تجارت، تبادلہ، تحویل، اسٹیکنگ، قرض، قیمت کے اہداف، پورٹ فولیو کا انتظام، سرمایہ کاری کا مشورہ یا خریدنے، بیچنے یا رکھنے کی سفارشات فراہم نہیں کی جاتیں۔"
def replace(prefix, changes):
    key, = [k for k in data["en"] if k.startswith(prefix)]
    for lang,value in changes.items():
        data[lang][key]=value
replace("No trading,",{
    "zh-Hant":"不提供交易、兌換、託管、質押、借貸、目標價格、投資組合管理、投資建議或買入、賣出、持有的建議。",
    "bn":"লেনদেন, বিনিময়, হেফাজত, স্টেকিং, ঋণ, লক্ষ্যমূল্য, পোর্টফোলিও ব্যবস্থাপনা, বিনিয়োগ পরামর্শ বা কেনা, বেচা কিংবা ধরে রাখার সুপারিশ করা হয় না।",
    "ca":"No oferim negociació, intercanvi, custòdia, staking, préstecs, preus objectiu, gestió de carteres, assessorament financer ni recomanacions de compra, venda o manteniment.",
    "he":"אין שירותי מסחר, המרה, משמורת, סטייקינג, הלוואות, מחירי יעד, ניהול תיקים, ייעוץ השקעות או המלצות לקנייה, למכירה או להחזקה.",
    "ms":"Tiada dagangan, pertukaran, penjagaan aset, staking, pinjaman, sasaran harga, pengurusan portfolio, nasihat pelaburan atau cadangan untuk membeli, menjual atau memegang aset."
})
replace("CoinBrief AI is informational",{"ar":"يوفّر CoinBrief AI معلومات فقط، ولا يقدّم نصائح مالية أو إشارات تداول أو أسعاراً مستهدفة أو خدمات الوساطة أو الحفظ أو التبادل أو الإقراض أو التحصيص."})
replace("Informational research only",{"ar":"للبحث والاطّلاع فقط. لا يقدّم CoinBrief AI نصائح مالية أو إشارات تداول أو أسعاراً مستهدفة أو خدمات الوساطة أو الحفظ أو التبادل."})
replace("Briefings are assembled",{
    "ca":"Tria les fonts del resum. Cada notícia conserva l’editor, la data i l’enllaç original.",
    "he":"התקציר מבוסס על העדכונים שבחרת. לכל פריט מצורפים שם המפרסם, מועד הפרסום וקישור למקור.",
    "ms":"Pilih sumber untuk ringkasan anda. Setiap berita menyertakan penerbit, masa terbitan dan pautan asal.",
    "bn":"আপনার বাছাই করা ফিড থেকে সারাংশ তৈরি হয়। প্রতিটি খবরে প্রকাশক, প্রকাশের সময় ও মূল লিঙ্ক থাকে।",
    "ur":"خلاصے آپ کے منتخب کردہ ذرائع سے تیار ہوتے ہیں۔ ہر خبر کے ساتھ ناشر، اشاعت کا وقت اور اصل لنک موجود ہے۔"
})
store_terms.apply(data)
assert all(set(t)==set(data["en"]) for t in data.values())
out.write_text(json.dumps(data,ensure_ascii=False,indent=2)+"\n",encoding="utf8")
info=resources/"Info.plist"
plist=plistlib.loads(info.read_bytes())
plist["CFBundleLocalizations"]=list(data)
info.write_bytes(plistlib.dumps(plist,sort_keys=False))
