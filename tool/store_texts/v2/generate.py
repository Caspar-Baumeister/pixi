#!/usr/bin/env python3
"""Writes ios/fastlane/metadata/<locale>/*.txt for Pixi 2.0.

Run from the repo root:  python3 tool/store_texts/v2/generate.py [--dry]
Texts: master.py (English, German), romance.py, europe.py, asia.py, each with
a dict LOCALES. The release notes of the current version are in notes.py. The legal lines (subscription terms, link labels, contact)
come from the 1.x texts one folder up, they have not changed.
Checks Apple's limits (name and subtitle 30 characters, keywords 100, promo
170, description and release notes 4000) and the house rule: no dashes.
--dry only checks and writes nothing. Missing language files are reported.
"""
import importlib
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(1, os.path.dirname(HERE))
from notes import NOTES  # noqa: E402
from texts_a import GROUP_A  # noqa: E402
from texts_b import GROUP_B  # noqa: E402
from texts_c import GROUP_C  # noqa: E402

ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
OUT = os.path.join(ROOT, "ios", "fastlane", "metadata")
SITE = "https://caspar-baumeister.github.io/pixi/"
URLS = {"support_url": SITE + "support.html", "marketing_url": SITE, "privacy_url": SITE + "privacy.html"}
TERMS_URL = "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/"
MAIL = "caspar.baumeister.dev@gmail.com"
FORBIDDEN = ["–", "—", " - ", "‒", "―"]
BANNED = ["habitkit", "wrapped"]
KEYS = ["name", "subtitle", "keywords", "promo", "notes", "intro", "about", "h1", "l1", "h2", "l2", "h3", "l3", "h4", "l4", "h5", "l5", "h_pro", "pro1"]
OLD = {**GROUP_A, **GROUP_B, **GROUP_C}


def colon(locale):
    if locale.startswith(("ja", "zh")):
        return "："
    if locale.startswith("fr"):
        return " : "
    return ": "


def bullets(items):
    return "\n".join("• " + x for x in items)


def description(locale, d, old):
    c = colon(locale)
    parts = [d["intro"], d["about"]]
    for i in "12345":
        parts.append(d["h" + i] + "\n" + bullets(d["l" + i]))
    parts.append(d["h_pro"] + "\n" + d["pro1"] + "\n" + old["prem2"])
    parts.append(old["terms"] + c + TERMS_URL + "\n" + old["privacy"] + c + URLS["privacy_url"])
    contact = old["contact"]
    parts.append(contact + ("" if contact.endswith("：") else " ") + MAIL)
    return "\n\n".join(parts)


def main():
    dry = "--dry" in sys.argv
    locales, errors = {}, []
    for mod in ("master", "romance", "europe", "asia"):
        try:
            m = importlib.import_module(mod)
        except ModuleNotFoundError:
            print(f"(no {mod}.py yet)")
            continue
        for k, v in m.LOCALES.items():
            assert k not in locales, k
            locales[k] = {**v, "notes": NOTES[k]} if k in NOTES else v
            if k not in NOTES:
                errors.append(f"{k}: no release notes in notes.py")
    for loc in sorted(OLD):
        if loc not in locales:
            errors.append(f"{loc}: missing")
    report = []
    for loc, d in sorted(locales.items()):
        if loc not in OLD:
            errors.append(f"{loc}: not an App Store locale of this app")
            continue
        miss = [k for k in KEYS if k not in d]
        if miss:
            errors.append(f"{loc}: keys missing {miss}")
            continue
        for k in ("l1", "l2", "l3", "l4"):
            if len(d[k]) != 3 and not (k == "l4" and len(d[k]) == 4):     # l4 may also name the three views (2.1)
                errors.append(f"{loc}: {k} needs three lines")
        if len(d["l5"]) != 2:
            errors.append(f"{loc}: l5 needs two lines")
        desc = description(loc, d, OLD[loc])
        limits = (("name", d["name"], 30), ("subtitle", d["subtitle"], 30), ("keywords", d["keywords"], 100),
                  ("promo", d["promo"], 170), ("notes", d["notes"], 4000), ("description", desc, 4000))
        for field, text, limit in limits:
            if len(text) > limit:
                errors.append(f"{loc}: {field} {len(text)} > {limit}: {text[:60]}")
            for f in FORBIDDEN:
                if f in text:
                    errors.append(f"{loc}: {field} contains dash {f!r}")
            for b in BANNED:
                if b in text.lower():
                    errors.append(f"{loc}: {field} contains {b!r}")
        if " " in d["keywords"].replace(", ", ",").strip() and "," in d["keywords"] and ", " in d["keywords"]:
            errors.append(f"{loc}: keywords have spaces after commas")
        shown = {w.lower() for w in re.findall(r"\w+", d["name"] + " " + d["subtitle"])}
        twice = [w for w in d["keywords"].split(",") if w.lower() in shown]
        if twice:
            errors.append(f"{loc}: keywords repeat the name or subtitle: {twice}")
        if "Pixi" not in d["name"]:
            errors.append(f"{loc}: name without Pixi")
        files = {"name.txt": d["name"], "subtitle.txt": d["subtitle"], "keywords.txt": d["keywords"],
                 "promotional_text.txt": d["promo"], "description.txt": desc, "release_notes.txt": d["notes"],
                 **{k + ".txt": v for k, v in URLS.items()}}
        if not dry:
            folder = os.path.join(OUT, loc)
            os.makedirs(folder, exist_ok=True)
            for fn, text in files.items():
                with open(os.path.join(folder, fn), "w", encoding="utf-8") as fh:
                    fh.write(text + "\n")
        report.append(f"{loc:8} name {len(d['name']):2} sub {len(d['subtitle']):2} kw {len(d['keywords']):3} promo {len(d['promo']):3} desc {len(desc):4}  {d['name']} | {d['subtitle']}")
    print("\n".join(report))
    if errors:
        print("\nERRORS\n" + "\n".join(errors))
        sys.exit(1)
    print("\nok" + (" (dry run, nothing written)" if dry else f", written to {OUT}"))


if __name__ == "__main__":
    main()
