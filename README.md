# gcse-worksheet-skill

[![CI](https://github.com/Innerdialogue/gcse-worksheet-skill/actions/workflows/ci.yml/badge.svg)](https://github.com/Innerdialogue/gcse-worksheet-skill/actions/workflows/ci.yml)

A portable AI agent skill for generating exam-grade UK GCSE worksheets and separate teacher mark schemes. It gives an agent the exam-board context, command words, tiering rules, mark-scheme notation, and checking steps needed to write original, exam-style worksheets in British English.

## What the skill does

- Locks the brief: subject, exam board, tier or grade band, topic, duration, total marks, calculator policy, and output format.
- Builds a rising progression: warm-up and recall (AO1), core application (AO2), exam-style problem solving or extended response (AO3), and an optional Higher-tier stretch.
- Uses UK GCSE command words, realistic mark allocations, answer space, and British English spelling.
- Always writes a **separate** teacher mark scheme with M1/A1/B1/ft notation or level-of-response bands, indicative content, and common misconceptions.
- Runs a self-verification gate: independent re-solve, mark-sum audit, tier boundary audit, and answer-leak check.
- Checks specification codes and Higher-only boundaries with a public spec-structure index.
- Requires a Python (`python3`) verification pass for Maths and Science calculations, equations, percentage changes, unit conversions, and mark totals.
- Can produce Support, Core, and Stretch versions, or a 3-tier pack, on the same topic.
- Can include print-sharp inline SVG exam diagrams, including exact triangles, grids, plotted graphs, and bar charts from `scripts/plot_svg.py`.
- Uses a formula and data reference so recall, given, Higher-only, and separate-science boundaries are not mixed up.
- Follows a zero-hallucination quote rule for English Literature set texts, History primary sources, and Religious Studies sacred-text references.
- Can render a worksheet and its mark scheme as print-ready A4 HTML with `scripts/render_html.py`.
- Can export a PDF with `--pdf` when Chrome, Chromium, or WeasyPrint is installed, use an accessible SEND print theme with `--accessible`, and build an offline interactive revision page with `--interactive`.

## Subjects and boards

| Area | Coverage |
| --- | --- |
| GCSE Maths | Foundation (Grades 1–5) and Higher (Grades 4–9); Number, Algebra, Ratio/Proportion/Rates of Change, Geometry and Measures, Probability, Statistics; calculator and non-calculator |
| GCSE Sciences | Biology, Chemistry, Physics, Combined Science; required/core practicals, maths in science, 6-mark level-of-response questions |
| GCSE English | English Language unseen analysis, creative and transactional writing; English Literature essays and poetry; AO1–AO6 and SPaG |
| Other main subjects | History, Geography, Computer Science, Business, Religious Studies: source and case-study questions, extended responses, SPaG where awarded |
| Exam boards | AQA, Pearson Edexcel, and OCR, with board-neutral defaults |

## Repository layout

```
gcse-worksheet-skill/
├── SKILL.md                  # the skill: workflow, rules, and self-verification gate
├── references/               # exam-board context loaded as needed
│   ├── exam-boards-and-tiering.md
│   ├── command-words.md
│   ├── subject-blueprints.md
│   ├── mark-scheme-standards.md
│   ├── printable-templates.md
│   ├── quality-checklist.md
│   ├── spec-topic-index.md
│   ├── differentiation-and-send.md
│   ├── svg-diagrams.md
│   └── gcse-formula-and-data-sheets.md
├── examples/                 # original worked worksheets with separate mark schemes
│   ├── maths-higher-quadratics/
│   ├── science-combined-osmosis/
│   ├── english-language-unseen-analysis/
│   ├── physics-higher-energy-electricity/
│   ├── chemistry-higher-quantitative/
│   ├── computer-science-ocr-j277-algorithms/
│   ├── history-aqa-8145-medicine-and-sources/
│   ├── business-edexcel-1bs0-finance-and-marketing/
│   └── religious-studies-aqa-8062-ethics/
├── scripts/
│   ├── install.sh
│   ├── install.ps1
│   ├── render_html.py
│   ├── plot_svg.py
│   └── verify.sh
├── docs/
│   └── preview-a4.png
├── README.md
├── AGENTS.md
├── llms.txt
├── LICENSE
└── .github/workflows/ci.yml
```

## Quick install

Clone this repository, then from its root:

```sh
# Install for Cursor (~/.cursor/skills/gcse-worksheet-skill, the default target)
sh scripts/install.sh

# Install for Claude Code (~/.claude/skills) or Codex (~/.codex/skills)
sh scripts/install.sh --target claude
sh scripts/install.sh --target codex

# Install into any directory, or preview without writing anything
sh scripts/install.sh --target ./my-skills
sh scripts/install.sh --target cursor --dry-run
```

On Windows (PowerShell):

```powershell
powershell -ExecutionPolicy Bypass -File scripts/install.ps1
powershell -ExecutionPolicy Bypass -File scripts/install.ps1 -Target claude
powershell -ExecutionPolicy Bypass -File scripts/install.ps1 -Target ./my-skills -DryRun
```

The installer copies `SKILL.md`, `references/`, `examples/`, `scripts/render_html.py`, and `scripts/plot_svg.py` into `<target>/gcse-worksheet-skill/`. If that folder already exists, it is replaced with the version from this repository. The installer refuses to install into this repository itself and refuses to replace a symbolic link. Run `sh scripts/install.sh --help` for all options.

You can also copy `SKILL.md`, `references/`, `examples/`, `scripts/render_html.py`, and `scripts/plot_svg.py` by hand into a folder named `gcse-worksheet-skill` inside your agent's skills directory.

## Printable A4 HTML

Render a worksheet, and optionally its mark scheme, with the standard-library renderer:

```sh
python3 scripts/render_html.py examples/science-combined-osmosis/worksheet.md --mark-scheme examples/science-combined-osmosis/mark-scheme.md --out osmosis-paper.html
```

The HTML uses A4 page size, an exam header with Name, Date, Tier, Time allowed, and Total marks, right-aligned mark boxes, and dotted answer lines. If a mark scheme is included, it starts on a new printed page. Inline SVG diagrams are kept. Optional flags:

```sh
python3 scripts/render_html.py examples/maths-higher-quadratics/worksheet.md --mark-scheme examples/maths-higher-quadratics/mark-scheme.md --out maths-paper.html --pdf maths-paper.pdf
python3 scripts/render_html.py examples/maths-higher-quadratics/worksheet.md --mark-scheme examples/maths-higher-quadratics/mark-scheme.md --out maths-accessible.html --accessible
python3 scripts/render_html.py examples/maths-higher-quadratics/worksheet.md --mark-scheme examples/maths-higher-quadratics/mark-scheme.md --out maths-revision.html --interactive
```

`--pdf` uses headless Chrome, Chromium, or WeasyPrint when one is installed. If none is installed, the HTML file is still written and the script tells you to open it and press Ctrl+P, then Save as PDF. `--accessible` applies a SEND / dyslexia-friendly theme. `--interactive` writes a single offline revision page with answer boxes and **Reveal Mark Scheme** toggles.

## A4 preview

Page 1 of the Maths Higher quadratics paper, rendered with `scripts/render_html.py` and printed to PDF with headless Chrome:

![A4 preview of the Maths Higher quadratics worksheet](docs/preview-a4.png)

## Examples

| Example | Worksheet | Mark scheme |
| --- | --- | --- |
| AQA-style Higher tier Maths, quadratics, 25 marks, 30 minutes, non-calculator | [worksheet.md](examples/maths-higher-quadratics/worksheet.md) | [mark-scheme.md](examples/maths-higher-quadratics/mark-scheme.md) |
| AQA-style Combined Science Biology, osmosis, Foundation/Higher crossover, 20 marks, with a required practical calculation and a 6-mark question | [worksheet.md](examples/science-combined-osmosis/worksheet.md) | [mark-scheme.md](examples/science-combined-osmosis/mark-scheme.md) |
| AQA-style English Language unseen fiction analysis, 28 marks, AO1, AO2, and AO4 | [worksheet.md](examples/english-language-unseen-analysis/worksheet.md) | [mark-scheme.md](examples/english-language-unseen-analysis/mark-scheme.md) |
| AQA-style Physics Higher tier, energy and electricity, 25 marks, 30 minutes, calculator allowed, with an exact I–V graph | [worksheet.md](examples/physics-higher-energy-electricity/worksheet.md) | [mark-scheme.md](examples/physics-higher-energy-electricity/mark-scheme.md) |
| AQA-style separate Chemistry Higher tier, quantitative chemistry, 22 marks, 25 minutes, calculator allowed | [worksheet.md](examples/chemistry-higher-quantitative/worksheet.md) | [mark-scheme.md](examples/chemistry-higher-quantitative/mark-scheme.md) |
| OCR J277-style Computer Science, algorithms and programming, 24 marks, 30 minutes, non-calculator | [worksheet.md](examples/computer-science-ocr-j277-algorithms/worksheet.md) | [mark-scheme.md](examples/computer-science-ocr-j277-algorithms/mark-scheme.md) |
| AQA 8145-style History, medicine in Britain and an original practice source, 28 marks including 4 SPaG | [worksheet.md](examples/history-aqa-8145-medicine-and-sources/worksheet.md) | [mark-scheme.md](examples/history-aqa-8145-medicine-and-sources/mark-scheme.md) |
| Pearson Edexcel 1BS0-style Business, finance and marketing, 28 marks, with verified calculations | [worksheet.md](examples/business-edexcel-1bs0-finance-and-marketing/worksheet.md) | [mark-scheme.md](examples/business-edexcel-1bs0-finance-and-marketing/mark-scheme.md) |
| AQA 8062-style Religious Studies, crime and punishment, 27 marks including 3 SPaG | [worksheet.md](examples/religious-studies-aqa-8062-ethics/worksheet.md) | [mark-scheme.md](examples/religious-studies-aqa-8062-ethics/mark-scheme.md) |

All questions and the English passage are original. No past-paper text is reproduced.

## Prerequisites

- To install: a POSIX shell (`sh`, for example `dash` or `bash`) for `scripts/install.sh`, or Windows PowerShell for `scripts/install.ps1`.
- To use the skill: an AI agent that reads `SKILL.md` skill folders.
- `git` to clone this repository (or download it as an archive).
- `python3` is needed for `scripts/render_html.py` and `scripts/plot_svg.py`, and for the numerical and renderer checks in `scripts/verify.sh`.

## Verifying

From the repository root:

```sh
sh scripts/verify.sh
```

The script checks the `SKILL.md` frontmatter, resolves relative Markdown links in `SKILL.md`, `README.md`, `AGENTS.md`, `llms.txt`, `references/`, and `examples/`, checks that every example worksheet has a paired mark scheme with the same total marks and that question marks add up to that total, recomputes the numerical answers when `python3` is available, compiles `scripts/render_html.py`, renders all nine example papers to HTML, checks the accessible and interactive modes, and checks PDF export when a PDF engine is installed, compiles and runs `scripts/plot_svg.py` in a temporary directory, and tests `scripts/install.sh` syntax, `--dry-run`, and installation into a temporary directory.

CI runs `sh scripts/verify.sh` on every push and pull request to `main` (see [`.github/workflows/ci.yml`](.github/workflows/ci.yml)).

## Tested Hosts

| Host | Status |
| --- | --- |
| Cursor | Not yet tested |
| Claude Code | Not yet tested |
| Codex | Not yet tested |
| Windows PowerShell (`scripts/install.ps1`) | Not yet tested |

The default target directories follow each host's documented user-level skills location; installing into them and loading the skill has not been tested end to end in any host.

## Licence

This repository is licensed under the [MIT licence](LICENSE), `Copyright (c) 2026 innerdialogue`.

The skill content is original guidance. Exam board names are used only to describe the assessments the skill supports. This project is not affiliated with or endorsed by AQA, Pearson Edexcel, or OCR.
