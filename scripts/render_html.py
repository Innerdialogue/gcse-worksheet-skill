#!/usr/bin/env python3
"""Render a GCSE worksheet Markdown file as print-ready A4 HTML.

Usage:
  python3 scripts/render_html.py <worksheet.md> [--mark-scheme <mark-scheme.md>] --out <paper.html>

Standard library only. Inline <svg>...</svg> blocks are passed through.
"""

from __future__ import annotations

import argparse
import html
import re
import sys
from pathlib import Path

MARKS_RE = re.compile(r"\[(\d+)\s+marks?\]", re.IGNORECASE)
SVG_RE = re.compile(r"<svg\b.*?</svg>", re.IGNORECASE | re.DOTALL)
HEADING_RE = re.compile(r"^(#{1,6})\s+(.*)$")
UL_RE = re.compile(r"^\s*[-*+]\s+(.*)$")
OL_RE = re.compile(r"^\s*(\d+)\.\s+(.*)$")
HR_RE = re.compile(r"^\s*(?:-{3,}|\*{3,})\s*$")
TABLE_SEP_RE = re.compile(r"^\s*\|?\s*:?-{3,}:?\s*(\|\s*:?-{3,}:?\s*)+\|?\s*$")
UNDERSCORE_LINE_RE = re.compile(r"^\s*[_\.]{6,}\s*$")
BR_RE = re.compile(r"^\s*<br\s*/?>\s*$", re.IGNORECASE)
META_KEYS = (
    "exam board style",
    "tier",
    "calculator",
    "time allowed",
    "total marks",
    "differentiation",
    "mode",
)


class RenderError(Exception):
    """User-facing input error."""


def die(message: str, code: int = 2) -> None:
    print(f"render_html.py: error: {message}", file=sys.stderr)
    raise SystemExit(code)


def has_dotdot(path: str) -> bool:
    return ".." in Path(path).parts or ".." in path.replace("\\", "/").split("/")


def check_input(path_str: str, label: str) -> Path:
    if path_str is None or not str(path_str).strip():
        raise RenderError(f"{label} path is empty")
    if has_dotdot(path_str):
        raise RenderError(f"{label} path must not contain '..': {path_str}")
    path = Path(path_str)
    if not path.exists():
        raise RenderError(f"{label} not found: {path_str}")
    if not path.is_file():
        raise RenderError(f"{label} is not a file: {path_str}")
    if path.stat().st_size == 0:
        raise RenderError(f"{label} is empty: {path_str}")
    text = path.read_text(encoding="utf-8")
    if not text.strip():
        raise RenderError(f"{label} is empty: {path_str}")
    return path


def check_output(path_str: str, inputs: list[Path]) -> Path:
    if path_str is None or not str(path_str).strip():
        raise RenderError("output path is empty")
    if has_dotdot(path_str):
        raise RenderError(f"output path must not contain '..': {path_str}")
    path = Path(path_str)
    if path.exists() and path.is_dir():
        raise RenderError(f"output path is a directory: {path_str}")
    parent = path.parent if str(path.parent) else Path(".")
    if not parent.exists() or not parent.is_dir():
        raise RenderError(f"output directory does not exist: {parent}")
    resolved_out = path.resolve()
    for src in inputs:
        if resolved_out == src.resolve():
            raise RenderError("output path must not overwrite an input file")
    return path


def strip_md(text: str) -> str:
    text = text.strip()
    text = re.sub(r"^\*\*(.*)\*\*$", r"\1", text)
    text = re.sub(r"^\*(.*)\*$", r"\1", text)
    return text.strip()


def split_row(line: str) -> list[str]:
    line = line.strip()
    if line.startswith("|"):
        line = line[1:]
    if line.endswith("|"):
        line = line[:-1]
    return [cell.strip() for cell in line.split("|")]


def inline(text: str) -> str:
    """Escape text, then apply inline Markdown. SVG placeholders are restored later."""
    placeholders: list[str] = []

    def stash_code(match: re.Match[str]) -> str:
        placeholders.append("<code>" + html.escape(match.group(1)) + "</code>")
        return f"\x00CODE{len(placeholders) - 1}\x00"

    text = re.sub(r"`([^`]+)`", stash_code, text)
    text = html.escape(text, quote=False)
    text = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", text)
    text = re.sub(r"(?<!\*)\*(?!\*)(.+?)(?<!\*)\*(?!\*)", r"<em>\1</em>", text)

    def mark_repl(match: re.Match[str]) -> str:
        return f'<span class="marks">[{match.group(1)} mark{"s" if match.group(1) != "1" else ""}]</span>'

    text = MARKS_RE.sub(mark_repl, text)
    for i, value in enumerate(placeholders):
        text = text.replace(f"\x00CODE{i}\x00", value)
    return text


