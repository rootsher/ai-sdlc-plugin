#!/usr/bin/env python3
# Regenerates work-flow.svg. Run from this directory: python3 gen_work_flow.py
#
# Hand-built instead of mermaid: mermaid's dagre-wrapper renderer hard-codes a
# small rounded-corner wiggle on every branch/merge point and ignores both the
# `curve` and `defaultRenderer` flowchart config options meant to control it
# (confirmed by rendering identical diagrams with different values, byte-for-
# byte same output), so a mermaid source can't get the sharp elbow connectors
# this diagram needs.

R = 10  # corner radius for every elbow


def visible_len(s):
    """Character count as rendered, not as written: XML entities like &lt;
    count as one visible character, not four, for width calculations."""
    return len(s.replace("&lt;", "<").replace("&gt;", ">").replace("&amp;", "&"))


def elbow_v_then_h(x1, y1, x2, y2, r=R, bend_y=None):
    """Vertical from (x1,y1), bend at bend_y (default: midway to y2), horizontal into (x2,y2)."""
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
    """Point a fraction t along the diamond edge from 'bottom' or 'top' toward left/right.
    corner: 'bottom-left', 'bottom-right', 'top-left', 'top-right'."""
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
    """Literal /slash-command text: bold + monospace, so it visually reads as code."""
    return text(x, y, s, size=size, weight="bold", family=MONO, fill=fill, anchor=anchor)


def multiline(cx, cy, lines, size=14, lh=18, **kw):
    n = len(lines)
    start = cy - (n - 1) * lh / 2
    return "\n".join(text(cx, start + i * lh + size * 0.35, l, size=size, **kw) for i, l in enumerate(lines))


def diamond(cx, cy, hw, hh, fill="white", stroke="#1a1a2e", sw=1.5):
    pts = f"{cx},{cy - hh} {cx + hw},{cy} {cx},{cy + hh} {cx - hw},{cy}"
    return f'<polygon points="{pts}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"/>'


def label_chip(cx, cy, lines, size=12, pad_x=8, pad_y=4, lh=15, bold_last=False, fill="#d9d9d9"):
    w = max(visible_len(l) for l in lines) * (size * 0.62) + pad_x * 2
    h = len(lines) * lh + pad_y * 2
    x, y = cx - w / 2, cy - h / 2
    body = f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" fill="{fill}"/>\n'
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


def edge(d, dashed=False, user=False):
    dash = ' stroke-dasharray="6,4"' if dashed else ""
    color, marker = (USER_STROKE, "arrow-user") if user else ("#1a1a2e", "arrow")
    return f'<path d="{d}" fill="none" stroke="{color}" stroke-width="1.5"{dash} marker-end="url(#{marker})"/>'


# Red: the user writes or decides something. Purple (rect's default): the
# plugin does it on its own. The thicker border keeps them apart without color.
USER_FILL, USER_STROKE = "#FDE4E4", "#C62828"


def user_rect(x, y, w, h):
    return rect(x, y, w, h, fill=USER_FILL, stroke=USER_STROKE, sw=2.5)


W, H = 820, 1150
H_LEGEND = 60  # strip above y=0
svg = [
    f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 {-H_LEGEND} {W} {H + H_LEGEND}" font-family="Segoe UI, Helvetica, Arial, sans-serif">',
    f'<rect x="0" y="{-H_LEGEND}" width="{W}" height="{H + H_LEGEND}" fill="white"/>',
    '''<defs>
  <marker id="arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="8" markerHeight="8" orient="auto-start-reverse">
    <path d="M 0 0 L 10 5 L 0 10 z" fill="#1a1a2e"/>
  </marker>
  <marker id="arrow-user" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="8" markerHeight="8" orient="auto-start-reverse">
    <path d="M 0 0 L 10 5 L 0 10 z" fill="#C62828"/>
  </marker>
</defs>''',
]

