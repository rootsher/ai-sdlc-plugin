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


def label_chip(cx, cy, lines, size=12, pad_x=8, pad_y=4, lh=15, bold_last=False):
    w = max(visible_len(l) for l in lines) * (size * 0.62) + pad_x * 2
    h = len(lines) * lh + pad_y * 2
    x, y = cx - w / 2, cy - h / 2
    body = f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" fill="#d9d9d9"/>\n'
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


W, H = 900, 810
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
Y_CHAT, H_CHAT = 20, 50
Y_CMD, H_CMD = 110, 50
Y_PROPOSED, H_PROPOSED = 200, 46
Y_CAND, H_CAND = 300, 56
Y_DIAMOND_C, HW_DIAMOND, HH_DIAMOND = 430, 110, 45
Y_CREATE, H_CREATE = 550, 50
Y_CREATED, H_CREATED = 650, 56
Y_WORK, H_WORK = 740, 50

# entry: the epic, talked through or pasted
svg += [
    rect(X - 200, Y_CHAT, 400, H_CHAT),
    text(X, Y_CHAT + H_CHAT / 2 + 5, "epic/story: discussed in chat, or pasted"),
]

# command
svg += [
    rect(X - 150, Y_CMD, 300, H_CMD, fill="white"),
    command_text(X, Y_CMD + H_CMD / 2 + 5, "/ai-sdlc:breakdown"),
    edge(straight(X, Y_CHAT + H_CHAT, X, Y_CMD)),
]

# proposed group box (no caption: the yes/no confirm step below already
# makes "not yet created" obvious, and a label here only restated that)
Y_PROPBOX, H_PROPBOX = 180, 215
svg += [
    f'<rect x="40" y="{Y_PROPBOX}" width="{W - 80}" height="{H_PROPBOX}" rx="6" fill="#FFFDE7" stroke="#D9CB5B" stroke-width="1.5"/>',
    rect(X - 170, Y_PROPOSED, 340, H_PROPOSED, fill="white"),
    text(X - 60, Y_PROPOSED + H_PROPOSED / 2 + 9, "N", size=26, weight="bold", fill="#6B5CA5"),
    text(X + 5, Y_PROPOSED + H_PROPOSED / 2 + 5, "issues proposed in chat", anchor="start"),
    edge(straight(X, Y_CMD + H_CMD, X, Y_PROPOSED)),
]

CANDIDATES = ["title + body #1", "title + body #2", "title + body #3"]
FAN_BEND = (Y_PROPOSED + H_PROPOSED + Y_CAND) / 2
W_CAND = 200
for i, label in enumerate(CANDIDATES):
    cx = X + (i - 1) * 230
    off = (i - 1)
    svg += [
        edge(elbow_v_then_h(X, Y_PROPOSED + H_PROPOSED, cx, Y_CAND, bend_y=FAN_BEND) if off else straight(X, Y_PROPOSED + H_PROPOSED, X, Y_CAND)),
        rect(cx - W_CAND / 2, Y_CAND, W_CAND, H_CAND, fill="white"),
        text(cx, Y_CAND + 22, label, size=13),
        text(cx, Y_CAND + 42, "Problem / Scope / AC", size=11, fill="#6B5CA5"),
    ]

# diamond: a real yes/no question, matching work-flow.svg's diamond style
svg += [
    diamond(X, Y_DIAMOND_C, HW_DIAMOND, HH_DIAMOND),
    text(X, Y_DIAMOND_C + 5, "ready to create?", size=13, weight="bold"),
    edge(straight(X, Y_CAND + H_CAND, X, Y_DIAMOND_C - HH_DIAMOND)),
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

# "yes": create issues
yes_x0, yes_y0 = diamond_edge_point(X, Y_DIAMOND_C, HW_DIAMOND, HH_DIAMOND, "bottom-right", 0.5)
svg += [
    edge(straight(X, Y_DIAMOND_C + HH_DIAMOND, X, Y_CREATE)),
    label_chip(X + 60, (Y_DIAMOND_C + HH_DIAMOND + Y_CREATE) / 2, ["yes"]),
    rect(X - 160, Y_CREATE, 320, H_CREATE, fill="white"),
    command_text(X, Y_CREATE + H_CREATE / 2 + 5, "gh issue create × N"),
]

CREATED = ["#101", "#102", "#103"]
FAN_BEND2 = (Y_CREATE + H_CREATE + Y_CREATED) / 2
for i, label in enumerate(CREATED):
    cx = X + (i - 1) * 230
    off = (i - 1)
    svg += [
        edge(elbow_v_then_h(X, Y_CREATE + H_CREATE, cx, Y_CREATED, bend_y=FAN_BEND2) if off else straight(X, Y_CREATE + H_CREATE, X, Y_CREATED)),
        rect(cx - 90, Y_CREATED, 180, H_CREATED, fill="white"),
        text(cx, Y_CREATED + 22, label, size=14),
        text(cx, Y_CREATED + 42, "new GitHub issue", size=11, fill="#6B5CA5"),
    ]

# fan back in, into the existing /ai-sdlc:work entry point (not repeated here)
JOIN_BEND = (Y_CREATED + H_CREATED + Y_WORK) / 2
for i in range(3):
    cx = X + (i - 1) * 230
    off = (i - 1)
    svg.append(edge(elbow_v_then_h(cx, Y_CREATED + H_CREATED, X, Y_WORK, bend_y=JOIN_BEND) if off else straight(X, Y_CREATED + H_CREATED, X, Y_WORK)))

svg += [
    rect(X - 220, Y_WORK, 440, H_WORK),
    command_text(X, Y_WORK + H_WORK / 2 + 5, "/ai-sdlc:work #&lt;issue-number&gt;, one at a time"),
]

svg.append("</svg>")

with open("breakdown-flow.svg", "w") as f:
    f.write("\n".join(svg))
print("wrote breakdown-flow.svg")
