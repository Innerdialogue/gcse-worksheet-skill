---
name: gcse-worksheet-skill
description: Use this when creating, adapting, or checking a UK GCSE worksheet, practice paper, homework, or revision sheet with a separate teacher mark scheme for GCSE Maths, Biology, Chemistry, Physics, Combined Science, English Language, English Literature, History, Geography, Computer Science, Business, or Religious Studies, for AQA, Pearson Edexcel, or OCR, at Foundation or Higher tier, with exam-board command words, realistic mark allocations, and British English.
---

# GCSE Worksheet Skill

Generate exam-grade UK GCSE worksheets and a **separate** teacher mark scheme for the main GCSE subjects, written in British English and matched to the exam board, tier, and target grade band the user asks for.

All questions must be **original**. Never copy or lightly reword past-paper questions, mark schemes, or literary extracts published by AQA, Pearson Edexcel, OCR, or WJEC/Eduqas. Write new exam-style questions and, for English, original unseen passages or clearly identified public-domain extracts.

### Zero-hallucination quote and primary-source rule

This rule is mandatory for **English Literature set texts**, **History primary sources**, and **Religious Studies sacred-text references**.

- If the user provides an extract or quotation, use it **verbatim**. Do not complete, correct, or extend it from memory.
- If no extract is provided, do **not** present wording recalled from memory as a real quotation. Either write a clearly labelled **original unseen passage** or **original practice extract**, or build the questions around theme, character, structure, or context and insert a placeholder such as `[Teacher: insert chosen extract from Act X Scene Y here]`.
- Never fabricate a "real" historical quotation, and never quote Shakespeare, Dickens, Priestley, or another set-text author from memory unless the wording has been checked against a verified text supplied for the task.
- A public-domain extract may be used only when its wording has been checked against a reliable copy and the work is named.
- For Religious Studies, do **not** quote a sacred text from memory. If the user supplies a verified quotation, use it verbatim. Otherwise ask students to refer to a teaching in their own words, or insert a placeholder such as `[Teacher: insert verified sacred-text quotation here]`. Never present invented wording as scripture.

## Reference files (load only what the task needs)

| File | Load it when you need |
| --- | --- |
| [references/exam-boards-and-tiering.md](references/exam-boards-and-tiering.md) | Board differences (AQA, Edexcel, OCR), Foundation vs Higher boundaries, calculator rules, Assessment Objectives |
| [references/command-words.md](references/command-words.md) | What each command word requires and how many marks it usually carries |
| [references/subject-blueprints.md](references/subject-blueprints.md) | Subject-specific structure, question types, and traps for each subject |
| [references/mark-scheme-standards.md](references/mark-scheme-standards.md) | M1/A1/B1/ft notation, level-of-response bands, SPaG marks, misconception notes |
| [references/printable-templates.md](references/printable-templates.md) | Markdown and print-ready A4 HTML/CSS templates for the worksheet and mark scheme |
| [references/quality-checklist.md](references/quality-checklist.md) | The final pre-delivery checklist, including the mandatory Python verification pass |
| [references/spec-topic-index.md](references/spec-topic-index.md) | Specification codes, paper structure, Higher-only boundaries, and AQA 8464 required practicals |
| [references/differentiation-and-send.md](references/differentiation-and-send.md) | Support, Core, and Stretch versions, including a 3-tier pack and SEND scaffolding |
| [references/svg-diagrams.md](references/svg-diagrams.md) | Print-sharp black-and-white inline SVG diagrams, including `scripts/plot_svg.py` |
| [references/gcse-formula-and-data-sheets.md](references/gcse-formula-and-data-sheets.md) | Physics equations to recall vs given, Maths formulae by tier, and Chemistry ions, gas tests, flame tests, and relative atomic masses |

Worked examples to copy the format from:

