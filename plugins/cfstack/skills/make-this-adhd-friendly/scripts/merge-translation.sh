#!/bin/bash
# merge-translation.sh <repo> <course-id> <lang> "<Native name>" "<English name>" <ui-json>
# After a translator subagent has written courses/<id>/i18n/<lang>/ and its ui JSON:
#   1. checks the JSON has exactly the keys of FR_I18N.courseUi["en"], then appends it to courses/<id>/ui.js
#   2. adds <lang> to course.js `translations`, kept in LANGS order
#   3. runs `i18n.js <id> check <lang>` and `validate.js <id>`; stops unless both show 0 errors
#   4. commits only those paths: "Add <English name> translation of the roadmap and all N lessons"
# Commit identity and attribution: set GIT_TRAILER to the attribution line(s) the session asks for.
set -euo pipefail
R=$1; C=$2; L=$3; N=$4; E=$5; J=$(realpath "$6")
cd "$R"
node -e '
const [f,l,n,c]=process.argv.slice(1), fs=require("fs"), vm=require("vm");
const o=JSON.parse(fs.readFileSync(f,"utf8")), w={FR_I18N:{courseUi:{}}};
vm.runInNewContext(fs.readFileSync(`courses/${c}/ui.js`,"utf8"),{window:w,FR_I18N:w.FR_I18N});
if (w.FR_I18N.courseUi[l]) throw new Error(`ui.js already has ${l}`);
const en=w.FR_I18N.courseUi.en, a=Object.keys(en).sort().join(), b=Object.keys(o).sort().join();
if (a!==b) throw new Error(`ui keys differ for ${l}`);
for (const k in en) { const ph=s=>(s.match(/\{\w+\}/g)||[]).sort().join(); if (ph(en[k])!==ph(o[k])) throw new Error(`placeholders differ: ${k}`); }
fs.appendFileSync(`courses/${c}/ui.js`, `\nFR_I18N.courseUi["${l}"] = {   // ${n}\n`+Object.entries(o).map(([k,v])=>`  ${JSON.stringify(k)}: ${JSON.stringify(v)},`).join("\n")+"\n};\n");
' "$J" "$L" "$N" "$C"
python3 - "$L" "$C" <<'PY'
import sys, re
l, c = sys.argv[1], sys.argv[2]
order = re.findall(r"code:\s*'([^']+)'", open('i18n/core.js').read())
p = f'courses/{c}/course.js'; s = open(p).read()
m = re.search(r"translations:\s*\[(.*?)\]", s)
items = [x.strip().strip("'\"") for x in m.group(1).split(',') if x.strip()]
items = sorted(set(items + [l]), key=lambda x: order.index(x) if x in order else 99)
s = s[:m.start()] + "translations: [" + ", ".join(f"'{x}'" for x in items) + "]" + s[m.end():]
open(p, 'w').write(s)
PY
c=$(node scripts/i18n.js "$C" check "$L" | tail -1); v=$(node scripts/validate.js "$C" | tail -1)
echo "$c"; echo "$v"
case "$c" in *" 0 errors"*) ;; *) echo "i18n check failed: nothing committed (ui.js/course.js edited; fix or git checkout them)"; exit 1;; esac
case "$v" in *" 0 errors"*) ;; *) echo "validate failed: nothing committed"; exit 1;; esac
n=$(echo "$v" | grep -o '[0-9]* lessons' | cut -d' ' -f1)
git add "courses/$C/i18n/$L" "courses/$C/ui.js" "courses/$C/course.js"
git commit -qm "Add $E translation of the roadmap and all $n lessons${GIT_TRAILER:+

$GIT_TRAILER}"
git log --oneline -1
