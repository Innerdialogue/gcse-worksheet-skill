# Printable templates

Use these templates for the student worksheet and the separate teacher mark scheme. Keep the student worksheet and the mark scheme separate: either two files, or one HTML document where the mark scheme starts on a new printed page.

## Markdown worksheet template

```markdown
# [Subject] — [Topic]

| | |
| --- | --- |
| **Exam board style** | [AQA / Pearson Edexcel / OCR / Board-neutral] |
| **Tier** | [Foundation (Grades 1–5) / Higher (Grades 4–9) / Untiered] |
| **Calculator** | [Non-calculator / Calculator allowed] |
| **Time allowed** | [30 minutes] |
| **Total marks** | [25] |

**Name:** ______________________________  **Date:** ________________

---

## Section A: Warm-up and recall

**1.** [Command word] ... **[1 mark]**

Answer: ______________________________________________

**2.** [Command word] ... **[2 marks]**

______________________________________________________

______________________________________________________

## Section B: Core application

**3.** (a) [Command word] ... **[2 marks]**

Working:

<br>

______________________________________________________

(b) [Command word] ... **[3 marks]**

Working:

______________________________________________________

Answer: ____________________ [unit]

## Section C: Exam-style problem solving

**4.** [Command word] ... **[4 marks]**

## Section D: Stretch (Higher tier)

**5.** [Command word] ... **[3 marks]**

---

**End of worksheet. Total: [25] marks.**
```

## Markdown mark scheme template

```markdown
# Teacher Mark Scheme — [Subject] — [Topic]

| | |
| --- | --- |
| **Exam board style** | [...] |
| **Tier** | [...] |
| **Total marks** | [25] |

Notation: M1 method, A1 accuracy, B1 independent, ft follow through, oe or equivalent.

**1.** [answer] **B1** **[1 mark]**
*Common misconceptions:* ...

**2.** [method] **M1**
[answer] **A1** **[2 marks]**
*Common misconceptions:* ...

...

**Total: [25] marks.**
```

## Print-ready A4 HTML/CSS template

Save as HTML and print to A4. The mark scheme is inside `<section class="mark-scheme">`, which starts on a new page when printed. To print only the student worksheet, hide the mark scheme with the optional rule shown in the comment.

```html
<!DOCTYPE html>
<html lang="en-GB">
<head>
<meta charset="utf-8">
<title>GCSE Worksheet</title>
<style>
  @page { size: A4; margin: 16mm; }
  body { font-family: Arial, Helvetica, sans-serif; font-size: 11.5pt; line-height: 1.4; color: #000; }
  h1 { font-size: 18pt; margin: 0 0 6pt; }
  h2 { font-size: 13.5pt; margin: 14pt 0 6pt; border-bottom: 1px solid #000; }
  table.header { width: 100%; border-collapse: collapse; margin-bottom: 8pt; }
  table.header th, table.header td { border: 1px solid #000; padding: 4pt 6pt; text-align: left; }
  .name-line { margin: 8pt 0 12pt; }
  .question { margin: 10pt 0 14pt; page-break-inside: avoid; }
  .marks { float: right; font-weight: bold; }
  .lines .line { border-bottom: 1px solid #777; height: 22pt; }
  .working { border: 1px solid #000; min-height: 90pt; margin-top: 4pt; }
  .answer-box { border: 1px solid #000; padding: 4pt 6pt; margin-top: 4pt; min-height: 24pt; }
  table.data { border-collapse: collapse; margin: 6pt 0; }
  table.data th, table.data td { border: 1px solid #000; padding: 3pt 8pt; }
  .mark-scheme { page-break-before: always; break-before: page; }
  .misconception { font-style: italic; }
  /* To print the student worksheet only, uncomment:
  @media print { .mark-scheme { display: none; } }
  */
</style>
</head>
<body>

<section class="worksheet">
  <h1>[Subject] — [Topic]</h1>
  <table class="header">
    <tr><th>Exam board style</th><td>[Board]</td><th>Tier</th><td>[Tier]</td></tr>
    <tr><th>Calculator</th><td>[Policy]</td><th>Time allowed</th><td>[30 minutes]</td></tr>
    <tr><th>Total marks</th><td>[25]</td><th>Score</th><td>______ / [25]</td></tr>
  </table>
  <p class="name-line"><strong>Name:</strong> ______________________________ &nbsp; <strong>Date:</strong> ________________</p>

  <h2>Section A: Warm-up and recall</h2>
  <div class="question">
    <span class="marks">[1 mark]</span>
    <p><strong>1.</strong> [Command word] ...</p>
    <div class="lines"><div class="line"></div></div>
  </div>

  <h2>Section B: Core application</h2>
  <div class="question">
    <span class="marks">[3 marks]</span>
    <p><strong>2.</strong> [Command word] ...</p>
    <div class="working"></div>
    <div class="answer-box">Answer: ______________________ [unit]</div>
  </div>
</section>

<section class="mark-scheme">
  <h1>Teacher Mark Scheme — [Subject] — [Topic]</h1>
  <p><strong>Total marks:</strong> [25]</p>
  <div class="question">
    <p><strong>1.</strong> [answer] <strong>B1</strong> [1 mark]</p>
    <p class="misconception">Common misconceptions: ...</p>
  </div>
  <p><strong>Total: [25] marks.</strong></p>
</section>

</body>
</html>
```

## Layout guidance

- Use A4, readable fonts, and black text on white for printing.
- Keep each question together on one page where possible (`page-break-inside: avoid`).
- Put the mark allocation at the right-hand side or end of the question, consistently.
- Give enough answer lines: about one per mark for short answers, more for extended responses, and a working box for calculations.
- Number lines of a reading passage if questions refer to lines.
- Never put answers or mark-scheme notes on the student pages.
