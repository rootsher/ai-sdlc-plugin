#!/usr/bin/env python3
"""Print the files a shell command (stdin) visibly writes to, one per line.

Usage: bash-write-targets.py <cwd>. Used by gate-implementation.sh. A
best-effort net for the usual ways around Edit/Write (redirects, tee, sed -i,
perl -i, cp, mv), not a sandbox: a script that writes files itself is not
seen. Anything unparsable prints nothing.
"""
import os
import re
import shlex
import sys

SEPARATORS = {";", "&&", "||", "|", "&", "(", ")", "|&", ";;"}
REDIRECTS = {">", ">>", ">|", "&>", "&>>"}


def words_of(command):
    # Heredoc bodies are data, not shell.
    command = re.sub(
        r"(<<-?\s*(['\"]?)(\w+)\2[^\n]*\n).*?^\s*\3\s*$",
        r"\1", command, flags=re.S | re.M,
    )
    command = command.replace("\\\n", " ").replace("\n", " ; ")
    lexer = shlex.shlex(command, posix=True, punctuation_chars=True)
    lexer.whitespace_split = True
    lexer.commenters = ""
    return list(lexer)


def simple_command_targets(words):
    while words and re.match(r"^\w+=", words[0]):
        words = words[1:]
    if not words:
        return []
    name = os.path.basename(words[0])
    flags = [w for w in words[1:] if w.startswith("-")]
    operands = [w for w in words[1:] if not w.startswith("-")]
    if name == "tee":
        return operands
    if name in ("cp", "mv"):
        return operands[-1:]
    if name in ("sed", "perl") and any(
        re.match(r"^-[a-zA-Z]*i", f) or f.startswith("--in-place") for f in flags
    ):
        has_script_flag = any(re.match(r"^-[a-zA-Z]*[ef]$", f) for f in flags)
        # With -e/-f the script still sits among the operands; it is harmless
        # noise only if dropped, so drop the first operand either way.
        return operands[1:] if operands[1:] or has_script_flag else operands
    return []


def resolve(cwd, path):
    if not path or "$" in path or "`" in path:
        return None
    path = os.path.expanduser(path)
    if cwd is None and not os.path.isabs(path):
        return None
    return os.path.normpath(os.path.join(cwd or "/", path))


def main():
    cwd = sys.argv[1]
    try:
        words = words_of(sys.stdin.read())
    except ValueError:
        return
    # `cd` moves every later relative path. A directory we can't resolve makes
    # them unknown (None) until the next absolute cd; don't guess.
    current, redirected, i = [], [], 0
    while i <= len(words):
        word = words[i] if i < len(words) else ";"
        if word in REDIRECTS and i + 1 < len(words):
            redirected.append(words[i + 1])
            i += 1
        elif word in SEPARATORS:
            for target in redirected + simple_command_targets(current):
                path = resolve(cwd, target)
                if path:
                    print(path)
            if current and current[0] == "cd":
                cwd = resolve(cwd, current[1]) if len(current) == 2 else None
            current, redirected = [], []
        else:
            current.append(word)
        i += 1


main()
