#!/usr/bin/env python3
"""Builds the static website (English + Romanian) into docs/.

    python site/build.py --base https://anndrei1906.github.io/Multiple-Claude-Accounts/

--base is the public address: it is used for canonical links, the sitemap and social previews.
Change it when the site moves to its own domain, then upload the docs/ folder there.
"""
import argparse
import html
import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "docs")
GH = "https://github.com/anndrei1906/Multiple-Claude-Accounts"
RAW = "https://raw.githubusercontent.com/anndrei1906/Multiple-Claude-Accounts/main"
EXE = GH + "/releases/latest/download/VAL-Accounts-Setup.exe"
CMD = 'bash -c "$(curl -fsSL %s/install.sh)"' % RAW

T = {
 "en": dict(
  title="Multiple Claude accounts on one computer - VAL Accounts for Claude Desktop",
  desc="Keep your work and personal Claude accounts signed in at the same time in Claude Desktop. Free, open source panel for Windows, macOS and Linux.",
  h1="Keep every Claude account signed in",
  lead="Claude Desktop holds one account at a time. VAL Accounts opens each of yours in its own window, so work and personal stay apart and you never sign out to switch.",
  dl="Download for Windows", free="Free and open source. Version {v}.",
  other="On a Mac or Linux?", otherlink="See the install command",
  alt="VAL Accounts panel listing three Claude accounts with Switch and Open buttons",
  how="How it works",
  steps=[("Install the panel", "It takes a few seconds and needs no administrator rights."),
         ("Add an account", "Press Add account, give it a name and sign in once, on Claude's own sign-in page."),
         ("Switch with one click", "The panel shows which accounts are open and brings the right window forward. Keys 1 to 9 work too.")],
  get="Install", winh="Windows 10 and 11", winp="Run the installer. It is not code-signed yet, so Windows may show a warning: choose More info, then Run anyway.",
  machlinux="macOS and Linux", macp="Open a terminal and paste this line. The same command recognizes both systems. You need Claude Desktop and Python 3.",
  copy="Copy", copied="Copied",
  feat="What you get",
  feats=[("Separate sign-ins", "Each account has its own profile, chats and settings. Your main account stays as it is."),
         ("Claude Code too", "Open a terminal with the account you choose, each with its own sign-in."),
         ("Signed updates", "The panel tells you when a new version is out and refuses files that were changed."),
         ("No tracking", "Names and emails stay on your computer. The app contacts only GitHub, for updates.")],
  faq="Questions",
  faqs=[("Can I use two Claude accounts at the same time?", "Yes. Each account runs in its own Claude Desktop window, with its own sign-in, so you can have both open side by side."),
        ("Does it get around Claude usage limits?", "No. Each account keeps its own plan and limits, and the app does not rotate accounts or read usage. It is for people who already have separate accounts, such as work and personal."),
        ("Does the app see my password?", "No. You sign in on Claude's own page. The app does not read passwords, cookies or tokens."),
        ("Is this an official Anthropic app?", "No. It is an independent tool by Virtuos Art Lab SRL. Claude is a trademark of Anthropic, which does not endorse or support it. A Claude Desktop update could stop it from working."),
        ("How do I remove it?", "On Windows, use Settings, Apps, VAL Accounts. Your extra profiles are kept unless you ask to delete them.")],
  foot="Created by Virtuos Art Lab SRL. Independent tool, not affiliated with Anthropic. Claude is a trademark of Anthropic. MIT License.",
  src="Source code", priv="Privacy", home="VAL Accounts home"),
 "ro": dict(
  title="Mai multe conturi Claude pe același calculator - VAL Accounts pentru Claude Desktop",
  desc="Ține conturile Claude de muncă și personal conectate în același timp în Claude Desktop. Panou gratuit, open source, pentru Windows, macOS și Linux.",
  h1="Toate conturile tale Claude, conectate",
  lead="Claude Desktop ține un singur cont conectat. VAL Accounts deschide fiecare cont al tău în fereastra lui, așa că munca și personalul rămân separate și nu te mai deconectezi ca să schimbi contul.",
  dl="Descarcă pentru Windows", free="Gratuit și open source. Versiunea {v}.",
  other="Ai Mac sau Linux?", otherlink="Vezi comanda de instalare",
  alt="Panoul VAL Accounts cu trei conturi Claude și butoane de comutare",
  how="Cum funcționează",
  steps=[("Instalezi panoul", "Durează câteva secunde și nu cere drepturi de administrator."),
         ("Adaugi un cont", "Apeși Adaugă cont, îi dai un nume și te conectezi o singură dată, pe pagina de login a Claude."),
         ("Comuți cu un click", "Panoul arată ce conturi sunt deschise și aduce în față fereastra potrivită. Merg și tastele 1-9.")],
  get="Instalare", winh="Windows 10 și 11", winp="Pornește instalatorul. Nu e încă semnat cu certificat, așa că Windows poate afișa un avertisment: alege More info, apoi Run anyway.",
  machlinux="macOS și Linux", macp="Deschide un terminal și lipește linia de mai jos. Aceeași comandă recunoaște ambele sisteme. Ai nevoie de Claude Desktop și Python 3.",
  copy="Copiază", copied="Copiat",
  feat="Ce primești",
  feats=[("Conectări separate", "Fiecare cont are profilul, conversațiile și setările lui. Contul principal rămâne neschimbat."),
         ("Și Claude Code", "Deschizi un terminal cu contul ales, fiecare cu conectarea lui."),
         ("Actualizări semnate", "Panoul te anunță când apare o versiune nouă și refuză fișierele modificate."),
         ("Fără urmărire", "Numele și emailurile rămân pe calculatorul tău. Aplicația contactează doar GitHub, pentru actualizări.")],
  faq="Întrebări",
  faqs=[("Pot folosi două conturi Claude în același timp?", "Da. Fiecare cont rulează în propria fereastră Claude Desktop, cu propria conectare, deci le poți avea deschise în paralel."),
        ("Ocolește limitele de utilizare Claude?", "Nu. Fiecare cont își păstrează planul și limitele, iar aplicația nu rotește conturile și nu citește consumul. E pentru cei care au deja conturi separate, de exemplu de muncă și personal."),
        ("Aplicația îmi vede parola?", "Nu. Te conectezi pe pagina Claude. Aplicația nu citește parole, cookie-uri sau tokenuri."),
        ("E o aplicație oficială Anthropic?", "Nu. E un instrument independent creat de Virtuos Art Lab SRL. Claude este marcă a Anthropic, care nu îl susține și nu oferă suport pentru el. Un update al Claude Desktop îl poate opri."),
        ("Cum îl dezinstalez?", "Pe Windows, din Settings, Apps, VAL Accounts. Profilurile suplimentare se păstrează dacă nu ceri ștergerea lor.")],
  foot="Creat de Virtuos Art Lab SRL. Instrument independent, fără legătură cu Anthropic. Claude este marcă a Anthropic. Licență MIT.",
  src="Cod sursă", priv="Confidențialitate", home="Pagina principală VAL Accounts"),
}

