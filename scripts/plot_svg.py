#!/usr/bin/env python3
"""plot_svg.py: deterministic black-and-white SVG diagrams for GCSE worksheets.

Standard library only. Subcommands:

  triangle   right-angled triangle with vertex labels, side labels, a right-angle
             marker, an optional angle arc, and the caption
             "Diagram NOT accurately drawn"
  grid       coordinate axes grid with exact ticks, axis labels, and optional
             plotted lines, curves, and points
  bar        black-and-white exam bar chart with axis titles, ticks, gridlines

The SVG is written to stdout, or to --out FILE. Paths containing '..' are refused.
"""

from __future__ import annotations

import argparse
import math
import sys
from fractions import Fraction
from pathlib import Path
from xml.sax.saxutils import escape

FONT = 'font-family="sans-serif"'


class PlotError(Exception):
    pass


def has_dotdot(path: str) -> bool:
    return ".." in Path(path).parts or ".." in path.replace("\\", "/").split("/")


def fmt(value: float) -> str:
    """Format a coordinate with at most 2 decimals, without trailing zeros."""
    text = f"{value:.2f}".rstrip("0").rstrip(".")
    return "0" if text in ("-0", "") else text


def num_label(value: float) -> str:
    """Format an axis tick label: integers without a decimal point."""
    if abs(value - round(value)) < 1e-9:
        return str(int(round(value)))
    return f"{value:.4f}".rstrip("0").rstrip(".")


def parse_number(text: str, label: str) -> float:
    try:
        value = float(Fraction(text.strip()))
    except (ValueError, ZeroDivisionError):
        raise PlotError(f"{label} must be a number, got {text!r}")
    if not math.isfinite(value):
        raise PlotError(f"{label} must be finite")
    return value


def parse_list(text: str, label: str) -> list[str]:
    parts = [p.strip() for p in text.split(",")]
    if not parts or any(p == "" for p in parts):
        raise PlotError(f"{label} must be a comma-separated list")
    return parts


def text_el(x: float, y: float, content: str, size: float = 14, anchor: str = "middle", extra: str = "") -> str:
    return (
        f'<text x="{fmt(x)}" y="{fmt(y)}" {FONT} font-size="{fmt(size)}" '
        f'text-anchor="{anchor}"{extra}>{escape(content)}</text>'
    )


def svg_open(width: float, height: float, label: str) -> str:
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {fmt(width)} {fmt(height)}" '
        f'width="{fmt(width)}" role="img" aria-label="{escape(label, {chr(34): "&quot;"})}">'
    )


# ---------------------------------------------------------------- triangle

