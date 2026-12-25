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
  references/spec-topic-index.md references/differentiation-and-send.md references/svg-diagrams.md   references/gcse-formula-and-data-sheets.md scripts/render_html.py scripts/plot_svg.py; do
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
if [ "$example_count" -ge 9 ]; then ok "$example_count example worksheet(s) found"; else bad "expected at least 9 example worksheets, found $example_count"; fi
for ex in maths-higher-quadratics science-combined-osmosis english-language-unseen-analysis physics-higher-energy-electricity chemistry-higher-quantitative computer-science-ocr-j277-algorithms history-aqa-8145-medicine-and-sources business-edexcel-1bs0-finance-and-marketing religious-studies-aqa-8062-ethics; do
  if [ -s "examples/$ex/worksheet.md" ] && [ -s "examples/$ex/mark-scheme.md" ]; then
    ok "examples/$ex pair present"
  else
    bad "examples/$ex pair missing"
  fi
done
if [ -s docs/preview-a4.png ]; then
  if python3 -c 'import pathlib,sys; b=pathlib.Path("docs/preview-a4.png").read_bytes(); sys.exit(0 if b.startswith(b"\x89PNG\r\n\x1a\n") else 1)' 2>/dev/null || head -c 8 docs/preview-a4.png | grep -q 'PNG'; then
    ok "docs/preview-a4.png is a PNG"
  else
    bad "docs/preview-a4.png is not a PNG"
  fi
else
  bad "docs/preview-a4.png missing or empty"
fi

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
phys_ms = pathlib.Path("examples/physics-higher-energy-electricity/mark-scheme.md").read_text(encoding="utf-8")
chem_ms = pathlib.Path("examples/chemistry-higher-quantitative/mark-scheme.md").read_text(encoding="utf-8")
cs_ms = pathlib.Path("examples/computer-science-ocr-j277-algorithms/mark-scheme.md").read_text(encoding="utf-8")
phys_ws = pathlib.Path("examples/physics-higher-energy-electricity/worksheet.md").read_text(encoding="utf-8")

expect("physics Ek", Fraction(1, 2) * 60 * 8 ** 2, 1920)
expect("physics efficiency", Fraction(3500, 5000) * 100, 70)
expect("physics V", Fraction("0.50") * 12, 6)
expect("physics P", Fraction("0.50") ** 2 * 12, 3)
expect("physics I", Fraction(46, 230), Fraction(1, 5))
expect("physics E joules", 2000 * 300, 600000)
expect("physics E kJ", Fraction(2000 * 300, 1000), 600)
expect("physics resistance from graph", Fraction(5, 1) / 1, 5)

expect("chem CaCO3", 40 + 12 + 3 * 16, 100)
expect("chem Mg(OH)2", 24 + 2 * (16 + 1), 58)
expect("chem CO2 moles", Fraction(11, 44), Fraction(1, 4))
expect("chem NaCl mass", Fraction(1, 2) * (23 + Fraction("35.5")), Fraction("29.25"))
expect("chem MgCl2", Fraction(6, 24) * (24 + 2 * Fraction("35.5")), Fraction("23.75"))
expect("chem Mg moles", Fraction("4.8") / 24, Fraction(1, 5))
expect("chem O2 moles", Fraction(4, 32), Fraction(1, 8))
expect("chem O2 needed", Fraction("4.8") / 24 / 2 * 32, Fraction("3.2"))
expect("chem MgO", Fraction("4.8") / 24 * 40, 8)
expect("chem concentration", Fraction(15) / Fraction(250, 1000), 60)
expect("chem yield", Fraction(20, 25) * 100, 80)
expect("chem percent oxygen", Fraction(48, 100) * 100, 48)

expect("marks physics", sum([1, 2, 3, 2, 2, 3, 3, 3, 6]), 25)
expect("marks chemistry", sum([2, 2, 2, 2, 3, 2, 2, 3, 2, 2]), 22)
expect("marks computer science", sum([2, 3, 2, 2, 2, 6, 5, 2]), 24)

data = [6, 3, 8, 5, 10]
total = 0
count = 0
trace = []
for i in range(0, 5):
    number = data[i]
    if number % 2 == 0:
        total += number
        count += 1
    trace.append((i, number, total, count))
