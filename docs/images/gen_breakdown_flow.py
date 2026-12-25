#!/usr/bin/env python3
# Regenerates breakdown-flow.svg. Run from this directory: python3 gen_breakdown_flow.py
#
# Hand-built instead of mermaid, same reason as gen_work_flow.py's header
# comment: mermaid's renderer ignores the flowchart options meant to control
# elbow-corner rounding, so a mermaid source can't get the sharp connectors
# this diagram (and its sibling) use. Helper functions are duplicated from
# gen_work_flow.py rather than shared, same as that file is itself
# self-contained — one diagram, one generator, readable on its own.

R = 10  # corner radius for every elbow


def visible_len(s):
    return len(s.replace("&lt;", "<").replace("&gt;", ">").replace("&amp;", "&"))


def approx_width(s, size, mono=False, bold=False):
    """Rough rendered width for centering a mixed-style line; not exact,
    just good enough to balance one hand-tuned diagram line. A single large
    bold character (the big "N") renders noticeably wider, proportionally,
    than the per-character factor below holds for a normal string -- even
    the bold factor still undershot it enough to visibly crowd whatever
    sits right next to it, so that case gets its own, larger factor."""
    if visible_len(s) == 1 and size >= 20:
        return size * 0.8
    factor = 0.6 if mono else (0.62 if bold else 0.52)
    return visible_len(s) * size * factor


def row(cx, cy, parts, gap=8):
    """Render `parts` (each a dict: text, size, weight, mono, fill) left to
    right as one line, centered as a whole on cx, each part's own baseline
    set so its vertical center lands on cy even when parts mix font sizes
    (same cy + size*0.35 convention `multiline` uses). `gap` is either one
    number applied between every pair, or a list of len(parts)-1 numbers
    for when a particular glyph's own left/right bearing (a symbol like
    "x" renders with visible padding baked into the glyph itself, unlike a
    letter) makes the equal-number gaps look uneven -- width estimates
    only get the box right, not the whitespace the eye actually perceives
    inside it, so that residual has to be tuned by hand per gap."""
    widths = [approx_width(p["text"], p["size"], p.get("mono", False), p.get("weight") == "bold") for p in parts]
    gaps = gap if isinstance(gap, list) else [gap] * (len(parts) - 1)
    total = sum(widths) + sum(gaps)
    x = cx - total / 2
    out = []
    for i, (p, w) in enumerate(zip(parts, widths)):
        out.append(text(
            x + w / 2, cy + p["size"] * 0.35, p["text"], size=p["size"], weight=p.get("weight", "normal"),
            family=MONO if p.get("mono") else None, fill=p.get("fill", "#1a1a2e"), anchor="middle",
        ))
        x += w + (gaps[i] if i < len(gaps) else 0)
    return out


def elbow_v_then_h(x1, y1, x2, y2, r=R, bend_y=None):
    my = bend_y if bend_y is not None else (y1 + y2) / 2
    dy = r if y2 > y1 else -r
    dx = r if x2 > x1 else -r
    d = f"M {x1} {y1} L {x1} {my - dy} "
    d += f"Q {x1} {my} {x1 + dx} {my} "
    d += f"L {x2 - dx} {my} "
    d += f"Q {x2} {my} {x2} {my + dy} "
    d += f"L {x2} {y2}"
    return d


def straight(x1, y1, x2, y2):
    return f"M {x1} {y1} L {x2} {y2}"


def diamond_edge_point(cx, cy, hw, hh, corner, t):
    bottom = (cx, cy + hh)
    top = (cx, cy - hh)
    left = (cx - hw, cy)
    right = (cx + hw, cy)
    start, end = {
        "bottom-left": (bottom, left),
        "bottom-right": (bottom, right),
        "top-left": (top, left),
        "top-right": (top, right),
    }[corner]
    return (start[0] + t * (end[0] - start[0]), start[1] + t * (end[1] - start[1]))


def rect(x, y, w, h, rx=8, fill="#ECECFF", stroke="#6B5CA5", sw=1.5):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"/>'


MONO = "SFMono-Regular, Menlo, Consolas, monospace"