Y_ENTRY, H_ENTRY = 20, 50
Y_WORKBOX, H_WORKBOX = 110, 160
Y_WORKNODE, H_WORKNODE = 150, 50
Y_SPEC, H_SPEC = 320, 50
Y_DIAMOND_C, HW_DIAMOND, HH_DIAMOND = 445, 95, 45
Y_GATE, H_GATE = 560, 50
# implementation group: tasks.md fans out into tasks, each delegated to an agent
Y_IMPLBOX = 645
Y_IMPL, H_IMPL = 680, 46          # tasks.md node (both gate branches enter here)
Y_TASK, H_TASK = 785, 56          # one box per task, agent named inside
Y_REVIEW, H_REVIEW = 895, 56     # review + PR
H_IMPLBOX = Y_REVIEW + H_REVIEW + 22 - Y_IMPLBOX
Y_HANDOFF, H_HANDOFF = 985, 50
Y_PR, H_PR = 1075, 50

X_ISSUE, X_DESC = 195, 600
X_SPEC = W / 2

# legend
svg += [
    user_rect(195, -42, 30, 20),
    text(235, -27, "you write or decide", size=13, anchor="start"),
    rect(420, -42, 30, 20, rx=5),
    text(460, -27, "the plugin does it for you", size=13, anchor="start"),
]

# Entry nodes
svg += [
    user_rect(X_ISSUE - 150, Y_ENTRY, 300, H_ENTRY),
    text(X_ISSUE, Y_ENTRY + H_ENTRY / 2 + 5, "GitHub issue #&lt;issue-number&gt;"),
    user_rect(X_DESC - 150, Y_ENTRY, 300, H_ENTRY),
    text(X_DESC, Y_ENTRY + H_ENTRY / 2 + 5, "&lt;description&gt;, no issue"),
]

# /work group box
svg += [
    f'<rect x="20" y="{Y_WORKBOX}" width="{W - 40}" height="{H_WORKBOX}" rx="6" fill="#FFFDE7" stroke="#D9CB5B" stroke-width="1.5"/>',
    command_text(W / 2, Y_WORKBOX + 20, "/ai-sdlc:work", size=13, fill="#555"),
    user_rect(X_ISSUE - 140, Y_WORKNODE, 280, H_WORKNODE),
    command_text(X_ISSUE, Y_WORKNODE + H_WORKNODE / 2 + 5, "/ai-sdlc:work #&lt;issue-number&gt;"),
    user_rect(X_DESC - 140, Y_WORKNODE, 280, H_WORKNODE),
    command_text(X_DESC, Y_WORKNODE + H_WORKNODE / 2 + 5, "/ai-sdlc:work &lt;description&gt;"),
    edge(straight(X_ISSUE, Y_ENTRY + H_ENTRY, X_ISSUE, Y_WORKNODE)),
    edge(straight(X_DESC, Y_ENTRY + H_ENTRY, X_DESC, Y_WORKNODE)),
]

# spec + plan
svg += [
    rect(X_SPEC - 90, Y_SPEC, 180, H_SPEC),
    text(X_SPEC, Y_SPEC + H_SPEC / 2 + 5, "spec + plan"),
    edge(elbow_v_then_h(X_ISSUE, Y_WORKNODE + H_WORKNODE, X_SPEC - 25, Y_SPEC)),
    edge(elbow_v_then_h(X_DESC, Y_WORKNODE + H_WORKNODE, X_SPEC + 25, Y_SPEC)),
]

# clarification loop: only when something in the spec is unclear
X_ASK, W_ASK = 590, 160
svg += [
    user_rect(X_ASK, Y_SPEC, W_ASK, H_SPEC),
    text(X_ASK + W_ASK / 2, Y_SPEC + H_SPEC / 2 + 5, "you answer questions"),
    edge(straight(X_SPEC + 90, Y_SPEC + 17, X_ASK, Y_SPEC + 17)),
    edge(straight(X_ASK, Y_SPEC + 35, X_SPEC + 90, Y_SPEC + 35), user=True),
    text((X_SPEC + 90 + X_ASK) / 2, Y_SPEC + 10, "if unclear", size=12),
]

# diamond
svg += [
    diamond(X_SPEC, Y_DIAMOND_C, HW_DIAMOND, HH_DIAMOND, fill="#ECECFF", stroke="#6B5CA5"),
    text(X_SPEC, Y_DIAMOND_C + 5, "critical or large?", size=13, weight="bold"),
    edge(straight(X_SPEC, Y_SPEC + H_SPEC, X_SPEC, Y_DIAMOND_C - HH_DIAMOND)),
]