def build_triangle(args: argparse.Namespace) -> str:
    base = parse_number(args.base, "--base")
    height = parse_number(args.height, "--height")
    if base <= 0 or height <= 0:
        raise PlotError("--base and --height must be positive")

    vertices = parse_list(args.vertices, "--vertices")
    if len(vertices) != 3:
        raise PlotError("--vertices needs three labels, e.g. A,B,C (right angle, far end of base, top)")
    sides = parse_list(args.sides, "--sides") if args.sides else ["", "", ""]
    if len(sides) != 3:
        raise PlotError("--sides needs three labels: base,vertical,hypotenuse (use '-' for none)")
    sides = ["" if s == "-" else s for s in sides]

    # Fit the triangle into a drawing box, keeping the side ratio exact.
    box_w, box_h = 300.0, 220.0
    left, right_margin, top, bottom = 70.0, 60.0, 40.0, 70.0
    scale = min((box_w + 180 - left - right_margin) / base, (box_h + 120 - top - bottom) / height)
    bw, bh = base * scale, height * scale
    ax, ay = left, top + bh            # right angle
    bx, by = left + bw, ay            # far end of the base
    cx, cy = left, top                # top of the vertical side
    width = bx + right_margin + 20
    caption_y = ay + 52
    total_h = caption_y + 14 if not args.no_caption else ay + 40

    a, b, c = vertices
    out = [svg_open(width, total_h, f"Right-angled triangle {a}{b}{c}")]
    out.append(
        f'  <polygon points="{fmt(ax)},{fmt(ay)} {fmt(bx)},{fmt(by)} {fmt(cx)},{fmt(cy)}" '
        'fill="none" stroke="#000" stroke-width="2"/>'
    )
    # Right-angle square marker inside the corner.
    m = min(16.0, bw / 4, bh / 4)
    out.append(
        f'  <polyline points="{fmt(ax + m)},{fmt(ay)} {fmt(ax + m)},{fmt(ay - m)} {fmt(ax)},{fmt(ay - m)}" '
        'fill="none" stroke="#000" stroke-width="1.5"/>'
    )

    if args.angle_at:
        if args.angle_at == "base":
            vx, vy = bx, by
            d1 = (ax - bx, ay - by)
            d2 = (cx - bx, cy - by)
            angle_text = args.angle_label
        else:
            vx, vy = cx, cy
            d1 = (ax - cx, ay - cy)
            d2 = (bx - cx, by - cy)
            angle_text = args.angle_label
        t1 = math.atan2(d1[1], d1[0])
        t2 = math.atan2(d2[1], d2[0])
        # Sweep the shorter way.
        diff = (t2 - t1 + math.pi) % (2 * math.pi) - math.pi
        r = 26.0
        steps = 16
        pts = []
        for i in range(steps + 1):
            t = t1 + diff * i / steps
            pts.append(f"{fmt(vx + r * math.cos(t))},{fmt(vy + r * math.sin(t))}")
        out.append(f'  <polyline points="{" ".join(pts)}" fill="none" stroke="#000" stroke-width="1.3"/>')
        if angle_text:
            tm = t1 + diff / 2
            lx = vx + (r + 16) * math.cos(tm)
            ly = vy + (r + 16) * math.sin(tm) + 5
            out.append("  " + text_el(lx, ly, angle_text, 14))

    # Vertex labels, placed outside the triangle.
    out.append("  " + text_el(ax - 14, ay + 18, a, 16))
    out.append("  " + text_el(bx + 14, by + 18, b, 16))
    out.append("  " + text_el(cx - 14, cy - 8, c, 16))

    # Side labels: base below, vertical to the left, hypotenuse outside (above-right).
    if sides[0]:
        out.append("  " + text_el((ax + bx) / 2, ay + 24, sides[0], 15))
    if sides[1]:
        out.append("  " + text_el(ax - 12, (ay + cy) / 2 + 5, sides[1], 15, anchor="end"))
    if sides[2]:
        mx, my = (bx + cx) / 2, (by + cy) / 2
        # Outward normal of the hypotenuse, pointing away from the right-angle corner.
        nx, ny = -(cy - by), (cx - bx)
        length = math.hypot(nx, ny)
        nx, ny = nx / length, ny / length
        if nx * (ax - mx) + ny * (ay - my) > 0:
            nx, ny = -nx, -ny
        out.append("  " + text_el(mx + nx * 20, my + ny * 20 + 5, sides[2], 15))

    if not args.no_caption:
        out.append("  " + text_el(ax - 20, caption_y, "Diagram NOT accurately drawn", 12, anchor="start"))
    out.append("</svg>")
    return "\n".join(out) + "\n"


# ---------------------------------------------------------------- grid

def nice_ticks(lo: float, hi: float, step: float) -> list[float]:
    ticks = []
    k = math.ceil(lo / step - 1e-9)
    while k * step <= hi + 1e-9:
        ticks.append(k * step)
        k += 1
    return ticks


def parse_points(text: str) -> list[tuple[float, float]]:
    pts = []
    for chunk in text.split(";"):
        chunk = chunk.strip()
        if not chunk:
            continue
        xy = chunk.strip("()").split(",")
        if len(xy) != 2:
            raise PlotError(f"point {chunk!r} must look like x,y")
        pts.append((parse_number(xy[0], "point x"), parse_number(xy[1], "point y")))
    if not pts:
        raise PlotError("--points has no points")
    return pts


