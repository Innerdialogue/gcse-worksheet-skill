#!/bin/sh
# verify.sh: check gcse-worksheet-skill metadata, links, example pairs,
# mark totals, numerical answers, and the installer. POSIX sh / dash compatible.
set -eu

cd "$(dirname "$0")/.." || exit 1
fails=0
checks=0

ok()  { checks=$((checks + 1)); echo "OK    $1"; }
bad() { checks=$((checks + 1)); fails=$((fails + 1)); echo "FAIL  $1"; }

echo "== SKILL.md frontmatter =="
f=SKILL.md
if [ ! -f "$f" ]; then
  bad "$f missing"
else
  first=$(sed -n '1p' "$f")
  if [ "$first" != "---" ]; then
    bad "$f: first line is not '---'"
  else
    close=$(awk 'NR>1 && $0=="---" { print NR; exit }' "$f")
    if [ -z "$close" ]; then
      bad "$f: frontmatter not closed with '---'"
    else
      fm=$(sed -n "2,$((close - 1))p" "$f")
      name=$(printf '%s\n' "$fm" | sed -n 's/^name:[[:space:]]*//p' | head -n 1 | sed 's/^"//; s/"$//')
      desc_count=$(printf '%s\n' "$fm" | grep -c '^description:' || true)
      desc=$(printf '%s\n' "$fm" | sed -n 's/^description:[[:space:]]*//p' | head -n 1 | sed 's/^"//; s/"$//; s/[[:space:]]*$//')
      if [ "$name" = "gcse-worksheet-skill" ]; then ok "$f: name is gcse-worksheet-skill"; else bad "$f: name '$name' != 'gcse-worksheet-skill'"; fi
      if [ -n "$desc" ]; then ok "$f: description present"; else bad "$f: description missing or empty"; fi
      if [ "$desc_count" -eq 1 ]; then ok "$f: description is a single line"; else bad "$f: expected one description line, found $desc_count"; fi
    fi
  fi
fi

echo "== Required files =="
for req in README.md AGENTS.md llms.txt LICENSE .gitignore scripts/install.sh scripts/install.ps1 scripts/verify.sh .github/workflows/ci.yml \
  references/exam-boards-and-tiering.md references/command-words.md references/subject-blueprints.md \
  references/mark-scheme-standards.md references/printable-templates.md references/quality-checklist.md \
  references/spec-topic-index.md references/differentiation-and-send.md references/svg-diagrams.md scripts/render_html.py; do
  if [ -s "$req" ]; then ok "$req present"; else bad "$req missing or empty"; fi
done

