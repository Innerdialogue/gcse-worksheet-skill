# gcse-worksheet-skill: agent instructions

## Purpose

This repository contains one portable AI agent skill, `gcse-worksheet-skill`, for generating UK GCSE worksheets and separate teacher mark schemes. `SKILL.md` is at the repository root, with deeper context in `references/` and original worked examples in `examples/`.

## Repository layout

```
gcse-worksheet-skill/
├── SKILL.md                  # skill instructions (frontmatter name: gcse-worksheet-skill)
├── references/               # exam boards and tiering, command words, subject blueprints,
│                             # mark scheme standards, printable templates, quality checklist,
│                             # spec-topic index, differentiation and SEND, SVG diagrams,
│                             # GCSE formula and data sheets
├── examples/
│   └── <example>/
│       ├── worksheet.md      # student worksheet
│       └── mark-scheme.md    # separate teacher mark scheme
├── scripts/
│   ├── install.sh            # POSIX sh installer (--target, --dry-run, --help)
│   ├── install.ps1           # Windows PowerShell installer (-Target, -DryRun, -Help)
│   ├── render_html.py        # A4 HTML renderer, with --pdf, --accessible, and --interactive
│   ├── plot_svg.py           # deterministic SVG triangles, grids, and bar charts
│   └── verify.sh             # verification script
├── docs/
│   └── preview-a4.png        # page 1 of the rendered Maths Higher quadratics paper
├── README.md
├── AGENTS.md
├── llms.txt
├── LICENSE                   # MIT licence
└── .github/workflows/ci.yml  # read-only CI (contents: read)
```

## Verifying changes

```sh
sh scripts/verify.sh
dash scripts/verify.sh
sh -n scripts/install.sh
```

`scripts/verify.sh` checks the frontmatter, relative links, paired example files, mark totals, numerical answers (when `python3` is available), the HTML renderer, and the installer. It exits non-zero on any failure. Do not weaken its checks to make a run pass; fix the cause instead.

## Rules for agents editing this repository

- Keep `SKILL.md` at the repository root, with frontmatter `name: gcse-worksheet-skill` and a single-line, non-empty `description`.
- Keep every `examples/<name>/worksheet.md` paired with `mark-scheme.md`, and keep the mark totals consistent.
- Recompute every numerical answer, unit, and mark allocation in examples before changing them. Use Python or another independent method.
- Keep `scripts/install.sh` and `scripts/verify.sh` POSIX `sh` / `dash` compatible and executable.
- Keep `scripts/render_html.py` and `scripts/plot_svg.py` standard-library only, executable, and safe against empty inputs and paths containing `..`.
- Keep the ten reference files listed in `SKILL.md`, including the specification-code index, differentiation guide, SVG diagram guide, and formula and data sheets.
- Keep the quote and primary-source rule in `SKILL.md` and `references/quality-checklist.md`, including Religious Studies sacred-text references.
- Keep all nine example pairs, including History, Business, and Religious Studies, and keep `docs/preview-a4.png` as a real render of the Maths Higher quadratics paper.
- Keep the installer safe: it must refuse to install into this repository and must not replace symbolic links.
- Keep CI read-only: `permissions: contents: read`, with no deploy steps, publishing, or secrets.

## Privacy, copyright, and accuracy rules

- Use `Innerdialogue` / `innerdialogue` only for the owner or author. Never add personal names, personal email addresses, private URLs, or personal teaching or employer details.
- Write original questions, passages, sources, and scenarios. Do not copy or lightly reword past papers, mark schemes, or copyrighted literary extracts from AQA, Pearson Edexcel, OCR, or any other board or publisher.
- Keep GCSE content accurate, including tier boundaries, command words, and mark allocations.
- Use British English spelling.
- Keep the `LICENSE` (MIT, `Copyright (c) 2026 innerdialogue`) unchanged unless the owner decides otherwise.
