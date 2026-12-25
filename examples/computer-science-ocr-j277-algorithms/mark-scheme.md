# Teacher Mark Scheme — GCSE Computer Science — Algorithms and Programming

| | |
| --- | --- |
| **Exam board style** | OCR J277-style |
| **Tier** | Untiered |
| **Calculator** | Non-calculator |
| **Time allowed** | 30 minutes |
| **Total marks** | 24 |

**Notation:** B1 independent mark; oe or equivalent. Award marks for the idea, not for matching the wording below.

---

## Section A: Warm-up and recall

**1.** Describe how a linear search works. **[2 marks]**

Start at the beginning of the list **B1**

Compare each item in turn with the target until the item is found or the end of the list is reached **B1**

*Common misconceptions:* Saying the list must be sorted. Describing a binary search instead.

**2.** Describe how a binary search works. **[3 marks]**

The list must be in order **B1**

Compare the target with the middle item **B1**

If it is not the target, discard the half that cannot contain the target, and repeat on the remaining half until the item is found or no items remain **B1**

*Common misconceptions:* Omitting that the list must be ordered. Saying the search always checks every item.

**3.** Advantage and limitation of a binary search. **[2 marks]**

Advantage: it is usually faster than a linear search on a large list, because it discards half of the remaining items each time **B1**

Limitation: the list must be sorted before the search can be used **B1** (oe: it is more complex to implement)

*Common misconceptions:* Saying a binary search works on an unsorted list. Saying a linear search is always faster.

## Section B: Core application

**4. (a)** Split the list. **[2 marks]**

First split: (9, 4) and (7, 2) **B1**

Second split: (9), (4), (7), (2) **B1**

*Common misconceptions:* Splitting into unequal groups without showing single-item lists. Sorting during the split stage.

**4. (b)** Merge the sub-lists. **[2 marks]**

Merge pairs: (4, 9) and (2, 7) **B1**

Merge those lists: (2, 4, 7, 9) **B1**

*Common misconceptions:* Merging without comparing the front items, giving an unsorted list. Writing the final list only, with no merge stages (B1 for the correct final list if the pairwise merges are missing).

**Check:** sorting 9, 4, 7, 2 gives 2, 4, 7, 9.

**5.** Trace table. **[6 marks]**

| i | number | total | count | mean | output |
| --- | --- | --- | --- | --- | --- |
| | | 0 | 0 | | |
| 0 | 6 | 6 | 1 | | |
| 1 | 3 | 6 | 1 | | |
| 2 | 8 | 14 | 2 | | |
| 3 | 5 | 14 | 2 | | |
| 4 | 10 | 24 | 3 | | |
| | | | | 8 | 8 |

Award **B1** for the column of `i` values 0, 1, 2, 3, 4.

Award **B1** for the column of `number` values 6, 3, 8, 5, 10.

Award **B1** for `total` becoming 6, then 14, then 24, and staying unchanged when the number is odd.

Award **B1** for `count` becoming 1, then 2, then 3, and staying unchanged when the number is odd.

Award **B1** for `mean` = 8.

Award **B1** for output = 8.

Allow follow through if an earlier arithmetic slip is carried forward consistently, except that the output mark needs the printed value to match the candidate's mean.

*Common misconceptions:* Adding every number, including the odd values, so total becomes 32. Treating `MOD 2 == 0` as a test for odd numbers. Dividing by 5 instead of by `count`. Starting the index at 1, so the wrong items are read.

**Check:** the even values are 6, 8 and 10. Their total is 24 and there are 3 of them, so the mean is 24 / 3 = 8.

## Section C: Exam-style programming

**6.** Algorithm with validation. **[5 marks]**

Example answer in OCR Exam Reference Language:

```
mark = input("Enter a mark")
while mark < 0 OR mark > 100
    print("Invalid mark")
    mark = input("Enter a mark")
endwhile
if mark >= 50 then
    print("Pass")
else
    print("Fail")
endif
```

- Input of a mark **B1**
- A loop that repeats while the mark is outside 0 to 100 **B1**
- The boundary conditions include 0 and 100 as valid (for example `< 0` and `> 100`, or `>= 0` and `<= 100` for the valid case) **B1**
- A new input inside the loop, so an invalid mark can be replaced **B1**
- Output `Pass` when the mark is 50 or more, and `Fail` otherwise **B1**

Accept a high-level language with equivalent logic. Accept a validation message that is different, if it is clearly a rejection of an invalid mark.

*Common misconceptions:* Using `<` and `>` so that 0 or 100 is rejected. Checking the range once with `if` instead of looping. Outputting Pass for marks above 50 only, so that 50 fails. Asking for input once, outside the loop, so the loop never ends.

**7.** Two ways a program can be made more robust. **[2 marks]**

Any two from:

- input validation **B1**
- authentication **B1**
- testing, including normal, boundary and erroneous data **B1**
- anticipating misuse **B1**

*Common misconceptions:* Giving efficiency features, such as using fewer variables, which do not make the program robust. Repeating the same idea twice.

---

## Mark summary

| Question | Marks |
| --- | --- |
| 1 | 2 |
| 2 | 3 |
| 3 | 2 |
| 4 | 4 |
| 5 | 6 |
| 6 | 5 |
| 7 | 2 |
| **Total** | **24** |

**Total: 24 marks.**