def protect_svgs(source: str) -> tuple[str, list[str]]:
    svgs: list[str] = []

    def keep(match: re.Match[str]) -> str:
        block = match.group(0)
        # Drop script elements inside SVG, but otherwise pass the diagram through.
        block = re.sub(r"<script\b.*?</script>", "", block, flags=re.IGNORECASE | re.DOTALL)
        svgs.append(block)
        return f"\n\x00SVG{len(svgs) - 1}\x00\n"

    return SVG_RE.sub(keep, source), svgs


def restore_svgs(fragment: str, svgs: list[str]) -> str:
    def repl(match: re.Match[str]) -> str:
        idx = int(match.group(1))
        return f'<div class="diagram">{svgs[idx]}</div>'

    fragment = re.sub(r"<p>\x00SVG(\d+)\x00</p>", repl, fragment)
    fragment = re.sub(r"\x00SVG(\d+)\x00", repl, fragment)
    return fragment


def is_table_start(lines: list[str], i: int) -> bool:
    if i + 1 >= len(lines):
        return False
    return "|" in lines[i] and bool(TABLE_SEP_RE.match(lines[i + 1]))


def render_table(rows: list[list[str]]) -> str:
    if not rows:
        return ""
    head, body = rows[0], rows[1:]
    # Metadata tables in this repo use an empty header row.
    header_empty = all(not cell.strip() for cell in head)
    out = ['<table class="data">']
    if not header_empty:
        out.append("<thead><tr>")
        for cell in head:
            out.append(f"<th>{inline(cell)}</th>")
        out.append("</tr></thead>")
        data = body
    else:
        data = body
    out.append("<tbody>")
    for row in data:
        out.append("<tr>")
        for idx, cell in enumerate(row):
            tag = "th" if idx == 0 and header_empty else "td"
            out.append(f"<{tag}>{inline(cell)}</{tag}>")
        out.append("</tr>")
    out.append("</tbody></table>")
    return "".join(out)


def markdown_to_html(source: str) -> str:
    source, svgs = protect_svgs(source.replace("\r\n", "\n").replace("\r", "\n"))
    lines = source.split("\n")
    out: list[str] = []
    i = 0
    para: list[str] = []

    def flush_para() -> None:
        if not para:
            return
        text = " ".join(part.strip() for part in para).strip()
        para.clear()
        if text:
            out.append(f"<p>{inline(text)}</p>")

    while i < len(lines):
        line = lines[i]
        stripped = line.strip()

        if stripped.startswith("\x00SVG") and stripped.endswith("\x00"):
            flush_para()
            out.append(stripped)
            i += 1
            continue

        if not stripped:
            flush_para()
            i += 1
            continue

        if stripped.startswith("```"):
            flush_para()
            i += 1
            code: list[str] = []
            while i < len(lines) and not lines[i].strip().startswith("```"):
                code.append(lines[i])
                i += 1
            if i < len(lines):
                i += 1
            out.append("<pre><code>" + html.escape("\n".join(code)) + "</code></pre>")
            continue

        if HR_RE.match(stripped):
            flush_para()
            out.append("<hr>")
            i += 1
            continue

        heading = HEADING_RE.match(stripped)
        if heading:
            flush_para()
            level = len(heading.group(1))
            out.append(f"<h{level}>{inline(heading.group(2).strip())}</h{level}>")
            i += 1
            continue

        if BR_RE.match(stripped):
            flush_para()
            out.append('<div class="working-space"></div>')
            i += 1
            continue

        if UNDERSCORE_LINE_RE.match(stripped):
            flush_para()
            out.append('<div class="answer-line"></div>')
            i += 1
            continue

        if is_table_start(lines, i):
            flush_para()
            rows = [split_row(lines[i])]
            i += 2
            while i < len(lines) and "|" in lines[i] and lines[i].strip():
                rows.append(split_row(lines[i]))
                i += 1
            out.append(render_table(rows))
            continue

        ul = UL_RE.match(line)
        if ul and not stripped.startswith("**"):
            flush_para()
            items = []
            while i < len(lines):
                m = UL_RE.match(lines[i])
                if not m or lines[i].strip().startswith("**"):
                    break
                items.append(m.group(1))
                i += 1
            out.append("<ul>" + "".join(f"<li>{inline(item)}</li>" for item in items) + "</ul>")
            continue

        ol = OL_RE.match(line)
        if ol:
            flush_para()
            items = []
            while i < len(lines):
                m = OL_RE.match(lines[i])
                if not m:
                    break
                items.append((m.group(1), m.group(2)))
                i += 1
            # Keep the printed numbers, so numbered reading passages stay stable.
            bits = []
            for num, item in items:
                body = inline(item) if item.strip() else "&nbsp;"
                if UNDERSCORE_LINE_RE.match(item.strip()) or set(item.strip()) <= {"_"} and len(item.strip()) >= 6:
                    body = '<span class="answer-line inline-line"></span>'
                bits.append(
                    f'<div class="num-line"><span class="num">{html.escape(num)}.</span> <span class="num-body">{body}</span></div>'
                )
            out.append('<div class="num-block">' + "".join(bits) + "</div>")
            continue

        # Lines that mix a label and underscores, e.g. "Answer: ______"
        if "____" in stripped and not stripped.startswith("|"):
            flush_para()
            rendered = inline(stripped)
            rendered = re.sub(r"_{4,}", '<span class="answer-line inline-line"></span>', rendered)
            out.append(f'<p class="answer-prompt">{rendered}</p>')
            i += 1
            continue

        para.append(stripped)
        i += 1

    flush_para()
    return restore_svgs("\n".join(out), svgs)