mean = Fraction(total, count)
expect("trace rows", trace, [(0, 6, 6, 1), (1, 3, 6, 1), (2, 8, 14, 2), (3, 5, 14, 2), (4, 10, 24, 3)])
expect("trace mean", mean, 8)

def merge(left, right):
    out = []
    i = j = 0
    while i < len(left) and j < len(right):
        if left[i] <= right[j]:
            out.append(left[i]); i += 1
        else:
            out.append(right[j]); j += 1
    return out + left[i:] + right[j:]

def merge_sort(xs):
    if len(xs) <= 1:
        return xs
    mid = len(xs) // 2
    return merge(merge_sort(xs[:mid]), merge_sort(xs[mid:]))

expect("merge sort", merge_sort([9, 4, 7, 2]), [2, 4, 7, 9])
expect("merge pairs", (merge_sort([9, 4]), merge_sort([7, 2])), ([4, 9], [2, 7]))

for needle in ["E_k = 1920 J", "efficiency = 0.70", "V = 6.0 V", "P = 3.0 W", "I = 0.20 A", "600 000 J = 600 kJ", "resistance is 5.0"]:
    if needle not in phys_ms:
        errors.append(f"physics mark scheme missing expected result: {needle}")
if "<svg" not in phys_ws or "</svg>" not in phys_ws:
    errors.append("physics worksheet is missing the inline I-V SVG")
for needle in ["M_r = 100", "M_r = 58", "n = 0.25 mol", "29.25 g", "23.75 g", "magnesium is limiting", "8.0 g", "60 g/dm³", "80%", "48%"]:
    if needle not in chem_ms:
        errors.append(f"chemistry mark scheme missing expected result: {needle}")
for needle in ["(2, 4, 7, 9)", "mean` = 8", "output = 8"]:
    if needle not in cs_ms:
        errors.append(f"computer science mark scheme missing expected result: {needle}")

for needle in ["= 10 (%)", "0.42 mol/dm³"]:
    if needle not in sci_ms:
        errors.append(f"science mark scheme missing expected result: {needle}")


bus_ws = pathlib.Path("examples/business-edexcel-1bs0-finance-and-marketing/worksheet.md").read_text(encoding="utf-8")
bus_ms = pathlib.Path("examples/business-edexcel-1bs0-finance-and-marketing/mark-scheme.md").read_text(encoding="utf-8")
hist_ws = pathlib.Path("examples/history-aqa-8145-medicine-and-sources/worksheet.md").read_text(encoding="utf-8")
hist_ms = pathlib.Path("examples/history-aqa-8145-medicine-and-sources/mark-scheme.md").read_text(encoding="utf-8")
rs_ws = pathlib.Path("examples/religious-studies-aqa-8062-ethics/worksheet.md").read_text(encoding="utf-8")
rs_ms = pathlib.Path("examples/religious-studies-aqa-8062-ethics/mark-scheme.md").read_text(encoding="utf-8")

revenue = 800 * Fraction("3.50")
variable_costs = 800 * Fraction("1.40")
total_costs = 840 + variable_costs
profit = revenue - total_costs
gross_profit = revenue - 1120
gpm = gross_profit / revenue * 100
break_even = Fraction(840) / (Fraction("3.50") - Fraction("1.40"))
net_cash = 2800 - 1960
closing_cash = 350 + net_cash
expect("business revenue", revenue, 2800)
expect("business variable costs", variable_costs, 1120)
expect("business total costs", total_costs, 1960)
expect("business profit", profit, 840)
expect("business gross profit", gross_profit, 1680)
expect("business gross profit margin", gpm, 60)
expect("business break-even", break_even, 400)
expect("business net cash flow", net_cash, 840)
expect("business closing cash", closing_cash, 1190)
expect("marks business", sum([1, 2, 1, 2, 2, 2, 3, 6, 9]), 28)
expect("marks history", sum([4, 8, 12, 4]), 28)
expect("marks religious studies", sum([1, 2, 4, 5, 12, 3]), 27)

for needle in ["£2,800", "£1,960", "£840", "60%", "400 loaves", "£1,190"]:
    if needle not in bus_ms:
        errors.append(f"business mark scheme missing expected result: {needle}")