def build_grid(args: argparse.Namespace) -> str:
    xmin = parse_number(args.xmin, "--xmin")
    xmax = parse_number(args.xmax, "--xmax")
    ymin = parse_number(args.ymin, "--ymin")
    ymax = parse_number(args.ymax, "--ymax")
    xstep = parse_number(args.xstep, "--xstep")
    ystep = parse_number(args.ystep, "--ystep")
    if not (xmin < xmax and ymin < ymax):
        raise PlotError("axis ranges must satisfy xmin < xmax and ymin < ymax")
    if xstep <= 0 or ystep <= 0:
        raise PlotError("--xstep and --ystep must be positive")
    if (xmax - xmin) / xstep > 40 or (ymax - ymin) / ystep > 40:
        raise PlotError("too many grid lines; use a larger step")

    px_x = parse_number(args.xscale, "--xscale")
    px_y = parse_number(args.yscale, "--yscale")
    if px_x <= 0 or px_y <= 0:
        raise PlotError("scales must be positive")

    ml, mr, mt, mb = 62.0, 44.0, 34.0, 56.0
    plot_w = (xmax - xmin) * px_x
    plot_h = (ymax - ymin) * px_y
    width = ml + plot_w + mr
    height = mt + plot_h + mb

    def X(x: float) -> float:
        return ml + (x - xmin) * px_x

    def Y(y: float) -> float:
        return mt + (ymax - y) * px_y

    out = [svg_open(width, height, args.title or f"Grid from {num_label(xmin)} to {num_label(xmax)} on x and {num_label(ymin)} to {num_label(ymax)} on y")]
    out.append(f'  <defs><clipPath id="plot"><rect x="{fmt(ml)}" y="{fmt(mt)}" width="{fmt(plot_w)}" height="{fmt(plot_h)}"/></clipPath></defs>')

    # Gridlines at every step.
    out.append('  <g stroke="#000" stroke-width="0.5" opacity="0.55">')
    for gx in nice_ticks(xmin, xmax, xstep):
        out.append(f'    <line x1="{fmt(X(gx))}" y1="{fmt(mt)}" x2="{fmt(X(gx))}" y2="{fmt(mt + plot_h)}"/>')
    for gy in nice_ticks(ymin, ymax, ystep):
        out.append(f'    <line x1="{fmt(ml)}" y1="{fmt(Y(gy))}" x2="{fmt(ml + plot_w)}" y2="{fmt(Y(gy))}"/>')
    out.append("  </g>")
    out.append(f'  <rect x="{fmt(ml)}" y="{fmt(mt)}" width="{fmt(plot_w)}" height="{fmt(plot_h)}" fill="none" stroke="#000" stroke-width="1"/>')

    # Axes: draw the x = 0 and y = 0 lines if they are inside the range, otherwise the lower/left edges.
    x_axis_y = Y(0) if ymin <= 0 <= ymax else Y(ymin)
    y_axis_x = X(0) if xmin <= 0 <= xmax else X(xmin)
    out.append(f'  <line x1="{fmt(ml)}" y1="{fmt(x_axis_y)}" x2="{fmt(ml + plot_w + 14)}" y2="{fmt(x_axis_y)}" stroke="#000" stroke-width="1.8"/>')
    out.append(f'  <polygon points="{fmt(ml + plot_w + 22)},{fmt(x_axis_y)} {fmt(ml + plot_w + 13)},{fmt(x_axis_y - 4)} {fmt(ml + plot_w + 13)},{fmt(x_axis_y + 4)}" fill="#000"/>')
    out.append(f'  <line x1="{fmt(y_axis_x)}" y1="{fmt(mt + plot_h)}" x2="{fmt(y_axis_x)}" y2="{fmt(mt - 14)}" stroke="#000" stroke-width="1.8"/>')
    out.append(f'  <polygon points="{fmt(y_axis_x)},{fmt(mt - 22)} {fmt(y_axis_x - 4)},{fmt(mt - 13)} {fmt(y_axis_x + 4)},{fmt(mt - 13)}" fill="#000"/>')
    if len(args.xlabel) <= 2:
        out.append("  " + text_el(ml + plot_w + 28, x_axis_y + 5, args.xlabel, 14))
    elif args.xlabel:
        out.append("  " + text_el(ml + plot_w / 2, mt + plot_h + 36, args.xlabel, 13))
    out.append("  " + text_el(y_axis_x, mt - 26, args.ylabel, 14))

    # Tick labels.
    label_every_x = max(1, args.label_every_x)
    label_every_y = max(1, args.label_every_y)
    for i, gx in enumerate(nice_ticks(xmin, xmax, xstep)):
        if i % label_every_x or abs(gx) < 1e-12:
            continue
        out.append(f'  <line x1="{fmt(X(gx))}" y1="{fmt(x_axis_y)}" x2="{fmt(X(gx))}" y2="{fmt(x_axis_y + 4)}" stroke="#000" stroke-width="1"/>')
        out.append("  " + text_el(X(gx), x_axis_y + 17, num_label(gx), 11))
    for i, gy in enumerate(nice_ticks(ymin, ymax, ystep)):
        if i % label_every_y or abs(gy) < 1e-12:
            continue
        out.append(f'  <line x1="{fmt(y_axis_x - 4)}" y1="{fmt(Y(gy))}" x2="{fmt(y_axis_x)}" y2="{fmt(Y(gy))}" stroke="#000" stroke-width="1"/>')
        out.append("  " + text_el(y_axis_x - 7, Y(gy) + 4, num_label(gy), 11, anchor="end"))
    if xmin <= 0 <= xmax and ymin <= 0 <= ymax:
        out.append("  " + text_el(y_axis_x - 7, x_axis_y + 15, "0", 11, anchor="end"))

    def polyline(points: list[tuple[float, float]], dashed: bool) -> str:
        pts = " ".join(f"{fmt(X(x))},{fmt(Y(y))}" for x, y in points)
        dash = ' stroke-dasharray="6 4"' if dashed else ""
        return f'  <polyline points="{pts}" fill="none" stroke="#000" stroke-width="2"{dash} clip-path="url(#plot)"/>'

    def sample(fn) -> list[tuple[float, float]]:
        n = 240
        pts = []
        for i in range(n + 1):
            x = xmin + (xmax - xmin) * i / n
            pts.append((x, fn(x)))
        return pts

    if args.linear:
        parts = parse_list(args.linear, "--linear")
        if len(parts) != 2:
            raise PlotError("--linear needs m,c for y = m*x + c")
        m, c = (parse_number(p, "--linear") for p in parts)
        out.append(polyline(sample(lambda x: m * x + c), args.dashed))
    if args.quadratic:
        parts = parse_list(args.quadratic, "--quadratic")
        if len(parts) != 3:
            raise PlotError("--quadratic needs a,b,c for y = a*x^2 + b*x + c")
        qa, qb, qc = (parse_number(p, "--quadratic") for p in parts)
        out.append(polyline(sample(lambda x: qa * x * x + qb * x + qc), args.dashed))
    if args.points:
        pts = parse_points(args.points)
        for x, y in pts:
            if not (xmin <= x <= xmax and ymin <= y <= ymax):
                raise PlotError(f"point ({num_label(x)}, {num_label(y)}) is outside the grid")
        if args.connect:
            ordered = sorted(pts)
            out.append(polyline(ordered, args.dashed))
        if not args.no_markers:
            for x, y in pts:
                if args.marker == "cross":
                    d = 4.0
                    out.append(
                        f'  <path d="M{fmt(X(x) - d)},{fmt(Y(y) - d)} L{fmt(X(x) + d)},{fmt(Y(y) + d)} '
                        f'M{fmt(X(x) - d)},{fmt(Y(y) + d)} L{fmt(X(x) + d)},{fmt(Y(y) - d)}" stroke="#000" stroke-width="1.8" fill="none"/>'
                    )
                else:
                    out.append(f'  <circle cx="{fmt(X(x))}" cy="{fmt(Y(y))}" r="3.2" fill="#000"/>')
    if args.title:
        out.append("  " + text_el(width / 2, height - 10, args.title, 13))
    out.append("</svg>")
    return "\n".join(out) + "\n"


