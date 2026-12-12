# -*- coding: utf-8 -*-
"""Find user-visible English literals that a non-English UI would still show.

The settings screen had one - "Any tool, with 3 monthly images." - and it
proved that a hardcoded sentence survives every ARB test because the sentence
never touches an ARB file. This scans for the shapes that leak:

  * `text: 'Capital...'` inside controllers (chat messages built without a
    BuildContext, so they cannot read AppLocalizations)
  * `EditResult.failure('Capital...')` - the error path shown to a user
  * `Text('Capital ...')` with no `t?.` fallback on the same line

It is a report, not a gate: some of these are legitimate (brand name, a
developer-only screen). It prints file:line so the real ones can be fixed.
"""

import io
import os
import re

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "lib")
SKIP_DIRS = ("developer",)

patterns = [
    ("controller-text", re.compile(r"text:\s*'(?!\$)")),
    ("failure", re.compile(r"EditResult\.failure\('(?!\$)")),
    ("hardcoded-Text", re.compile(r"Text\(\s*'[A-Z][a-z]")),
]

rows = []
for root, dirs, files in os.walk(ROOT):
    dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
    for name in files:
        if not name.endswith(".dart"):
            continue
        path = os.path.join(root, name)
        rel = os.path.relpath(path, os.path.join(ROOT, ".."))
        for i, line in enumerate(io.open(path, encoding="utf-8"), 1):
            stripped = line.strip()
            if stripped.startswith("//") or stripped.startswith("*"):
                continue
            for label, rx in patterns:
                if rx.search(stripped):
                    rows.append((rel, i, label, stripped[:110]))
                    break

print("%d candidate(s)\n" % len(rows))
for rel, i, label, s in rows:
    # The console is cp1252; an emoji in a source line would abort the report.
    safe = s.encode("ascii", "replace").decode("ascii")
    print("%s:%d  [%s]  %s" % (rel, i, label, safe))