def text(x, y, s, size=14, anchor="middle", fill="#1a1a2e", weight="normal", family=None):
    ff = family or "Segoe UI, Helvetica, Arial, sans-serif"
    return f'<text x="{x}" y="{y}" font-family="{ff}" font-size="{size}" font-weight="{weight}" text-anchor="{anchor}" fill="{fill}">{s}</text>'


def command_text(x, y, s, size=14, fill="#1a1a2e", anchor="middle"):
    return text(x, y, s, size=size, weight="bold", family=MONO, fill=fill, anchor=anchor)


def multiline(cx, cy, lines, size=14, lh=18, **kw):
    n = len(lines)
    start = cy - (n - 1) * lh / 2
    return "\n".join(text(cx, start + i * lh + size * 0.35, l, size=size, **kw) for i, l in enumerate(lines))


def diamond(cx, cy, hw, hh, fill="white", stroke="#1a1a2e", sw=1.5):
    pts = f"{cx},{cy - hh} {cx + hw},{cy} {cx},{cy + hh} {cx - hw},{cy}"
    return f'<polygon points="{pts}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"/>'


def label_chip(cx, cy, lines, size=12, pad_x=8, pad_y=4, lh=15, bold_last=False, bg="#d9d9d9"):
    w = max(visible_len(l) for l in lines) * (size * 0.62) + pad_x * 2
    h = len(lines) * lh + pad_y * 2
    x, y = cx - w / 2, cy - h / 2
    body = f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" fill="{bg}"/>\n'
    if bold_last:
        n = len(lines)
        start = cy - (n - 1) * lh / 2
        parts = []
        for i, l in enumerate(lines):
            ty = start + i * lh + size * 0.35
            if i == n - 1:
                parts.append(command_text(cx, ty, l, size=size))
            else:
                parts.append(text(cx, ty, l, size=size))
        return body + "\n".join(parts)
    return body + multiline(cx, cy, lines, size=size, lh=lh)


def edge(d, dashed=False):
    dash = ' stroke-dasharray="6,4"' if dashed else ""
    return f'<path d="{d}" fill="none" stroke="#1a1a2e" stroke-width="1.5"{dash} marker-end="url(#arrow)"/>'


# Same colors as gen_work_flow.py. Red: the user writes or decides something.
# Purple (rect's default): the plugin does it on its own. The thicker border
# keeps them apart without color.
USER_FILL, USER_STROKE = "#FDE4E4", "#C62828"


def user_rect(x, y, w, h, rx=8):
    return rect(x, y, w, h, rx=rx, fill=USER_FILL, stroke=USER_STROKE, sw=2.5)


W, H = 820, 945  # same width as gen_work_flow.py, so text renders at the same size
svg = [
    f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" font-family="Segoe UI, Helvetica, Arial, sans-serif">',
    f'<rect x="0" y="0" width="{W}" height="{H}" fill="white"/>',
    '''<defs>
  <marker id="arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="8" markerHeight="8" orient="auto-start-reverse">
    <path d="M 0 0 L 10 5 L 0 10 z" fill="#1a1a2e"/>
  </marker>
</defs>''',
]

X = W / 2
Y_EPIC, H_EPIC = 20, 50
Y_CMD, H_CMD = 110, 50
Y_PROPBOX_TOP = 190
Y_PROPOSED, H_PROPOSED = 225, 46
GAP_STACK, H_STACK, W_STACK = 8, 36, 260
Y_CAND = [286, 286 + (H_STACK + GAP_STACK), 286 + 2 * (H_STACK + GAP_STACK)]
Y_PROPBOX_BOTTOM = Y_CAND[-1] + H_STACK + 15
Y_DIAMOND_C, HW_DIAMOND, HH_DIAMOND = Y_PROPBOX_BOTTOM + 85, 110, 45
Y_CREATE, H_CREATE = Y_DIAMOND_C + HH_DIAMOND + 60, 50
H_CREATED = 56  # Y_CREATED itself, and Y_WORK/H_WORK, are derived further down

# legend, top right, beside the entry box
X_LEGEND = W - 185
svg += [
    user_rect(X_LEGEND, 20, 20, 14, rx=4),
    text(X_LEGEND + 28, 31, "you write or decide", size=12, anchor="start"),
    rect(X_LEGEND, 42, 20, 14, rx=4),
    text(X_LEGEND + 28, 53, "the plugin does it for you", size=12, anchor="start"),
]