def extract_meta(source: str) -> dict[str, str]:
    meta: dict[str, str] = {}
    lines = source.replace("\r\n", "\n").split("\n")
    for i, line in enumerate(lines):
        if is_table_start(lines, i):
            j = i + 2
            while j < len(lines) and "|" in lines[j] and lines[j].strip():
                cells = split_row(lines[j])
                if len(cells) >= 2:
                    key = strip_md(cells[0]).lower()
                    val = strip_md(cells[1])
                    if key:
                        meta[key] = val
                j += 1
            break
    title = ""
    for line in lines:
        m = HEADING_RE.match(line.strip())
        if m and len(m.group(1)) == 1:
            title = strip_md(m.group(2))
            break
    meta["title"] = title
    return meta


def header_box(meta: dict[str, str]) -> str:
    def cell(label: str, key: str, fallback: str = "") -> str:
        value = meta.get(key, fallback)
        return f"<th>{html.escape(label)}</th><td>{html.escape(value) if value else '&nbsp;'}</td>"

    tier = meta.get("tier", "")
    time_allowed = meta.get("time allowed", "")
    total = meta.get("total marks", "")
    board = meta.get("exam board style", "")
    calculator = meta.get("calculator", "")
    mode = meta.get("differentiation", meta.get("mode", ""))
    rows = [
        "<tr>" + cell("Exam board style", "exam board style") + cell("Tier", "tier") + "</tr>",
        "<tr>" + cell("Time allowed", "time allowed") + cell("Total marks", "total marks") + "</tr>",
    ]
    if calculator or mode:
        rows.append(
            "<tr>"
            + (cell("Calculator", "calculator") if calculator else "<th></th><td></td>")
            + (cell("Differentiation", "differentiation") if mode else "<th></th><td></td>")
            + "</tr>"
        )
    title = meta.get("title") or "GCSE worksheet"
    return f"""<header class="exam-header">
  <p class="exam-kicker">GCSE practice paper</p>
  <h1>{html.escape(title)}</h1>
  <table class="header-box">
    {''.join(rows)}
    <tr><th>Name</th><td class="write-in"></td><th>Date</th><td class="write-in"></td></tr>
  </table>
</header>"""


