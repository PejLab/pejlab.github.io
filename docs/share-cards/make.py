from playwright.sync_api import sync_playwright
import os
VERSION = "v2"  # bump when cards change, so LinkedIn and others fetch the new image
cards = {
 "hiring-data-scientist": ("Data Scientist", "$110k–$165k", "pejlab.org/join-us/data-scientist"),
 "hiring-senior-data-scientist": ("Senior Data Scientist", "$133k–$199k", "pejlab.org/join-us/senior-data-scientist"),
 "hiring-join-us": ("Data Scientist <span class=amp>&amp;</span><br>Senior Data Scientist", "$110k–$199k", "pejlab.org/join-us"),
}
tpl = open("card.html").read()
with sync_playwright() as p:
    b = p.chromium.launch(); pg = b.new_page(viewport={"width":1200,"height":630})
    for name,(title,pay,url) in cards.items():
        html = tpl.replace("{{TITLE}}",title).replace("{{PAY}}",pay).replace("{{URL}}",url).replace("{{SMALL}}", "small" if "&amp;" in title else "")
        open(f"{name}.html","w").write(html)
        pg.goto(f"file://{os.getcwd()}/{name}.html"); pg.wait_for_timeout(200)
        pg.screenshot(path=f"../../assets/images/share/{name}-{VERSION}.png")
    b.close()