B, E = '<tspan font-weight="bold">', "</tspan>"

# first the epic itself, then the command that splits it
svg += [
    user_rect(X - 170, Y_CMD, 340, H_CMD),
    command_text(X, Y_CMD + H_CMD / 2 + 5, "/ai-sdlc:breakdown", size=15),
    user_rect(X - 170, Y_EPIC, 340, H_EPIC),
    text(X, Y_EPIC + 21, f"you {B}discuss{E} an {B}epic/story{E} in chat,"),
    text(X, Y_EPIC + 40, f"or {B}paste a description{E} of a bigger task"),
    edge(straight(X, Y_EPIC + H_EPIC, X, Y_CMD)),
]

# proposed group box, labelled top-left, corner-to-corner with the content
svg += [
    f'<rect x="40" y="{Y_PROPBOX_TOP}" width="{W - 80}" height="{Y_PROPBOX_BOTTOM - Y_PROPBOX_TOP}" rx="6" fill="#FFFDE7" stroke="#D9CB5B" stroke-width="1.5"/>',
    text(55, Y_PROPBOX_TOP + 20, "proposed issues", size=13, fill="#555", weight="bold", anchor="start"),
    rect(X - 170, Y_PROPOSED, 340, H_PROPOSED),
    *row(X, Y_PROPOSED + H_PROPOSED / 2, [
        {"text": "N", "size": 26, "weight": "bold", "fill": "#6B5CA5"},
        {"text": "×", "size": 14, "weight": "bold"},
        {"text": "candidate issues", "size": 14, "weight": "bold"},
    ], gap=[4, -6]),
    edge(straight(X, Y_CMD + H_CMD, X, Y_PROPOSED)),
]

# candidate issues: stacked vertically, one under another, not a row.
# Title pinned to the left edge, Problem/Scope/AC meta pinned to the right
# edge, same left-label/right-meta pattern as the created-issue boxes below
# -- not floating in the middle with the box's extra width going unused.
CANDIDATES = ["1. title + body", "2. title + body", "3. title + body"]
svg.append(edge(straight(X, Y_PROPOSED + H_PROPOSED, X, Y_CAND[0])))
for y, label in zip(Y_CAND, CANDIDATES):
    svg += [
        rect(X - W_STACK / 2, y, W_STACK, H_STACK),
        text(X - W_STACK / 2 + 14, y + H_STACK / 2 + 13 * 0.35, label, size=13, anchor="start"),
        text(X + W_STACK / 2 - 14, y + H_STACK / 2 + 11 * 0.35, "Problem / Scope / AC", size=11, fill="#6B5CA5", anchor="end"),
    ]

# diamond: a yes/no question
DIAMOND_QUESTION = "do you confirm?"
svg += [
    diamond(X, Y_DIAMOND_C, HW_DIAMOND, HH_DIAMOND, fill=USER_FILL, stroke=USER_STROKE, sw=2.5),
    text(X, Y_DIAMOND_C + 5, DIAMOND_QUESTION, size=13, weight="bold"),
    edge(straight(X, Y_CAND[-1] + H_STACK, X, Y_DIAMOND_C - HH_DIAMOND)),
]

# "no": left side, back up into the candidate list for editing
edit_x0, edit_y0 = diamond_edge_point(X, Y_DIAMOND_C, HW_DIAMOND, HH_DIAMOND, "top-left", 0.5)
LOOP_X = 60
svg += [
    edge(
        f"M {edit_x0} {edit_y0} L {LOOP_X + R} {edit_y0} "
        f"Q {LOOP_X} {edit_y0} {LOOP_X} {edit_y0 - R} "
        f"L {LOOP_X} {Y_PROPOSED + H_PROPOSED / 2 + R} "
        f"Q {LOOP_X} {Y_PROPOSED + H_PROPOSED / 2} {LOOP_X + R} {Y_PROPOSED + H_PROPOSED / 2} "
        f"L {X - 170} {Y_PROPOSED + H_PROPOSED / 2}",
        dashed=True,
    ),
    label_chip(LOOP_X, (edit_y0 + Y_PROPOSED + H_PROPOSED / 2) / 2, ["no"]),
]