- [examples/maths-higher-quadratics/worksheet.md](examples/maths-higher-quadratics/worksheet.md) and [mark-scheme.md](examples/maths-higher-quadratics/mark-scheme.md)
- [examples/science-combined-osmosis/worksheet.md](examples/science-combined-osmosis/worksheet.md) and [mark-scheme.md](examples/science-combined-osmosis/mark-scheme.md)
- [examples/english-language-unseen-analysis/worksheet.md](examples/english-language-unseen-analysis/worksheet.md) and [mark-scheme.md](examples/english-language-unseen-analysis/mark-scheme.md)
- [examples/physics-higher-energy-electricity/worksheet.md](examples/physics-higher-energy-electricity/worksheet.md) and [mark-scheme.md](examples/physics-higher-energy-electricity/mark-scheme.md)
- [examples/chemistry-higher-quantitative/worksheet.md](examples/chemistry-higher-quantitative/worksheet.md) and [mark-scheme.md](examples/chemistry-higher-quantitative/mark-scheme.md)
- [examples/computer-science-ocr-j277-algorithms/worksheet.md](examples/computer-science-ocr-j277-algorithms/worksheet.md) and [mark-scheme.md](examples/computer-science-ocr-j277-algorithms/mark-scheme.md)
- [examples/history-aqa-8145-medicine-and-sources/worksheet.md](examples/history-aqa-8145-medicine-and-sources/worksheet.md) and [mark-scheme.md](examples/history-aqa-8145-medicine-and-sources/mark-scheme.md)
- [examples/business-edexcel-1bs0-finance-and-marketing/worksheet.md](examples/business-edexcel-1bs0-finance-and-marketing/worksheet.md) and [mark-scheme.md](examples/business-edexcel-1bs0-finance-and-marketing/mark-scheme.md)
- [examples/religious-studies-aqa-8062-ethics/worksheet.md](examples/religious-studies-aqa-8062-ethics/worksheet.md) and [mark-scheme.md](examples/religious-studies-aqa-8062-ethics/mark-scheme.md)

## Workflow

### 1. Lock the brief

Before writing any question, fix these. If the user left one out, choose a sensible default and **state the assumption** at the top of your reply.

| Item | Options / default |
| --- | --- |
| Subject | Maths, Biology, Chemistry, Physics, Combined Science, English Language, English Literature, History, Geography, Computer Science, Business, Religious Studies |
| Exam board | AQA, Pearson Edexcel, OCR, or "board-neutral" (default: board-neutral, using conventions shared by all three) |
| Tier | Foundation (grades 1–5) or Higher (grades 4–9) for tiered subjects; English, History, Geography, Computer Science, Business, and Religious Studies are untiered |
| Target grade band | e.g. 3–4, 5–6, 7–9; controls difficulty and how much scaffolding |
| Topic / sub-topic | As specific as possible, e.g. "solving quadratics by factorising and the formula" |
| Duration and total marks | Default about 1 mark per 1–1.5 minutes; state both in the header |
| Calculator policy | Maths: state **Non-calculator** or **Calculator**. Science: calculators are allowed; say so |
| Output format | Markdown (default), printable A4 HTML, PDF, accessible print theme, or offline interactive revision HTML from `scripts/render_html.py` |
| Differentiation | Support / Scaffolded, Core (default), Stretch (Grade 8–9), or a 3-tier pack on the same topic |

If the user names a board, follow that board's command words, paper conventions, and mark-scheme style (see the exam-boards reference). Use [references/spec-topic-index.md](references/spec-topic-index.md) to match the specification code, paper structure, and Higher-only boundary. If the request conflicts with the tier (for example, completing the square on a Foundation Maths sheet), say so and offer the nearest tier-appropriate alternative.

If the user asks for Support, Core, Stretch, or a 3-tier pack, follow [references/differentiation-and-send.md](references/differentiation-and-send.md). A 3-tier pack keeps the same topic and tier boundary, and gives each version its own worksheet and mark scheme.

### 2. Build the pedagogical progression

Order the questions so demand rises:

