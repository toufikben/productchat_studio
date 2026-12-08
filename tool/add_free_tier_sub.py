# -*- coding: utf-8 -*-
"""Add `settingsFreeTierSub` (parameterised by the monthly quota) to every ARB.

Why: the settings row printed a hardcoded English sentence - "Any tool, with 3
monthly images." - so Arabic and every other locale showed English there. This
adds a key with a {count} placeholder, declares the placeholder in the English
template (gen-l10n reads the template), and translates the sentence into the 16
shipped locales. Insertion is before the file's final closing brace, which is
the only safe way to append to these ARBs without breaking the trailing comma.
"""

import io
import json
import os

BASE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "lib", "l10n")

KEY = "settingsFreeTierSub"
META = {
    "@settingsFreeTierSub": {
        "description": "Settings subtitle under the Free tier title: any tool, "
                       "limited to N images per month.",
        "placeholders": {
            "count": {"type": "int"}
        },
    }
}

TEXT = {
    "en": "Any tool, with {count} monthly images.",
    "ar": "كل الأدوات، مع {count} صور شهرياً.",
    "de": "Jedes Werkzeug, mit {count} Bildern pro Monat.",
    "es": "Cualquier herramienta, con {count} imágenes al mes.",
    "fr": "Tous les outils, avec {count} images par mois.",
    "hi": "कोई भी टूल, हर महीने {count} तस्वीरों के साथ।",
    "id": "Semua alat, dengan {count} gambar per bulan.",
    "it": "Tutti gli strumenti, con {count} immagini al mese.",
    "ja": "すべてのツールが使え、月{count}枚まで。",
    "ko": "모든 도구 사용, 월 {count}장.",
    "pt": "Todas as ferramentas, com {count} imagens por mês.",
    "ru": "Все инструменты, {count} изображений в месяц.",
    "tr": "Tüm araçlar, ayda {count} görsel.",
    "ur": "تمام ٹولز، ماہانہ {count} تصاویر کے ساتھ۔",
    "fa": "همه ابزارها، با {count} تصویر در ماه.",
    "zh": "全部工具，每月 {count} 张。",
}

LOCALES = list(TEXT.keys())


def escape(text):
    return (text.replace("\\", "\\\\").replace('"', '\\"')
                .replace("\n", "\\n"))


def add(locale):
    path = os.path.join(BASE, "app_%s.arb" % locale)
    if not os.path.exists(path):
        print("  skip", locale)
        return
    raw = io.open(path, encoding="utf-8").read()
    if '"%s"' % KEY in raw:
        print("  %s: present" % locale)
        return

    lines = ['  "%s": "%s"' % (KEY, escape(TEXT[locale]))]
    if locale == "en":
        lines.append('  "@settingsFreeTierSub": %s' % json.dumps(META["@settingsFreeTierSub"]))

    body = ",\n".join(lines)
    idx = raw.rstrip().rfind("}")
    before = raw[:idx].rstrip()
    after = raw[idx:]
    if before.endswith(",") or before.endswith("{"):
        new = before + "\n" + body + "\n" + after
    else:
        new = before + ",\n" + body + "\n" + after
    io.open(path, "w", encoding="utf-8", newline="\n").write(new)
    print("  %s: added" % locale)


for loc in LOCALES:
    add(loc)

bad = 0
for loc in LOCALES:
    path = os.path.join(BASE, "app_%s.arb" % loc)
    if not os.path.exists(path):
        continue
    try:
        d = json.load(io.open(path, encoding="utf-8"))
        if KEY not in d:
            print("  %s MISSING key" % loc)
            bad += 1
        elif "{count}" not in d[KEY]:
            print("  %s lost {count}" % loc)
            bad += 1
    except Exception as e:
        print("  %s PARSE FAIL %s" % (loc, e))
        bad += 1
print("bad:", bad)
raise SystemExit(1 if bad else 0)
