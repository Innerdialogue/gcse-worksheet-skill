# GCSE Computer Science — Algorithms and Programming

| | |
| --- | --- |
| **Exam board style** | OCR J277-style |
| **Tier** | Untiered |
| **Calculator** | Non-calculator |
| **Time allowed** | 30 minutes |
| **Total marks** | 24 |

**Name:** ______________________________  **Date:** ________________

*Answer all questions. Write algorithms in OCR Exam Reference Language or in a high-level programming language.*

*Paper style: OCR GCSE Computer Science J277/02, Computational thinking, algorithms and programming.*

---

## Section A: Warm-up and recall

**1.** Describe how a linear search finds an item in a list. **[2 marks]**

______________________________________________________

______________________________________________________

**2.** Describe how a binary search finds an item in a list. **[3 marks]**

______________________________________________________

______________________________________________________

______________________________________________________

**3.** Give **one** advantage of a binary search compared with a linear search, and **one** limitation of a binary search. **[2 marks]**

Advantage: ___________________________________________

Limitation: ___________________________________________

## Section B: Core application

**4.** A merge sort is used to sort this list into ascending order:

9, 4, 7, 2

**(a)** Show how the list is split until each sub-list contains one item. **[2 marks]**

______________________________________________________

______________________________________________________

**(b)** Show how the sub-lists are merged to give the sorted list. **[2 marks]**

______________________________________________________

______________________________________________________

**5.** The algorithm below is written in OCR Exam Reference Language.

The array `data` is indexed from 0 and contains:

| Index | 0 | 1 | 2 | 3 | 4 |
| --- | --- | --- | --- | --- | --- |
| `data` | 6 | 3 | 8 | 5 | 10 |

```
total = 0
count = 0
for i = 0 to 4
    number = data[i]
    if number MOD 2 == 0 then
        total = total + number
        count = count + 1
    endif
next i
mean = total / count
print(mean)
```

Complete the trace table. **[6 marks]**

| i | number | total | count | mean | output |
| --- | --- | --- | --- | --- | --- |
| | | 0 | 0 | | |
| | | | | | |
| | | | | | |
| | | | | | |
| | | | | | |
| | | | | | |
| | | | | | |

## Section C: Exam-style programming

**6.** Write an algorithm that:

- asks the user to enter a mark
- keeps asking until the mark is from 0 to 100 inclusive
- outputs `Pass` if the mark is 50 or more, otherwise outputs `Fail`. **[5 marks]**

<br>

<br>

<br>

<br>

______________________________________________________

**7.** State **two** ways a program can be made more robust. **[2 marks]**

1. ______________________________________________________

2. ______________________________________________________

---

**End of worksheet. Total: 24 marks.**