# yes/no branches: leave the diamond exactly on its boundary (t fraction along
# each lower edge), bend at one shared row so both labels line up, labels sit
# centered right on their own line.
EXIT_T = 0.6
yes_x0, yes_y0 = diamond_edge_point(X_SPEC, Y_DIAMOND_C, HW_DIAMOND, HH_DIAMOND, "bottom-left", EXIT_T)
no_x0, no_y0 = diamond_edge_point(X_SPEC, Y_DIAMOND_C, HW_DIAMOND, HH_DIAMOND, "bottom-right", EXIT_T)
X_YES, X_NO = X_SPEC - 140, X_SPEC + 10
BRANCH_BEND_Y = (max(yes_y0, no_y0) + min(Y_GATE, Y_IMPL)) / 2
svg += [
    f'<rect x="70" y="{Y_IMPLBOX}" width="{W - 140}" height="{H_IMPLBOX}" rx="6" fill="#FFFDE7" stroke="#D9CB5B" stroke-width="1.5"/>',
    command_text(86, Y_IMPLBOX + 20, "/speckit.implement", size=12, fill="#555", anchor="start"),
    edge(elbow_v_then_h(yes_x0, yes_y0, X_YES, Y_GATE, bend_y=BRANCH_BEND_Y)),
    label_chip(X_YES, BRANCH_BEND_Y, ["yes"]),
    edge(elbow_v_then_h(no_x0, no_y0, X_NO, Y_IMPL, bend_y=BRANCH_BEND_Y)),
    label_chip(X_NO, BRANCH_BEND_Y, ["no"]),
    user_rect(X_YES - 115, Y_GATE, 230, H_GATE),
    text(X_YES, Y_GATE + 21, "you agree, in any words,", size=14),
    text(X_YES, Y_GATE + 40, 'or <tspan font-family="%s" font-weight="bold">/ai-sdlc:approve</tspan>' % MONO, size=13),
    edge(elbow_v_then_h(X_YES, Y_GATE + H_GATE, X_SPEC - 25, Y_IMPL, bend_y=(Y_GATE + H_GATE + Y_IMPLBOX) / 2)),
]

# implementation: tasks.md is the result of the plan; every task goes to the
# agent the delegation table in commands/work.md picks for it (or stays with
# the main session), then one review + PR for the lot.
TASKS = [
    (X_SPEC - 225, "T001: migration", "postgres-pro", True),
    (X_SPEC, "T002: React component", "react-specialist", True),
    (X_SPEC + 225, "T003: e2e tests (Playwright)", "test-automator", True),
]
W_TASK = 200
svg += [
    rect(X_SPEC - 110, Y_IMPL, 220, H_IMPL),
    text(X_SPEC, Y_IMPL + H_IMPL / 2 + 5, "tasks.md: list of tasks"),
]
FAN_BEND = (Y_IMPL + H_IMPL + Y_TASK) / 2
JOIN_BEND = (Y_TASK + H_TASK + Y_REVIEW) / 2
for i, (tx, label, agent, is_agent) in enumerate(TASKS):
    off = (i - 1) * 40
    svg += [
        edge(elbow_v_then_h(X_SPEC + off, Y_IMPL + H_IMPL, tx, Y_TASK, bend_y=FAN_BEND) if off else straight(X_SPEC, Y_IMPL + H_IMPL, X_SPEC, Y_TASK)),
        rect(tx - W_TASK / 2, Y_TASK, W_TASK, H_TASK),
        text(tx, Y_TASK + 22, label, size=13),
        (command_text(tx, Y_TASK + 42, "&#8594; " + agent, size=12, fill="#6B5CA5") if is_agent
         else text(tx, Y_TASK + 42, "&#8594; " + agent, size=12, fill="#6B5CA5", weight="bold")),
        edge(elbow_v_then_h(tx, Y_TASK + H_TASK, X_SPEC + off * 1.5, Y_REVIEW, bend_y=JOIN_BEND) if off else straight(X_SPEC, Y_TASK + H_TASK, X_SPEC, Y_REVIEW)),
    ]