1. **Warm-up / Recall (AO1):** 2–4 short questions worth 1–2 marks each: definitions, facts, single-step techniques.
2. **Core Application (AO2):** structured questions worth 2–4 marks: apply a method, interpret data, explain a process.
3. **Exam-Style Problem Solving / Extended Response (AO3):** multi-step problems, "show that" questions, source or data analysis, and level-of-response questions (6 marks in Science and many Humanities tasks; 8–12 marks in some Humanities and English tasks).
4. **Stretch / Grade 8–9 Challenge (Higher tier or top grade bands only):** one or two questions that need reasoning, an unfamiliar context, or linking ideas. Label it **Stretch**.

Rough mark split: about 25–35% warm-up, 40–50% core, 20–30% exam-style and stretch. Adjust for the target grade band.

### 3. Write the student worksheet

- Put a header block at the top: title, subject, board style, tier, calculator policy, time allowed, **Total marks**, and lines for Name and Date.
- Give every question a number, a command word, and a mark allocation in square brackets, e.g. `[3 marks]`. Use sub-parts (a), (b), (c) where a question has stages.
- Match marks to demand: `[1 mark]` for a single fact or value, `[2 marks]`–`[4 marks]` for methods and explanations, `[6 marks]` for level-of-response Science and short extended answers, up to `[9 marks]` or `[12 marks]` for longer Humanities and English responses.
- Use the command word that matches what is marked (see [references/command-words.md](references/command-words.md)). "State" means no explanation; "Explain" needs reasons; "Show that" gives the answer and marks the working.
- Leave answer space: lines for prose, a working box for calculations, and units printed after the answer line where a unit is expected.
- Give data in tables with units in the headings. If a figure is needed, use a black-and-white inline SVG from [references/svg-diagrams.md](references/svg-diagrams.md), or describe it fully in words. Never refer to a figure that is not there.
- For Support versions, add a worked example, a reminder box, chunked parts, and sentence starters where they help. For Stretch versions, use unseen multi-step problems, proof, or error-spotting, without crossing the tier boundary.
- Keep numbers realistic and suitable for the calculator policy. On non-calculator sheets, choose values that give exact or simple answers.
- Before using a formula, check [references/gcse-formula-and-data-sheets.md](references/gcse-formula-and-data-sheets.md). Do not assume students must recall an equation that the exam gives them, and do not print a formula that students are expected to recall unless the brief asks for a scaffold. Physics equation sheets vary by exam year, so check the current-year exam-board notice when the brief depends on it.
- For a coordinate grid, plotted graph, bar chart, or right-angled triangle, prefer `scripts/plot_svg.py` so the diagram is mathematically exact. See [references/svg-diagrams.md](references/svg-diagrams.md).
- Use British English spelling and conventions throughout: analyse, summarise, colour, metres, standardise, practise (verb), practice (noun), labelled, modelled. Use UK units and contexts.
- Do not reveal answers in the question text, hints, tables, or file names of the student sheet.

### 4. Write the separate Teacher Mark Scheme

Always produce the mark scheme as a **separate document or section that starts on a new page**, never inline beside the student questions.

- Repeat the header details and the total marks.
- **Maths and calculations:** use `M1` (method), `A1` (accuracy, usually dependent on the method mark), `B1` (independent mark), `ft` (follow through), `SC` (special case), `oe` (or equivalent), `cao` (correct answer only), `awrt` (answers which round to), `dep` (dependent), and `isw` (ignore subsequent working). Show acceptable alternative methods.
- **Short science and humanities answers:** give the creditable points, how many are needed per mark, and accepted alternatives.
- **Level-of-response questions (6 marks, and 8/9/12-mark extended responses):** give Level 3 / Level 2 / Level 1 bands with mark ranges and descriptors, plus **indicative content**. Say that indicative content is not a checklist and that levels are judged on the quality of the response. Add SPaG marks only where the real assessment awards them.
- **English:** state the Assessment Objective assessed, the level bands, and indicative ideas with short quotations from the passage.
- For **every** question, add a **Common misconceptions** note: the typical wrong answer or error and why it loses marks.
- Give a final mark total that equals the worksheet header total.

See [references/mark-scheme-standards.md](references/mark-scheme-standards.md).

### 5. Run the Self-Verification Gate (mandatory)

Do all of these before delivering. Fix any failure and check again.

