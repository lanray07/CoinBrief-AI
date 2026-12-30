"""Render HTML store compositions from matching simulator captures using Edge."""
import sys, struct, html, base64, json, shutil
from pathlib import Path
from playwright.sync_api import sync_playwright

sizes = {"iPhone": (1320,2868), "iPad": (2064,2752)}
screens = ["Sources", "Profile", "Trust"]
def app_code(locale):
    if locale.startswith(("pt-", "zh-")):
        return locale
    return "nb" if locale == "no" else locale.split("-")[0]

def unpack(source, device):
    for test in json.loads((source/"manifest.json").read_text(encoding="utf8")):
        for item in test["attachments"]:
            name = item["suggestedHumanReadableName"].split("_")[0]
            if name.rsplit("-",1)[-1] in screens and not item["isAssociatedWithFailure"]:
                assert item["deviceName"].startswith(device)
                target = source/device/(name+".png")
                target.parent.mkdir(exist_ok=True,parents=True)
                shutil.copyfile(source/item["exportedFileName"],target)

def render(page, src, target, locale, title, index, device):
    w,h = sizes[device]
    with src.open("rb") as f:
        assert struct.unpack(">II",f.read(24)[16:]) == (w,h), src
    page.set_viewport_size({"width":w,"height":h})
    image = base64.b64encode(src.read_bytes()).decode()
    colour = ["#61efd2","#ffdf76","#a2d9ff"][index]
    page.set_content(f"""<!doctype html><html lang="{locale}">
    <style>
    body{{margin:0;background:#081e2b;color:white;font-family:'Segoe UI',system-ui,sans-serif;text-align:center}}
    header{{height:24vh;display:flex;flex-direction:column;justify-content:center;align-items:center;gap:1.2vh}}
    b{{font-size:1.85vh;color:{colour};font-weight:600}}
    h1{{margin:0;width:92%;font-size:5.1vh;line-height:1.23;text-wrap:balance}}
    img{{display:block;width:100%;border-radius:inherit}}
    main{{margin:auto;width:{86 if device=='iPhone' else 90}%;border:0.55vh solid {colour};border-radius:3vh;overflow:hidden}}
    </style><header><b>CoinBrief AI &nbsp; / &nbsp; 0{index+1}</b>
    <h1 dir="auto">{html.escape(title)}</h1></header>
    <main><img src="data:image/png;base64,{image}"></main></html>""",wait_until="domcontentloaded")
    page.evaluate("""async () => {
      await document.images[0].decode();
      await document.fonts.ready;
      const el=document.querySelector('h1');
      let size=parseFloat(getComputedStyle(el).fontSize);
      while(el.scrollWidth>el.clientWidth || el.offsetHeight>innerHeight*.14){
        if(--size<innerHeight*.028) throw Error(el.innerText);
        el.style.fontSize=size+'px';
      }
    }""")
    target.parent.mkdir(exist_ok=True,parents=True)
    page.screenshot(path=str(target))

if __name__ == "__main__":
    source, dest = map(Path, sys.argv[1:3])
    devices = [d for d in sizes if d in sys.argv] or list(sizes)
    if (source/"manifest.json").exists():
        assert len(devices)==1
        unpack(source,devices[0])
    missing = []
    count = 0
    with sync_playwright() as pw:
        browser = pw.chromium.launch(channel="msedge" if sys.platform=="win32" else None)
        page = browser.new_page()
        for line in Path("Scripts/gallery.tsv").read_text(encoding="utf8").splitlines():
            locale,*titles = line.split("|")
            for device in devices:
                for i,(screen,title) in enumerate(zip(screens,titles,strict=True)):
                    src = source/device/f"{app_code(locale)}-{screen}.png"
                    if not src.exists():
                        missing.append(str(src))
                        continue
                    render(page,src,dest/locale/device/f"0{i+1}-{screen}.png",locale,title,i,device)
                    count += 1
        browser.close()
    print(count,"rendered;",len(missing),"missing")
    if missing and "--partial" not in sys.argv:
        raise SystemExit(missing[0])