svg += [
    label_chip(X_SPEC - 225, FAN_BEND - 14, ["one task = one agent"], size=11),
    rect(X_SPEC - 170, Y_REVIEW, 340, H_REVIEW),
    text(X_SPEC, Y_REVIEW + 22, "review, PR", size=14),
    command_text(X_SPEC, Y_REVIEW + 42, "code-reviewer (+ security-auditor)", size=12, fill="#6B5CA5"),
]

# handoff, PR review
svg += [
    rect(X_SPEC - 135, Y_HANDOFF, 270, H_HANDOFF),
    command_text(X_SPEC, Y_HANDOFF + H_HANDOFF / 2 + 5, "/ai-sdlc:handoff, automatic"),
    edge(straight(X_SPEC, Y_REVIEW + H_REVIEW, X_SPEC, Y_HANDOFF)),
    user_rect(X_SPEC - 90, Y_PR, 180, H_PR),
    text(X_SPEC, Y_PR + H_PR / 2 + 5, "you review the PR"),
    edge(straight(X_SPEC, Y_HANDOFF + H_HANDOFF, X_SPEC, Y_PR)),
]

# loop-backs: exit left/right of the PR box, out to the margins, back in from
# BELOW the matching /work box (consistent with every other connection in the
# diagram being vertical), offset from that box's existing bottom exit line
# so the two don't overlap.
LEFT_X, RIGHT_X = 50, W - 50
PR_LEFT, PR_RIGHT = X_SPEC - 90, X_SPEC + 90
PR_MIDY = Y_PR + H_PR / 2
WORKNODE_BOTTOM = Y_WORKNODE + H_WORKNODE
ENTRY_Y = WORKNODE_BOTTOM + 30
X_ISSUE_ENTRY = X_ISSUE - 90
X_DESC_ENTRY = X_DESC + 90

d_issue = (
    f"M {PR_LEFT} {PR_MIDY} L {LEFT_X + R} {PR_MIDY} "
    f"Q {LEFT_X} {PR_MIDY} {LEFT_X} {PR_MIDY - R} "
    f"L {LEFT_X} {ENTRY_Y + R} "
    f"Q {LEFT_X} {ENTRY_Y} {LEFT_X + R} {ENTRY_Y} "
    f"L {X_ISSUE_ENTRY - R} {ENTRY_Y} "
    f"Q {X_ISSUE_ENTRY} {ENTRY_Y} {X_ISSUE_ENTRY} {ENTRY_Y - R} "
    f"L {X_ISSUE_ENTRY} {WORKNODE_BOTTOM}"
)
d_desc = (
    f"M {PR_RIGHT} {PR_MIDY} L {RIGHT_X - R} {PR_MIDY} "
    f"Q {RIGHT_X} {PR_MIDY} {RIGHT_X} {PR_MIDY - R} "
    f"L {RIGHT_X} {ENTRY_Y + R} "
    f"Q {RIGHT_X} {ENTRY_Y} {RIGHT_X - R} {ENTRY_Y} "
    f"L {X_DESC_ENTRY + R} {ENTRY_Y} "
    f"Q {X_DESC_ENTRY} {ENTRY_Y} {X_DESC_ENTRY} {ENTRY_Y - R} "
    f"L {X_DESC_ENTRY} {WORKNODE_BOTTOM}"
)
svg += [
    edge(d_issue, dashed=True, user=True),
    edge(d_desc, dashed=True, user=True),
    label_chip((PR_LEFT + LEFT_X) / 2, PR_MIDY, ["fix needed:", "/ai-sdlc:work #&lt;issue-number&gt;"], bold_last=True, fill=USER_FILL),
    label_chip((PR_RIGHT + RIGHT_X) / 2, PR_MIDY, ["fix needed:", "/ai-sdlc:work &lt;folder-number&gt;"], bold_last=True, fill=USER_FILL),
]

svg.append("</svg>")

with open("work-flow.svg", "w") as f:
    f.write("\n".join(svg))
print("wrote work-flow.svg")