echo "== Relative Markdown links =="
tmp=$(mktemp -d "${TMPDIR:-/tmp}/gcse-skill.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

: > "$tmp/md"
for m in SKILL.md README.md AGENTS.md llms.txt; do
  [ -f "$m" ] && printf '%s\n' "$m" >> "$tmp/md"
done
find references examples -type f -name '*.md' 2>/dev/null >> "$tmp/md" || true

: > "$tmp/links"
while IFS= read -r md; do
  dir=$(dirname "$md")
  grep -o ']([^)]*)' "$md" 2>/dev/null | sed 's/^](//; s/)$//' | while IFS= read -r target; do
    target=$(printf '%s' "$target" | sed 's/[[:space:]].*$//')
    case "$target" in
      ""|http://*|https://*|mailto:*|"#"*) continue ;;
    esac
    path=$(printf '%s' "$target" | sed 's/#.*$//')
    [ -z "$path" ] && continue
    case "$path" in
      /*) full="$path" ;;
      *) full="$dir/$path" ;;
    esac
    if [ -e "$full" ]; then echo "ok|$md|$target"; else echo "bad|$md|$target"; fi
  done
done < "$tmp/md" > "$tmp/links"

link_total=0
broken=0
while IFS='|' read -r status md target; do
  [ -z "$status" ] && continue
  link_total=$((link_total + 1))
  if [ "$status" = "bad" ]; then
    broken=$((broken + 1))
    echo "FAIL  broken link: $md -> $target"
  fi
done < "$tmp/links"
if [ "$link_total" -eq 0 ]; then
  bad "no relative links found"
elif [ "$broken" -eq 0 ]; then
  ok "$link_total relative link(s) resolve"
else
  checks=$((checks + 1))
  fails=$((fails + 1))
  echo "INFO  $broken of $link_total relative link(s) broken"
fi

echo "== Example worksheets and mark schemes =="
example_count=0
for ws in examples/*/worksheet.md; do
  [ -f "$ws" ] || continue
  example_count=$((example_count + 1))
  dir=$(dirname "$ws")
  ms="$dir/mark-scheme.md"
  if [ ! -f "$ms" ]; then bad "$ws has no paired mark-scheme.md"; continue; fi
  ok "$dir: worksheet.md paired with mark-scheme.md"

  ws_total=$(grep -o 'Total marks\*\*[[:space:]]*|[[:space:]]*[0-9][0-9]*' "$ws" | grep -o '[0-9][0-9]*$' | head -n 1 || true)
  ms_total=$(grep -o 'Total marks\*\*[[:space:]]*|[[:space:]]*[0-9][0-9]*' "$ms" | grep -o '[0-9][0-9]*$' | head -n 1 || true)
  if [ -z "$ws_total" ]; then bad "$ws: header total marks not found"; continue; fi
  if [ -z "$ms_total" ]; then bad "$ms: header total marks not found"; continue; fi
  if [ "$ws_total" = "$ms_total" ]; then ok "$dir: header totals match ($ws_total)"; else bad "$dir: worksheet total $ws_total != mark scheme total $ms_total"; fi

  ws_sum=$(grep -v -e 'Total' -e 'total' "$ws" | grep -o '\[[0-9][0-9]* marks\?\]' | grep -o '[0-9][0-9]*' | awk '{ s += $1 } END { print s + 0 }')
  if [ "$ws_sum" = "$ws_total" ]; then ok "$ws: question marks sum to $ws_total"; else bad "$ws: question marks sum to $ws_sum, header says $ws_total"; fi

  ms_sum=$(grep -v -e 'Total' -e 'total' -e '^|' "$ms" | grep -o '\[[0-9][0-9]* marks\?\]' | grep -o '[0-9][0-9]*' | awk '{ s += $1 } END { print s + 0 }')
  if [ "$ms_sum" = "$ms_total" ]; then ok "$ms: question marks sum to $ms_total"; else bad "$ms: question marks sum to $ms_sum, header says $ms_total"; fi

  end_ws=$(grep -o 'Total: [0-9][0-9]* marks' "$ws" | grep -o '[0-9][0-9]*' | tail -n 1 || true)
  end_ms=$(grep -o 'Total: [0-9][0-9]* marks' "$ms" | grep -o '[0-9][0-9]*' | tail -n 1 || true)
  if [ "$end_ws" = "$ws_total" ]; then ok "$ws: closing total matches"; else bad "$ws: closing total '$end_ws' != $ws_total"; fi
  if [ "$end_ms" = "$ms_total" ]; then ok "$ms: closing total matches"; else bad "$ms: closing total '$end_ms' != $ms_total"; fi

  if grep -q 'Common misconceptions' "$ms"; then ok "$ms: includes common misconceptions"; else bad "$ms: no common misconceptions notes"; fi
  if grep -q 'Teacher Mark Scheme' "$ws"; then bad "$ws: mark scheme appears inline in the student worksheet"; else ok "$ws: no inline mark scheme"; fi
done
for ms in examples/*/mark-scheme.md; do
  [ -f "$ms" ] || continue
  dir=$(dirname "$ms")
  [ -f "$dir/worksheet.md" ] || bad "$ms has no paired worksheet.md"
done
if [ "$example_count" -ge 3 ]; then ok "$example_count example worksheet(s) found"; else bad "expected at least 3 example worksheets, found $example_count"; fi

echo "== Numerical answers =="
if command -v python3 >/dev/null 2>&1; then
  if python3 - <<'PY'
from fractions import Fraction
import math, pathlib, sys

errors = []

def expect(label, got, want):
    if got != want:
        errors.append(f"{label}: got {got}, want {want}")

expect("Q1 constant", 3 * 5, 15)
expect("Q1 middle", 3 + 5, 8)
expect("Q2 factors", (3 * 4, 3 + 4), (12, 7))
expect("Q3", sorted(r for r in (0, 5) if r * r - 5 * r == 0), [0, 5])
expect("Q4", [r for r in range(-20, 21) if r * r - 7 * r + 10 == 0], [2, 5])
b = -(3 * 3 + 12) / 3
expect("Q5 b", b, -7)
expect("Q5 other root", [r for r in range(-20, 21) if r * r + b * r + 12 == 0], [3, 4])
roots6 = [(-6 + math.sqrt(36 - 8)) / 2, (-6 - math.sqrt(36 - 8)) / 2]
expect("Q6", all(abs(r - e) < 1e-12 for r, e in zip(roots6, [-3 + math.sqrt(7), -3 - math.sqrt(7)])), True)
for s in (1, -1):
    x = 2 + s * math.sqrt(5)
    expect(f"Q7 show that {s}", abs(x * x - 4 * x - 1) < 1e-9, True)
expect("Q8", [r for r in range(-20, 21) if (r + 5) * (r + 2) == 40], [-10, 3])
expect("Q8 positive", (3 + 5) * (3 + 2), 40)
expect("Q9 value", 3 * 3 - 6 * 3 + 5, -4)

pct = (Fraction("5.28") - Fraction("4.80")) / Fraction("4.80") * 100
expect("Q3 percentage", pct, 10)
conc = Fraction("0.4") + Fraction(1, 9) * Fraction("0.2")
expect("Q4b estimate rounds to 0.42", round(float(conc), 2), 0.42)

maths_ms = pathlib.Path("examples/maths-higher-quadratics/mark-scheme.md").read_text(encoding="utf-8")
sci_ms = pathlib.Path("examples/science-combined-osmosis/mark-scheme.md").read_text(encoding="utf-8")
for needle in ["x² + 8x + 15", "(x + 3)(x + 4)", "x = 0 or x = 5", "x = 2 or x = 5", "b = −7", "Other solution x = 4", "−3 ± √7", "x = 3 **A1**", "p = −6 and q = 5"]:
    if needle not in maths_ms:
        errors.append(f"maths mark scheme missing expected result: {needle}")
for needle in ["= 10 (%)", "0.42 mol/dm³"]:
    if needle not in sci_ms:
        errors.append(f"science mark scheme missing expected result: {needle}")

if errors:
    for e in errors:
        print("  " + e)
    sys.exit(1)
print("  recomputed maths and science answers match the mark schemes")
PY
  then ok "numerical answers recomputed with python3"; else bad "numerical answer check failed"; fi
else
  echo "SKIP  python3 not found; numerical answer check skipped."
fi


echo "== HTML renderer =="
if command -v python3 >/dev/null 2>&1; then
  if [ -x scripts/render_html.py ]; then ok "scripts/render_html.py is executable"; else bad "scripts/render_html.py is not executable"; fi
  if python3 -m py_compile scripts/render_html.py; then ok "python3 -m py_compile scripts/render_html.py"; else bad "scripts/render_html.py failed to compile"; fi
  if python3 scripts/render_html.py --help >/dev/null; then ok "render_html.py --help"; else bad "render_html.py --help failed"; fi
  if python3 scripts/render_html.py '' --out "$tmp/empty.html" >/dev/null 2>&1; then
    bad "empty worksheet path was accepted"
  else
    ok "empty worksheet path refused"
  fi
  if python3 scripts/render_html.py '../outside.md' --out "$tmp/dotdot.html" >/dev/null 2>&1; then
    bad "worksheet path containing '..' was accepted"
  else
    ok "worksheet path containing '..' refused"
  fi

  rendered=0
  svg_seen=0
  for ws in examples/*/worksheet.md; do
    [ -f "$ws" ] || continue
    dir=$(dirname "$ws")
    name=$(basename "$dir")
    ms="$dir/mark-scheme.md"
    out="$tmp/$name.html"
    if [ -f "$ms" ]; then
      if python3 scripts/render_html.py "$ws" --mark-scheme "$ms" --out "$out"; then
        rendered=$((rendered + 1))
      else
        bad "render failed for $ws"
        continue
      fi
    else
      bad "$ws has no mark scheme to render"
      continue
    fi
    if [ ! -s "$out" ]; then bad "$out is empty"; continue; fi
    if grep -q '@page { size: A4; margin: 18mm; }' "$out"; then ok "$name: A4 @page rule"; else bad "$name: missing A4 @page rule"; fi
    if grep -q 'class="exam-header"' "$out" && grep -q '>Name<' "$out" && grep -q '>Date<' "$out" && grep -q '>Tier<' "$out" && grep -q 'Total marks' "$out"; then
      ok "$name: exam header present"
    else
      bad "$name: exam header incomplete"
    fi
    if grep -q 'class="sheet mark-scheme"' "$out" && grep -q 'break-before: page' "$out"; then
      ok "$name: mark scheme page break"
    else
      bad "$name: mark scheme page break missing"
    fi
    if grep -q '<svg' "$ws"; then
      if grep -q '<svg' "$out"; then
        svg_seen=$((svg_seen + 1))
        ok "$name: inline SVG preserved"
      else
        bad "$name: inline SVG missing from HTML"
      fi
    fi
    if grep -q 'class="marks"' "$out"; then ok "$name: mark boxes present"; else bad "$name: mark boxes missing"; fi
  done
  if [ "$rendered" -ge 3 ]; then ok "rendered $rendered example paper(s) to HTML"; else bad "expected to render 3 example papers, rendered $rendered"; fi
  if [ "$svg_seen" -ge 1 ]; then ok "SVG passthrough checked"; else bad "no example SVG was preserved"; fi
else
  bad "python3 not found; renderer checks could not run"
fi

echo "== Installer =="
if sh -n scripts/install.sh && dash -n scripts/install.sh; then ok "scripts/install.sh syntax (sh and dash)"; else bad "scripts/install.sh syntax"; fi

dry="$tmp/dry-target"
if sh scripts/install.sh --target "$dry" --dry-run >/dev/null; then
  if [ -e "$dry" ]; then bad "--dry-run created $dry"; else ok "--dry-run wrote nothing"; fi
else
  bad "--dry-run failed"
fi

inst="$tmp/install-target"
if sh scripts/install.sh --target "$inst" >/dev/null; then
  if [ -f "$inst/gcse-worksheet-skill/SKILL.md" ] && [ -d "$inst/gcse-worksheet-skill/references" ] && [ -d "$inst/gcse-worksheet-skill/examples" ] && [ -f "$inst/gcse-worksheet-skill/scripts/render_html.py" ]; then
    ok "install into temporary directory"
  else
    bad "installed copy is incomplete"
  fi
else
  bad "install into temporary directory failed"
fi

if sh scripts/install.sh --target "$tmp/../escape" --dry-run >/dev/null 2>&1; then
  bad "target containing '..' was accepted"
else
  ok "target containing '..' refused"
fi

if sh scripts/install.sh --target . --dry-run >/dev/null 2>&1; then
  bad "install into the repository root was accepted"
else
  ok "install into the repository root refused"
fi

echo "== Summary =="
if [ "$fails" -eq 0 ]; then
  echo "All $checks checks passed."
  echo "verify.sh: PASSED"
  exit 0
fi
echo "$fails of $checks checks failed."
echo "verify.sh: FAILED"
exit 1