CSS = """
@page { size: A4; margin: 18mm; }
* { box-sizing: border-box; }
html, body { margin: 0; padding: 0; background: #fff; color: #000; }
body { font-family: "Times New Roman", Times, serif; font-size: 12pt; line-height: 1.45; }
.sheet { max-width: 180mm; margin: 0 auto; }
.exam-header { border: 2px solid #000; padding: 8px 12px 10px; margin: 0 0 16px; }
.exam-kicker { margin: 0 0 2px; font-size: 10pt; letter-spacing: 0.04em; text-transform: uppercase; }
.exam-header h1 { font-size: 16pt; margin: 0 0 8px; }
table.header-box { width: 100%; border-collapse: collapse; }
table.header-box th, table.header-box td { border: 1px solid #000; padding: 4px 8px; text-align: left; vertical-align: middle; }
table.header-box th { width: 22%; font-weight: 700; background: #fff; }
table.header-box td.write-in { height: 28px; }
h1, h2, h3 { page-break-after: avoid; }
h2 { font-size: 13.5pt; margin: 16px 0 8px; border-bottom: 1px solid #000; padding-bottom: 2px; }
h3 { font-size: 12.5pt; margin: 12px 0 6px; }
p { margin: 6px 0; }
hr { border: 0; border-top: 1px solid #000; margin: 12px 0; }
table.data { border-collapse: collapse; margin: 8px 0 12px; width: 100%; }
table.data th, table.data td { border: 1px solid #000; padding: 4px 8px; text-align: left; vertical-align: top; }
ul { margin: 6px 0 8px 1.2em; padding: 0; }
li { margin: 2px 0; }
.marks { float: right; border: 1.5px solid #000; padding: 0 6px; margin-left: 8px; font-weight: 700; white-space: nowrap; }
.answer-line { border-bottom: 1px dotted #000; height: 1.5em; margin: 2px 0 6px; }
.inline-line { display: inline-block; min-width: 42%; border-bottom: 1px dotted #000; height: 1.1em; vertical-align: baseline; }
.working-space { height: 1.6em; }
.num-block { margin: 6px 0 10px; }
.num-line { display: flex; gap: 8px; margin: 1px 0; }
.num { min-width: 1.6em; text-align: right; font-variant-numeric: tabular-nums; }
.num-body { flex: 1; }
.diagram { margin: 8px 0 12px; page-break-inside: avoid; }
.diagram svg { max-width: 100%; height: auto; }
pre { border: 1px solid #000; padding: 8px; white-space: pre-wrap; }
code { font-family: "Courier New", Courier, monospace; font-size: 0.95em; }
.mark-scheme { break-before: page; page-break-before: always; }
.mark-scheme .exam-header { margin-top: 0; }
@media print {
  body { background: #fff; }
  .mark-scheme { break-before: page; page-break-before: always; }
  .marks, table, .diagram, .exam-header { break-inside: avoid; page-break-inside: avoid; }
}
"""


def page(worksheet_src: str, mark_scheme_src: str | None) -> str:
    ws_meta = extract_meta(worksheet_src)
    ws_html = markdown_to_html(worksheet_src)
    # The generated header already contains the title and the name/date line.
    ws_html = drop_duplicate_front_matter(ws_html)
    parts = [
        "<!DOCTYPE html>",
        '<html lang="en-GB">',
        "<head>",
        '<meta charset="utf-8">',
        f"<title>{html.escape(ws_meta.get('title') or 'GCSE worksheet')}</title>",
        "<style>",
        CSS,
        "</style>",
        "</head>",
        "<body>",
        '<main class="sheet worksheet">',
        header_box(ws_meta),
        ws_html,
        "</main>",
    ]
    if mark_scheme_src is not None:
        ms_meta = extract_meta(mark_scheme_src)
        if not ms_meta.get("title"):
            ms_meta["title"] = "Teacher Mark Scheme"
        ms_html = drop_duplicate_front_matter(markdown_to_html(mark_scheme_src))
        parts.extend([
            '<section class="sheet mark-scheme">',
            header_box(ms_meta),
            ms_html,
            "</section>",
        ])
    parts.extend(["</body>", "</html>", ""])
    return "\n".join(parts)


def drop_duplicate_front_matter(fragment: str) -> str:
    """Remove the source title, metadata table, and name/date line already shown in the header."""
    fragment = re.sub(r"^\s*<h1>.*?</h1>\s*", "", fragment, count=1, flags=re.DOTALL)
    fragment = re.sub(
        r'^\s*<table class="data">.*?</table>\s*',
        "",
        fragment,
        count=1,
        flags=re.DOTALL,
    )
    fragment = re.sub(
        r'<p(?: class="answer-prompt")?><strong>Name:</strong>.*?</p>\s*',
        "",
        fragment,
        count=1,
        flags=re.DOTALL,
    )
    return fragment


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="render_html.py",
        description="Render a GCSE worksheet Markdown file, and optionally its mark scheme, as print-ready A4 HTML.",
    )
    parser.add_argument("worksheet", help="student worksheet Markdown file")
    parser.add_argument("--mark-scheme", dest="mark_scheme", help="separate teacher mark scheme Markdown file")
    parser.add_argument("--out", required=True, help="output HTML file")
    return parser


def main(argv: list[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    try:
        worksheet = check_input(args.worksheet, "worksheet")
        inputs = [worksheet]
        mark_scheme = None
        if args.mark_scheme is not None:
            mark_scheme = check_input(args.mark_scheme, "mark scheme")
            inputs.append(mark_scheme)
        out = check_output(args.out, inputs)
        ws_text = worksheet.read_text(encoding="utf-8")
        ms_text = mark_scheme.read_text(encoding="utf-8") if mark_scheme else None
        html_text = page(ws_text, ms_text)
        out.write_text(html_text, encoding="utf-8")
    except RenderError as exc:
        die(str(exc))
    except UnicodeDecodeError:
        die("input is not valid UTF-8")
    except OSError as exc:
        die(str(exc))
    print(f"wrote {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