# ---------------------------------------------------------------- bar

def build_bar(args: argparse.Namespace) -> str:
    labels = parse_list(args.labels, "--labels")
    values = [parse_number(v, "--values") for v in parse_list(args.values, "--values")]
    if len(labels) != len(values):
        raise PlotError("--labels and --values must have the same number of items")
    if any(v < 0 for v in values):
        raise PlotError("bar values must not be negative")
    ymax = parse_number(args.ymax, "--ymax") if args.ymax else max(values)
    ystep = parse_number(args.ystep, "--ystep") if args.ystep else None
    if ymax <= 0:
        raise PlotError("--ymax must be positive")
    if max(values) > ymax + 1e-9:
        raise PlotError("a bar value is above --ymax")
    if ystep is None:
        ystep = ymax / 5 if ymax / 5 >= 1 or ymax < 1 else 1
        # Prefer a step that gives 4 to 10 gridlines.
        for candidate in (0.1, 0.2, 0.5, 1, 2, 5, 10, 20, 25, 50, 100, 200, 500, 1000):
            if 4 <= ymax / candidate <= 10:
                ystep = candidate
                break
    if ystep <= 0:
        raise PlotError("--ystep must be positive")
    if ymax / ystep > 40:
        raise PlotError("too many gridlines; use a larger --ystep")

    n = len(labels)
    bar_w, gap = 44.0, 22.0
    ml, mr, mt, mb = 70.0, 30.0, 30.0, 78.0
    plot_w = n * bar_w + (n + 1) * gap
    plot_h = 260.0
    width = ml + plot_w + mr
    height = mt + plot_h + mb

    def Y(v: float) -> float:
        return mt + plot_h - v / ymax * plot_h

    out = [svg_open(width, height, args.title or "Bar chart")]
    out.append('  <g stroke="#000" stroke-width="0.6" opacity="0.6">')
    for gy in nice_ticks(0, ymax, ystep):
        out.append(f'    <line x1="{fmt(ml)}" y1="{fmt(Y(gy))}" x2="{fmt(ml + plot_w)}" y2="{fmt(Y(gy))}"/>')
    out.append("  </g>")

    fills = {"white": "#fff", "grey": "#bbb", "hatch": "url(#hatch)"}
    if args.fill == "hatch":
        out.append('  <defs><pattern id="hatch" width="6" height="6" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><line x1="0" y1="0" x2="0" y2="6" stroke="#000" stroke-width="1.2"/></pattern></defs>')
    for i, (label, value) in enumerate(zip(labels, values)):
        x = ml + gap + i * (bar_w + gap)
        y = Y(value)
        out.append(
            f'  <rect x="{fmt(x)}" y="{fmt(y)}" width="{fmt(bar_w)}" height="{fmt(mt + plot_h - y)}" '
            f'fill="{fills[args.fill]}" stroke="#000" stroke-width="1.6"/>'
        )
        out.append("  " + text_el(x + bar_w / 2, mt + plot_h + 20, label, 13))

    # Axes.
    out.append(f'  <line x1="{fmt(ml)}" y1="{fmt(mt - 8)}" x2="{fmt(ml)}" y2="{fmt(mt + plot_h)}" stroke="#000" stroke-width="1.8"/>')
    out.append(f'  <line x1="{fmt(ml)}" y1="{fmt(mt + plot_h)}" x2="{fmt(ml + plot_w)}" y2="{fmt(mt + plot_h)}" stroke="#000" stroke-width="1.8"/>')
    for gy in nice_ticks(0, ymax, ystep):
        out.append(f'  <line x1="{fmt(ml - 5)}" y1="{fmt(Y(gy))}" x2="{fmt(ml)}" y2="{fmt(Y(gy))}" stroke="#000" stroke-width="1"/>')
        out.append("  " + text_el(ml - 9, Y(gy) + 4, num_label(gy), 11, anchor="end"))

    if args.ylabel:
        cy = mt + plot_h / 2
        out.append("  " + text_el(18, cy, args.ylabel, 13, extra=f' transform="rotate(-90 18 {fmt(cy)})"'))
    if args.xlabel:
        out.append("  " + text_el(ml + plot_w / 2, mt + plot_h + 44, args.xlabel, 13))
    if args.title:
        out.append("  " + text_el(ml + plot_w / 2, height - 8, args.title, 13))
    out.append("</svg>")
    return "\n".join(out) + "\n"


