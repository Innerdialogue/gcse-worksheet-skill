# Quality checklist

Run this checklist before delivering any worksheet. It is the detailed form of the Self-Verification Gate in [SKILL.md](../SKILL.md).

## 1. Brief

- [ ] Subject, exam board (or board-neutral), tier or grade band, topic, duration, total marks, calculator policy, and output format are fixed.
- [ ] Any assumptions are stated to the user.

## 2. Independent re-solve

- [ ] Every question has been answered from scratch, without looking at the mark scheme.
- [ ] Every numerical answer has been recomputed with Python (`python3`). Mental arithmetic is not enough. See the mandatory Python verification pass below.
- [ ] Units, unit conversions, rounding, significant figures, and decimal places are correct.
- [ ] Algebra has been checked by substitution where possible.
- [ ] "Show that" results follow from the working.
- [ ] Trace tables, binary conversions, and truth tables have been traced step by step.
- [ ] The independent answers match the mark scheme.

## 3. Mark-sum audit

- [ ] Each question's mark-scheme marks add up to the marks printed on that question.
- [ ] The question marks add up to the worksheet header total.
- [ ] The mark scheme total equals the worksheet header total.
- [ ] Level bands cover the full range of marks for each level-of-response question.

## 4. Tier and grade boundary audit

- [ ] Foundation worksheets contain no Higher-only content.
- [ ] Higher worksheets include demand up to the target grade band, with a stretch question where appropriate.
- [ ] Untiered subjects are pitched to the target grade band.
- [ ] Non-calculator Maths questions can be done without a calculator.

## 5. Mark scheme quality

- [ ] The mark scheme is separate from the student worksheet.
- [ ] Maths and calculations use M1/A1/B1/ft notation with acceptable alternatives.
- [ ] Level-of-response questions have level descriptors and indicative content, and say indicative content is not a checklist.
- [ ] Every question has a common misconceptions note.
- [ ] English questions state the Assessment Objective.

## 6. Answer leaks

- [ ] The student worksheet contains no answers, worked solutions, or hints that give the answer away.
- [ ] Tables, diagrams, and file names do not reveal answers.

## 7. Originality and accuracy

- [ ] All questions, passages, sources, and scenarios are original, not copied or lightly reworded from board materials.
- [ ] Factual content (science, history, geography, business) is accurate.
- [ ] Formulae match [gcse-formula-and-data-sheets.md](gcse-formula-and-data-sheets.md): recall vs given, Higher-only, and separate-science-only boundaries.

### Quote and primary-source rule (English Literature, History, and Religious Studies)

- [ ] If the user supplied an extract or quotation, it is used verbatim.
- [ ] If no extract was supplied, the worksheet uses a clearly labelled original unseen passage or practice extract, or a placeholder such as `[Teacher: insert chosen extract from Act X Scene Y here]`.
- [ ] No quotation is presented as a real set-text line or historical source from memory.
- [ ] No fabricated "real" historical quotation appears.
- [ ] Religious Studies does not present a sacred-text quotation recalled from memory. A supplied verified quotation is verbatim; otherwise the worksheet asks for a teaching in the student's own words or uses a teacher placeholder.
- [ ] Board-specific terms are correct (for example required practical vs core practical).

## 8. Clarity and accessibility

- [ ] Each question has a clear command word and mark allocation.
- [ ] Wording is unambiguous and suitable for the age group.
- [ ] Every figure, table, or source referred to is present or fully described.
- [ ] Answer space is sufficient.
- [ ] Layout is clean for printing on A4.

## 9. British English

- [ ] Spelling is British: analyse, summarise, colour, metre, litre, standardise, labelled, modelled, practise (verb), practice (noun), centre, programme (except computer program).
- [ ] UK conventions: dates, units, currency (£), and contexts where relevant.

## 10. Mandatory Python verification pass (Maths and Science)

Before finalising any Maths, Physics, Chemistry, Biology, or Combined Science worksheet, run an explicit `python3` check. Do this for every calculation, equation, percentage change, unit conversion, and mark-total sum. Never trust mental arithmetic.

- [ ] Each numerical answer in the mark scheme was printed by Python and matches the mark scheme.
- [ ] Units, percentage changes, and unit conversions were included in that check.
- [ ] Each question's marks, and the worksheet and mark-scheme totals, were summed in Python.
- [ ] Any mismatch was fixed, and the check was run again.

Use a short script like this, with the worksheet's own values:

```python
from fractions import Fraction

start = Fraction("4.80")
end = Fraction("5.28")
percentage_change = (end - start) / start * 100
print("percentage change:", percentage_change)

question_marks = [2, 1, 3, 2, 2, 2, 2, 6]
print("mark total:", sum(question_marks))
assert sum(question_marks) == 20
```

For algebra, substitute the proposed solutions back into the equation and check that the result is 0. For a unit conversion, print both the converted value and the unit. Record that the Python pass was done in the delivery note.