CSS = """
:root{--bg:#0d1514;--panel:#14201e;--line:#2a3b38;--text:#eef5f2;--muted:#a5b8b2;--go:#37cf86;--ink:#06231a}
*{box-sizing:border-box}html{scroll-behavior:smooth}
body{margin:0;background:var(--bg);color:var(--text);font:17px/1.6 system-ui,-apple-system,"Segoe UI",Ubuntu,sans-serif}
.w{max-width:1080px;margin:0 auto;padding:0 24px}a{color:var(--text);text-underline-offset:4px}
:focus-visible{outline:3px solid #9be8c4;outline-offset:3px}
header .w{display:flex;justify-content:space-between;align-items:center;padding-top:18px;padding-bottom:18px}
.brand{display:flex;gap:10px;align-items:center;text-decoration:none;font-weight:650}.brand img{width:34px;height:34px}
nav a{color:var(--muted);text-decoration:none;padding:10px 8px}nav a[aria-current]{color:var(--text);text-decoration:underline}
.hero{display:grid;grid-template-columns:1.1fr .9fr;gap:60px;align-items:center;padding-top:44px;padding-bottom:72px}
h1{font-size:clamp(36px,5.4vw,58px);line-height:1.06;letter-spacing:-.025em;margin:0 0 18px;text-wrap:balance}
.lead{font-size:19px;color:var(--muted);margin:0 0 28px;max-width:44ch}
.btn{display:inline-block;background:var(--go);color:var(--ink);font-weight:700;text-decoration:none;border-radius:10px;padding:14px 26px}
.btn:hover{background:#5fdda0}.small{font-size:15px;color:var(--muted);margin:14px 0 0}
.hero img{width:100%;height:auto;border-radius:16px;display:block;box-shadow:0 24px 60px #0009}
h2{font-size:32px;line-height:1.2;letter-spacing:-.015em;margin:0 0 28px;text-wrap:balance}h3{font-size:18px;margin:0 0 6px}
section{padding:60px 0;border-top:1px solid var(--line)}section p{color:var(--muted);margin:0}
ol.steps{list-style:none;margin:0;padding:0;display:grid;grid-template-columns:repeat(3,1fr);gap:36px;counter-reset:s}
.steps li{counter-increment:s}.steps li:before{content:counter(s);display:block;font-size:40px;font-weight:700;line-height:1;color:var(--go);margin-bottom:14px}
.get{display:grid;grid-template-columns:1fr 1.35fr;gap:56px}.get>div{min-width:0}.get p{margin-bottom:18px}
.cmd{display:flex;background:var(--panel);border:1px solid var(--line);border-radius:10px;overflow:hidden}
.cmd code{flex:1;min-width:0;padding:14px;font:14px/1.5 ui-monospace,Menlo,Consolas,monospace;overflow-wrap:anywhere}
.cmd button{border:0;background:var(--go);color:var(--ink);font:inherit;font-size:15px;font-weight:700;padding:0 18px;cursor:pointer}
dl{display:grid;grid-template-columns:1fr 1fr;gap:28px 56px;margin:0}dt{font-weight:650;font-size:18px}dd{margin:4px 0 0;color:var(--muted)}
details{border-bottom:1px solid var(--line);max-width:760px}summary{cursor:pointer;padding:16px 0;font-weight:650}details p{padding:0 0 18px;max-width:64ch}
footer{border-top:1px solid var(--line);padding:26px 0 44px;font-size:14px;color:var(--muted)}footer p{margin:0 0 8px;max-width:80ch}footer a{margin-right:18px}
@media(max-width:820px){.hero,.get,ol.steps,dl{grid-template-columns:1fr}.hero{gap:36px;padding-top:20px;padding-bottom:48px}.get{gap:40px}section{padding:44px 0}h2{font-size:27px}}
@media(prefers-reduced-motion:reduce){html{scroll-behavior:auto}}
"""