# the loop isn't just "rejected, try again" -- it's the same editing this
# diagram would otherwise leave unlabelled: confirm/edit/merge/split/add/drop
# (breakdown.md step 3, README step 4), repeated until the N issues are in
# their actual final shape, not the first draft.
svg.append(multiline(
    170, (Y_PROPBOX_TOP + Y_PROPBOX_BOTTOM) / 2,
    ["edit, merge, split,", "add, or drop,", "then re-propose"],
    size=11, fill="#6B5CA5",
))

# "yes": create issues — label sits directly on the line, not beside it.
# True midpoint of the path would look closer to the arrowhead (the marker
# itself eats a few px right at the Y_CREATE end), so nudge the chip up to
# sit on the visual middle of the shaft instead of the full path length.
ARROWHEAD = 8
svg += [
    edge(straight(X, Y_DIAMOND_C + HH_DIAMOND, X, Y_CREATE)),
    label_chip(X, (Y_DIAMOND_C + HH_DIAMOND + Y_CREATE - ARROWHEAD) / 2, ["yes"]),
    rect(X - 160, Y_CREATE, 320, H_CREATE),
    *row(X, Y_CREATE + H_CREATE / 2, [
        {"text": "gh issue create", "size": 14, "weight": "bold", "mono": True},
        {"text": "×", "size": 14, "weight": "bold", "mono": True},
        {"text": "N", "size": 26, "weight": "bold", "fill": "#6B5CA5"},
    ]),
]

# created issues: same yellow-group treatment as the proposed tasks above,
# labelled top-left too, now that they're real instead of only proposed.
# GAP_OUTSIDE is deliberately the same on both sides: the fan-out bend sits
# GAP_OUTSIDE above the box's top edge, the join-back bend sits GAP_OUTSIDE
# below its bottom edge -- set explicitly, not derived as a path midpoint,
# so the two stay equal regardless of any other spacing change above/below.
CREATED = ["#101", "#102", "#103"]
GAP_OUTSIDE = 20
Y_CREATEDBOX_TOP = Y_CREATE + H_CREATE + 45
Y_CREATED = Y_CREATEDBOX_TOP + 35
Y_CREATEDBOX_BOTTOM = Y_CREATED + H_CREATED + 15
FAN_BEND2 = Y_CREATEDBOX_TOP - GAP_OUTSIDE
svg.append(f'<rect x="40" y="{Y_CREATEDBOX_TOP}" width="{W - 80}" height="{Y_CREATEDBOX_BOTTOM - Y_CREATEDBOX_TOP}" rx="6" fill="#FFFDE7" stroke="#D9CB5B" stroke-width="1.5"/>')
svg.append(text(55, Y_CREATEDBOX_TOP + 20, "created issues", size=13, fill="#555", weight="bold", anchor="start"))
for i, label in enumerate(CREATED):
    cx = X + (i - 1) * 230
    off = (i - 1)
    svg += [
        edge(elbow_v_then_h(X, Y_CREATE + H_CREATE, cx, Y_CREATED, bend_y=FAN_BEND2) if off else straight(X, Y_CREATE + H_CREATE, X, Y_CREATED)),
        rect(cx - 90, Y_CREATED, 180, H_CREATED),
        text(cx, Y_CREATED + 22, label, size=14),
        text(cx, Y_CREATED + 42, "new GitHub issue", size=11, fill="#6B5CA5"),
    ]

Y_WORK, H_WORK = Y_CREATEDBOX_BOTTOM + 55, 50

# fan back in, into the existing /ai-sdlc:work entry point (not repeated here)
JOIN_BEND = Y_CREATEDBOX_BOTTOM + GAP_OUTSIDE
for i in range(3):
    cx = X + (i - 1) * 230
    off = (i - 1)
    svg.append(edge(elbow_v_then_h(cx, Y_CREATED + H_CREATED, X, Y_WORK, bend_y=JOIN_BEND) if off else straight(X, Y_CREATED + H_CREATED, X, Y_WORK)))

svg += [
    user_rect(X - 170, Y_WORK, 340, H_WORK),
    command_text(X, Y_WORK + 21, "/ai-sdlc:work #&lt;issue-number&gt;"),
    text(X, Y_WORK + 39, "in a new session, one per issue", size=12),
]

svg.append("</svg>")

with open("breakdown-flow.svg", "w") as f:
    f.write("\n".join(svg))
print("wrote breakdown-flow.svg")