# ---------------------------------------------------------------- CLI

def add_out(p: argparse.ArgumentParser) -> None:
    p.add_argument("--out", help="write the SVG to this file instead of stdout")


def parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(
        prog="plot_svg.py",
        description="Generate deterministic black-and-white SVG diagrams for GCSE worksheets.",
    )
    sub = p.add_subparsers(dest="command", required=True)

    t = sub.add_parser("triangle", help="right-angled triangle")
    t.add_argument("--base", default="4", help="relative length of the horizontal side (default 4)")
    t.add_argument("--height", default="3", help="relative length of the vertical side (default 3)")
    t.add_argument("--vertices", default="A,B,C", help="labels: right-angle vertex, far end of base, top (default A,B,C)")
    t.add_argument("--sides", default="", help="labels: base,vertical,hypotenuse; use '-' to leave one blank")
    t.add_argument("--angle-at", choices=["base", "top"], help="draw an angle arc at the base-right vertex or the top vertex")
    t.add_argument("--angle-label", default="", help="label for the angle arc, e.g. '35°' or 'x'")
    t.add_argument("--no-caption", action="store_true", help="omit the 'Diagram NOT accurately drawn' caption")
    add_out(t)

    g = sub.add_parser("grid", help="coordinate axes grid with optional plots")
    g.add_argument("--xmin", default="-5")
    g.add_argument("--xmax", default="5")
    g.add_argument("--ymin", default="-5")
    g.add_argument("--ymax", default="5")
    g.add_argument("--xstep", default="1", help="gridline spacing on x (default 1)")
    g.add_argument("--ystep", default="1", help="gridline spacing on y (default 1)")
    g.add_argument("--xscale", default="28", help="pixels per x unit (default 28)")
    g.add_argument("--yscale", default="28", help="pixels per y unit (default 28)")
    g.add_argument("--label-every-x", type=int, default=1, help="label every nth x gridline")
    g.add_argument("--label-every-y", type=int, default=1, help="label every nth y gridline")
    g.add_argument("--xlabel", default="x")
    g.add_argument("--ylabel", default="y")
    g.add_argument("--linear", help="plot y = m*x + c, given as m,c")
    g.add_argument("--quadratic", help="plot y = a*x^2 + b*x + c, given as a,b,c")
    g.add_argument("--points", help="plot points, e.g. '0,0;1,0.2;2,0.4'")
    g.add_argument("--connect", action="store_true", help="join the points in x order with straight lines")
    g.add_argument("--marker", choices=["dot", "cross"], default="cross")
    g.add_argument("--no-markers", action="store_true", help="do not draw point markers")
    g.add_argument("--dashed", action="store_true", help="draw plotted lines dashed")
    g.add_argument("--title", default="", help="caption under the grid")
    add_out(g)

    b = sub.add_parser("bar", help="black-and-white bar chart")
    b.add_argument("--labels", required=True, help="category labels, comma-separated")
    b.add_argument("--values", required=True, help="bar values, comma-separated")
    b.add_argument("--ymax", help="top of the vertical axis (default: largest value)")
    b.add_argument("--ystep", help="gridline spacing on the vertical axis")
    b.add_argument("--xlabel", default="", help="horizontal axis title")
    b.add_argument("--ylabel", default="", help="vertical axis title")
    b.add_argument("--fill", choices=["white", "grey", "hatch"], default="white")
    b.add_argument("--title", default="", help="caption under the chart")
    add_out(b)
    return p


def write_output(svg: str, out: str | None) -> None:
    if out is None:
        sys.stdout.write(svg)
        return
    if not out.strip():
        raise PlotError("output path is empty")
    if has_dotdot(out):
        raise PlotError(f"output path must not contain '..': {out}")
    path = Path(out)
    if path.exists() and path.is_dir():
        raise PlotError(f"output path is a directory: {out}")
    if not path.parent.exists():
        raise PlotError(f"output directory does not exist: {path.parent}")
    path.write_text(svg, encoding="utf-8")


def main(argv: list[str] | None = None) -> int:
    args = parser().parse_args(argv)
    try:
        if args.command == "triangle":
            svg = build_triangle(args)
        elif args.command == "grid":
            svg = build_grid(args)
        else:
            svg = build_bar(args)
        write_output(svg, args.out)
    except PlotError as exc:
        print(f"plot_svg.py: error: {exc}", file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
