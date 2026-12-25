# Inline SVG exam diagrams

Use these black-and-white templates when a worksheet needs a figure. Paste the SVG directly into the Markdown worksheet. [scripts/render_html.py](../scripts/render_html.py) passes an inline `<svg>...</svg>` block through to the printed HTML without escaping it.

Rules:

- Give every SVG an explicit `viewBox`, and set `width` so it fits an A4 page.
- Use `stroke="#000"` and `fill="none"` or `fill="#fff"` for lines and shapes. Use black text only.
- Set `font-family="sans-serif"` on text.
- Add the caption **Diagram NOT accurately drawn** under geometry figures that are sketches, unless the question says the diagram is drawn to scale.
- Do not put answers, missing values that the question asks for, or mark-scheme notes in the diagram.
- Refer to the figure in the question, for example "The diagram shows ...".
- Keep labels short. Place them outside the shape where possible.

## Right-angled triangle

```html
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 280 200" width="280" role="img" aria-label="Right-angled triangle ABC">
  <polygon points="40,160 220,160 40,40" fill="none" stroke="#000" stroke-width="2"/>
  <polyline points="40,144 56,144 56,160" fill="none" stroke="#000" stroke-width="1.5"/>
  <text x="24" y="176" font-family="sans-serif" font-size="16">A</text>
  <text x="226" y="176" font-family="sans-serif" font-size="16">B</text>
  <text x="24" y="36" font-family="sans-serif" font-size="16">C</text>
  <text x="118" y="182" font-family="sans-serif" font-size="15">8 cm</text>
  <text x="8" y="108" font-family="sans-serif" font-size="15">6 cm</text>
  <text x="140" y="92" font-family="sans-serif" font-size="15">x</text>
  <text x="40" y="198" font-family="sans-serif" font-size="12">Diagram NOT accurately drawn</text>
</svg>
```

Change the side labels to match the question. If a length is unknown, label it with a letter such as `x`.

## Coordinate axes grid

```html
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 260 260" width="260" role="img" aria-label="Coordinate grid from -4 to 4">
  <g stroke="#000" stroke-width="0.6">
    <line x1="30" y1="30" x2="30" y2="230"/>
    <line x1="55" y1="30" x2="55" y2="230"/>
    <line x1="80" y1="30" x2="80" y2="230"/>
    <line x1="105" y1="30" x2="105" y2="230"/>
    <line x1="130" y1="30" x2="130" y2="230"/>
    <line x1="155" y1="30" x2="155" y2="230"/>
    <line x1="180" y1="30" x2="180" y2="230"/>
    <line x1="205" y1="30" x2="205" y2="230"/>
    <line x1="230" y1="30" x2="230" y2="230"/>
    <line x1="30" y1="30" x2="230" y2="30"/>
    <line x1="30" y1="55" x2="230" y2="55"/>
    <line x1="30" y1="80" x2="230" y2="80"/>
    <line x1="30" y1="105" x2="230" y2="105"/>
    <line x1="30" y1="130" x2="230" y2="130"/>
    <line x1="30" y1="155" x2="230" y2="155"/>
    <line x1="30" y1="180" x2="230" y2="180"/>
    <line x1="30" y1="205" x2="230" y2="205"/>
    <line x1="30" y1="230" x2="230" y2="230"/>
  </g>
  <line x1="30" y1="130" x2="236" y2="130" stroke="#000" stroke-width="1.8"/>
  <line x1="130" y1="230" x2="130" y2="24" stroke="#000" stroke-width="1.8"/>
  <polygon points="236,130 228,126 228,134" fill="#000"/>
  <polygon points="130,24 126,32 134,32" fill="#000"/>
  <text x="238" y="134" font-family="sans-serif" font-size="13">x</text>
  <text x="134" y="22" font-family="sans-serif" font-size="13">y</text>
  <text x="150" y="144" font-family="sans-serif" font-size="11">1</text>
  <text x="136" y="110" font-family="sans-serif" font-size="11">1</text>
</svg>
```

Plot only the points or lines the question gives. Do not draw the answer curve if the student is asked to sketch it.

## Simple electrical circuit

A series circuit with a cell, a switch, and a resistor.

```html
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 320 180" width="320" role="img" aria-label="Series circuit with a cell, switch and resistor">
  <g fill="none" stroke="#000" stroke-width="2">
    <path d="M40,40 H130"/>
    <path d="M170,40 H280 V140 H40 V40"/>
    <line x1="130" y1="28" x2="130" y2="52"/>
    <line x1="146" y1="18" x2="146" y2="62"/>
    <line x1="162" y1="28" x2="162" y2="52"/>
    <line x1="170" y1="40" x2="196" y2="22"/>
    <circle cx="130" cy="40" r="2" fill="#000"/>
    <circle cx="196" cy="40" r="2" fill="#000"/>
    <rect x="196" y="128" width="56" height="24"/>
  </g>
  <text x="118" y="22" font-family="sans-serif" font-size="13">cell</text>
  <text x="176" y="16" font-family="sans-serif" font-size="13">switch</text>
  <text x="198" y="170" font-family="sans-serif" font-size="13">resistor</text>
</svg>
```

Use standard circuit symbols. Do not add current or voltage values that the question asks the student to find.

## Venn diagram

```html
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 320 200" width="320" role="img" aria-label="Venn diagram of sets A and B">
  <rect x="10" y="10" width="300" height="180" fill="none" stroke="#000" stroke-width="1.5"/>
  <circle cx="125" cy="100" r="62" fill="none" stroke="#000" stroke-width="2"/>
  <circle cx="195" cy="100" r="62" fill="none" stroke="#000" stroke-width="2"/>
  <text x="22" y="32" font-family="sans-serif" font-size="14">ξ</text>
  <text x="78" y="48" font-family="sans-serif" font-size="15">A</text>
  <text x="228" y="48" font-family="sans-serif" font-size="15">B</text>
  <text x="88" y="106" font-family="sans-serif" font-size="14">5</text>
  <text x="154" y="106" font-family="sans-serif" font-size="14">3</text>
  <text x="214" y="106" font-family="sans-serif" font-size="14">7</text>
  <text x="28" y="176" font-family="sans-serif" font-size="14">4</text>
</svg>
```

Only show values that the question provides. If the student must complete the diagram, leave those regions blank.

## Worked example

The Combined Science osmosis worksheet includes an inline SVG of the potato-cylinder investigation: [examples/science-combined-osmosis/worksheet.md](../examples/science-combined-osmosis/worksheet.md). Render it with:

```sh
python3 scripts/render_html.py examples/science-combined-osmosis/worksheet.md --mark-scheme examples/science-combined-osmosis/mark-scheme.md --out osmosis-paper.html
```