def page(lang, base, version):
    t, e = T[lang], html.escape
    up = "" if lang == "en" else "../"
    url = base if lang == "en" else base + "ro/"
    ld = {"@context": "https://schema.org", "@type": "SoftwareApplication", "name": "VAL Accounts", "softwareVersion": version,
          "applicationCategory": "UtilitiesApplication", "operatingSystem": "Windows 10, Windows 11, macOS, Linux",
          "description": t["desc"], "url": url, "downloadUrl": EXE, "inLanguage": lang, "license": "https://opensource.org/license/mit",
          "offers": {"@type": "Offer", "price": "0", "priceCurrency": "EUR"},
          "publisher": {"@type": "Organization", "name": "Virtuos Art Lab SRL"}}
    steps = "".join("<li><h3>%s</h3><p>%s</p></li>" % (e(a), e(b)) for a, b in t["steps"])
    feats = "".join("<div><dt>%s</dt><dd>%s</dd></div>" % (e(a), e(b)) for a, b in t["feats"])
    faqs = "".join("<details><summary>%s</summary><p>%s</p></details>" % (e(a), e(b)) for a, b in t["faqs"])
    cur = lambda l: ' aria-current="page"' if l == lang else ""
    return f"""<!DOCTYPE html>
<html lang="{lang}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>{e(t['title'])}</title>
<meta name="description" content="{e(t['desc'])}">
<link rel="canonical" href="{url}">
<link rel="alternate" hreflang="en" href="{base}">
<link rel="alternate" hreflang="ro" href="{base}ro/">
<link rel="alternate" hreflang="x-default" href="{base}">
<link rel="icon" href="{up}virtuos-symbol-v2.png">
<meta property="og:type" content="website">
<meta property="og:title" content="{e(t['title'])}">
<meta property="og:description" content="{e(t['desc'])}">
<meta property="og:url" content="{url}">
<meta property="og:image" content="{base}social-{lang}-v2.png">
<meta name="twitter:card" content="summary_large_image">
<meta name="theme-color" content="#0d1514">
<script type="application/ld+json">{json.dumps(ld, ensure_ascii=False)}</script>
<style>{CSS}</style>
</head>
<body>
<header><div class="w"><a class="brand" href="./" aria-label="{e(t['home'])}"><img src="{up}virtuos-symbol-v2.png" alt="" width="34" height="34">VAL Accounts</a>
<nav><a href="{up or './'}" hreflang="en" lang="en"{cur('en')}>English</a><a href="{'ro/' if lang == 'en' else './'}" hreflang="ro" lang="ro"{cur('ro')}>Română</a></nav></div></header>
<main>
<div class="w hero"><div><h1>{e(t['h1'])}</h1><p class="lead">{e(t['lead'])}</p>
<a class="btn" id="main" href="{EXE}">{e(t['dl'])}</a>
<p class="small">{e(t['free'].format(v=version))}</p><p class="small" id="alt">{e(t['other'])} <a href="#install">{e(t['otherlink'])}</a></p></div>
<img src="{up}panel-{lang}-v5.png" width="456" height="456" alt="{e(t['alt'])}"></div>
<section><div class="w"><h2>{e(t['how'])}</h2><ol class="steps">{steps}</ol></div></section>
<section id="install"><div class="w"><h2>{e(t['get'])}</h2><div class="get"><div><h3>{e(t['winh'])}</h3><p>{e(t['winp'])}</p><a class="btn" href="{EXE}">{e(t['dl'])}</a></div>
<div><h3>{e(t['machlinux'])}</h3><p>{e(t['macp'])}</p><div class="cmd"><code id="cmd">{e(CMD)}</code><button type="button" id="copy">{e(t['copy'])}</button></div></div></div></div></section>
<section><div class="w"><h2>{e(t['feat'])}</h2><dl>{feats}</dl></div></section>
<section><div class="w"><h2>{e(t['faq'])}</h2>{faqs}</div></section>
</main>
<footer><div class="w"><p>{e(t['foot'])}</p><a href="{GH}">{e(t['src'])}</a><a href="{GH}#privacy">{e(t['priv'])}</a></div></footer>
<script>
(function(){{var ua=navigator.userAgent,m=document.getElementById('main');
if(/Mac|Linux|X11|Android|iPhone|iPad/.test(ua)&&!/Windows/.test(ua)){{m.href='#install';m.textContent={json.dumps(t['get'], ensure_ascii=False)};document.getElementById('alt').hidden=true}}
var b=document.getElementById('copy'),c=document.getElementById('cmd');b.onclick=function(){{var done=function(){{b.textContent={json.dumps(t['copied'], ensure_ascii=False)}}};
if(navigator.clipboard)navigator.clipboard.writeText(c.textContent).then(done,sel);else sel()}};
function sel(){{var r=document.createRange();r.selectNodeContents(c);var s=getSelection();s.removeAllRanges();s.addRange(r)}}}})();
</script>
</body>
</html>
"""


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--base", required=True)
    base = ap.parse_args().base.rstrip("/") + "/"
    man = json.load(open(os.path.join(ROOT, "release", "version.json"), encoding="utf-8"))
    os.makedirs(os.path.join(OUT, "ro"), exist_ok=True)

    def put(path, text):
        with open(os.path.join(OUT, path), "w", encoding="utf-8", newline="\n") as f:
            f.write(text)
    put("index.html", page("en", base, man["version"]))
    put("ro/index.html", page("ro", base, man["version"]))
    alt = "".join('<xhtml:link rel="alternate" hreflang="%s" href="%s"/>' % (l, base + p) for l, p in (("en", ""), ("ro", "ro/")))
    put("sitemap.xml", '<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml">\n'
        + "".join("<url><loc>%s</loc><lastmod>%s</lastmod>%s</url>\n" % (base + p, man["date"], alt) for p in ("", "ro/")) + "</urlset>\n")
    put("robots.txt", "User-agent: *\nAllow: /\nSitemap: %ssitemap.xml\n" % base)
    put(".nojekyll", "")
    print("Built docs/ for", base, "version", man["version"])


if __name__ == "__main__":
    main()