1. **Independent re-solve:** answer every question from scratch without looking at the mark scheme, then compare. For every Maths, Physics, Chemistry, Biology, and Combined Science calculation, equation, percentage change, unit conversion, and mark-total sum, run an explicit `python3` verification pass before finalising the worksheet. Never trust mental arithmetic. Use the template in [references/quality-checklist.md](references/quality-checklist.md). Check significant figures, rounding, and units.
2. **Mark-sum audit:** add the marks on each question and sub-part. The sum must equal the total in the worksheet header and the total in the mark scheme. Each question's mark-scheme marks must add up to the marks printed on that question.
3. **Tier boundary audit:** on Foundation sheets, confirm no Higher-only content appears (for example, in Maths: completing the square, the quadratic formula, sine and cosine rules, circle theorems, conditional probability, histograms with unequal class widths, functions notation, iteration). On Higher sheets, confirm the stretch reaches grades 7–9.
4. **Command word and demand check:** each command word matches what the mark scheme rewards.
5. **Answer-leak check:** the student sheet contains no answers, worked solutions, or mark-scheme notes.
6. **Board and originality check:** content fits the named board and tier; every question and passage is original. For English Literature, History, and Religious Studies, confirm the quote and primary-source rule: supplied extracts are verbatim, and any other passage is labelled as original or left as a teacher placeholder.
7. **Language check:** British English spelling, clear wording, unambiguous questions, accessible layout.

Finish with a short note listing the brief assumptions and confirming the gate checks passed. If any check could not be done, say which one.

### 6. Render printable A4 HTML when asked

If the user wants a printable paper, render the Markdown worksheet and its separate mark scheme:

```sh
python3 scripts/render_html.py <worksheet.md> --mark-scheme <mark-scheme.md> --out <paper.html>
```

The renderer is standard-library Python. It produces a self-contained A4 page with an exam header, right-aligned mark boxes, working lines, and inline SVG diagrams. The teacher mark scheme starts on a new printed page.

Optional modes:

```sh
python3 scripts/render_html.py <worksheet.md> --mark-scheme <mark-scheme.md> --out <paper.html> --pdf <paper.pdf>
python3 scripts/render_html.py <worksheet.md> --mark-scheme <mark-scheme.md> --out <paper.html> --accessible
python3 scripts/render_html.py <worksheet.md> --mark-scheme <mark-scheme.md> --out <revision.html> --interactive
```

- `--pdf <file.pdf>` writes a PDF when headless Chrome, Chromium, or WeasyPrint is installed. It refuses an empty path or a path containing `..`. If no PDF engine is installed, the HTML is still written and the script explains that the user should open the HTML file and press Ctrl+P, then Save as PDF.
- `--accessible` uses a SEND / dyslexia-friendly print theme: Arial or Verdana, 12.5pt body text, line-height 1.65, extra letter and word spacing, a soft cream background on screen, high-contrast printing, uncluttered answer lines, and left-aligned text.
- `--interactive` writes one offline HTML file, with no external scripts, where students type answers and open **Reveal Mark Scheme** only after trying a question.

Generate an exact diagram before rendering when the worksheet needs one:

```sh
python3 scripts/plot_svg.py triangle --sides "8 cm,6 cm,x" --angle-at base --angle-label x
python3 scripts/plot_svg.py grid --quadratic 1,-2,-3
python3 scripts/plot_svg.py bar --labels "Mon,Tue,Wed" --values 3,7,5 --xlabel Day --ylabel Count
```

Paste the SVG into the Markdown worksheet. Use `python3 scripts/plot_svg.py <subcommand> --help` for the options.

## Output checklist

- [ ] Student worksheet with header block, numbered questions, command words, `[n marks]`, and answer space
- [ ] Separate teacher mark scheme with notation or level bands, indicative content, and common misconceptions
- [ ] Mark totals agree everywhere
- [ ] Tier, board, calculator policy, and British English respected
- [ ] Self-Verification Gate completed, including the Python check for Maths and Science calculations
- [ ] Differentiation mode applied when requested
- [ ] Specification code and Higher-only boundary checked when a board is named