for needle in ["800", "£3.50", "£1,120", "£840", "£1.40", "£350", "£2,800", "£1,960"]:
    if needle not in bus_ws:
        errors.append(f"business worksheet missing case-study figure: {needle}")
if "original practice extract" not in hist_ws.lower() and "Original practice extract" not in hist_ws:
    errors.append("history worksheet does not label the source as an original practice extract")
if "sacred" not in rs_ws.lower():
    errors.append("religious studies worksheet does not mention sacred writings")

if errors:
    for e in errors:
        print("  " + e)
    sys.exit(1)
print("  recomputed maths, science, physics, chemistry, computer science, and business answers match the mark schemes")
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
  if [ "$rendered" -ge 9 ]; then ok "rendered $rendered example paper(s) to HTML"; else bad "expected to render 9 example papers, rendered $rendered"; fi
  if [ "$svg_seen" -ge 1 ]; then ok "SVG passthrough checked"; else bad "no example SVG was preserved"; fi
else
  bad "python3 not found; renderer checks could not run"
fi


  echo "== Renderer modes =="
  sample_ws=examples/maths-higher-quadratics/worksheet.md
  sample_ms=examples/maths-higher-quadratics/mark-scheme.md
  if python3 scripts/render_html.py "$sample_ws" --mark-scheme "$sample_ms" --out "$tmp/accessible.html" --accessible; then
    if grep -q '<body class="accessible">' "$tmp/accessible.html" && grep -q 'Arial, Verdana, sans-serif' "$tmp/accessible.html" && grep -q 'font-size: 12.5pt' "$tmp/accessible.html" && grep -q 'line-height: 1.65' "$tmp/accessible.html" && grep -q '#fdfaf2' "$tmp/accessible.html" && grep -q 'text-align: left' "$tmp/accessible.html"; then
      ok "--accessible theme present"
    else
      bad "--accessible theme incomplete"
    fi
  else
    bad "--accessible render failed"
  fi

  interactive_ok=0
  for ws in examples/*/worksheet.md; do
    [ -f "$ws" ] || continue
    dir=$(dirname "$ws")
    name=$(basename "$dir")
    ms="$dir/mark-scheme.md"
    out="$tmp/$name-interactive.html"
    if python3 scripts/render_html.py "$ws" --mark-scheme "$ms" --out "$out" --interactive; then
      if grep -q '<textarea' "$out" && grep -q '<summary>Reveal Mark Scheme</summary>' "$out" && grep -q '<details' "$out" && ! grep -qi '<script' "$out" && ! grep -Eq '(src|href)="https?://' "$out"; then
        interactive_ok=$((interactive_ok + 1))
      else
        bad "$name: interactive HTML missing answer boxes or reveal toggles, or it loads external content"
      fi
    else
      bad "$name: interactive render failed"
    fi
  done
  if [ "$interactive_ok" -ge 9 ]; then ok "interactive revision HTML for $interactive_ok example(s)"; else bad "expected 9 interactive renders, got $interactive_ok"; fi

  if python3 scripts/render_html.py "$sample_ws" --out "$tmp/pdf-empty.html" --pdf '' >/dev/null 2>&1; then
    bad "empty PDF path was accepted"
  else
    ok "empty PDF path refused"
  fi
  if python3 scripts/render_html.py "$sample_ws" --out "$tmp/pdf-dotdot.html" --pdf '../bad.pdf' >/dev/null 2>&1; then
    bad "PDF path containing '..' was accepted"
  else
    ok "PDF path containing '..' refused"
  fi

  pdf_engine=
  for engine in google-chrome chromium chromium-browser weasyprint; do
    if command -v "$engine" >/dev/null 2>&1; then
      pdf_engine=$engine
      break
    fi
  done
  if [ -n "$pdf_engine" ]; then
    if python3 scripts/render_html.py "$sample_ws" --mark-scheme "$sample_ms" --out "$tmp/pdf-source.html" --pdf "$tmp/paper.pdf"; then
      if [ -s "$tmp/paper.pdf" ] && head -c 5 "$tmp/paper.pdf" | grep -q '%PDF-'; then
        ok "--pdf wrote a PDF using $pdf_engine"
      else
        bad "--pdf output is not a PDF"
      fi
    else
      bad "--pdf failed even though $pdf_engine is installed"
    fi
  else
    echo "SKIP  --pdf: no Chrome, Chromium, or WeasyPrint installed."
    if python3 scripts/render_html.py "$sample_ws" --out "$tmp/no-engine.html" --pdf "$tmp/no-engine.pdf" >"$tmp/no-engine.log" 2>&1; then
      bad "--pdf succeeded without a PDF engine"
    else
      if grep -q 'Ctrl+P' "$tmp/no-engine.log" && grep -q 'Save as PDF' "$tmp/no-engine.log" && [ -s "$tmp/no-engine.html" ]; then
        ok "--pdf without an engine explains how to save a PDF from the HTML"
      else
        bad "--pdf without an engine did not give the plain-English fallback"
      fi
    fi
  fi

echo "== SVG plot helper =="
if command -v python3 >/dev/null 2>&1; then
  if [ -x scripts/plot_svg.py ]; then ok "scripts/plot_svg.py is executable"; else bad "scripts/plot_svg.py is not executable"; fi
  if python3 -m py_compile scripts/plot_svg.py; then ok "python3 -m py_compile scripts/plot_svg.py"; else bad "scripts/plot_svg.py failed to compile"; fi
  if python3 scripts/plot_svg.py --help >/dev/null; then ok "plot_svg.py --help"; else bad "plot_svg.py --help failed"; fi
  for sub in triangle grid bar; do
    if python3 scripts/plot_svg.py "$sub" --help >/dev/null; then ok "plot_svg.py $sub --help"; else bad "plot_svg.py $sub --help failed"; fi
  done
  if python3 scripts/plot_svg.py triangle --sides "8 cm,6 cm,x" --angle-at base --angle-label x --out "$tmp/triangle.svg" \
    && python3 scripts/plot_svg.py grid --xmin 0 --xmax 6 --ymin 0 --ymax 1.2 --ystep 0.2 --points "0,0;1,0.2;2,0.4;3,0.6;4,0.8;5,1.0" --connect --out "$tmp/grid.svg" \
    && python3 scripts/plot_svg.py grid --quadratic 1,-2,-3 --out "$tmp/quad.svg" \
    && python3 scripts/plot_svg.py bar --labels "Mon,Tue,Wed" --values 3,7,5 --xlabel Day --ylabel Count --out "$tmp/bar.svg"; then
    ok "plot_svg.py triangle, grid, and bar ran"
  else
    bad "plot_svg.py failed to generate a diagram"
  fi
  for svg in triangle grid quad bar; do
    if [ -s "$tmp/$svg.svg" ] && grep -q '<svg' "$tmp/$svg.svg" && grep -q '</svg>' "$tmp/$svg.svg" && grep -q 'viewBox=' "$tmp/$svg.svg"; then
      ok "$svg.svg is an SVG with a viewBox"
    else
      bad "$svg.svg is not a valid SVG"
    fi
  done
  if grep -q 'Diagram NOT accurately drawn' "$tmp/triangle.svg"; then ok "triangle caption present"; else bad "triangle caption missing"; fi
  if python3 scripts/plot_svg.py triangle --out "../outside.svg" >/dev/null 2>&1; then
    bad "plot_svg.py accepted an output path containing '..'"
  else
    ok "plot_svg.py refused an output path containing '..'"
  fi
  if python3 scripts/plot_svg.py triangle --out '' >/dev/null 2>&1; then
    bad "plot_svg.py accepted an empty output path"
  else
    ok "plot_svg.py refused an empty output path"
  fi
else
  bad "python3 not found; plot_svg.py checks could not run"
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
  if [ -f "$inst/gcse-worksheet-skill/SKILL.md" ] && [ -d "$inst/gcse-worksheet-skill/references" ] && [ -d "$inst/gcse-worksheet-skill/examples" ] && [ -f "$inst/gcse-worksheet-skill/scripts/render_html.py" ] && [ -f "$inst/gcse-worksheet-skill/scripts/plot_svg.py" ]; then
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
