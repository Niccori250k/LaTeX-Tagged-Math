#!/usr/bin/env python3
# SPDX-License-Identifier: CC0-1.0
"""Convert LaTeX inline math delimiters `$ ... $` to `\\( ... \\)` safely.

Respects LaTeX comments (`%`), escaped dollars (`\\$`), verbatim blocks/commands,
URLs (`\\url{...}`, `\\href{url}{...}`), TikZ `alt={...}` attributes, MathML
`intent`/`arg` string arguments (`\\MmlIntent`, `\\MmlIntentGroup`, `\\MmlArg`,
`\\Vinculum`), display `$$ ... $$` blocks, and inline math nested inside text
boxes (`\\text{...}`, `\\mbox{...}`, `\\hbox{...}`, `\\intertext{...}`,
`\\footnote{...}`).
"""

from __future__ import annotations

import argparse
from pathlib import Path
import re
import sys

TEXT_BOX_CMDS = {"text", "mbox", "hbox", "intertext", "shortintertext", "footnote", "footnotetext"}
RAW_FIRST_ARG_CMDS = {"href", "MmlIntent", "MmlIntentGroup", "MmlArg", "Vinculum"}
RAW_SINGLE_ARG_CMDS = {"url", "nolinkurl", "label", "ref", "eqref", "pageref"}


def _read_control_word(src: str, pos: int) -> tuple[str, int]:
    """Assuming src[pos] == '\\\\', return (command_name, next_pos)."""
    n = len(src)
    if pos + 1 >= n:
        return "", pos + 1
    if not src[pos + 1].isalpha():
        return src[pos + 1], pos + 2
    j = pos + 1
    while j < n and src[j].isalpha():
        j += 1
    return src[pos + 1 : j], j


def _skip_ws_and_opt_args(src: str, pos: int) -> tuple[str, int]:
    """Consume optional spaces and `[...]` arguments, returning (consumed, next_pos)."""
    n = len(src)
    start = pos
    while pos < n and src[pos] in " \t":
        pos += 1
    if pos < n and src[pos] == "[":
        depth = 0
        while pos < n:
            if src[pos] == "\\":
                pos += 2
                continue
            if src[pos] == "[":
                depth += 1
            elif src[pos] == "]":
                depth -= 1
                if depth == 0:
                    pos += 1
                    break
            pos += 1
    return src[start:pos], pos


def _scan_balanced_braces(src: str, open_idx: int) -> int:
    """Return index of matching '}' for '{' at open_idx, ignoring escaped chars and comments."""
    depth = 0
    i = open_idx
    n = len(src)
    while i < n:
        ch = src[i]
        if ch == "\\":
            i += 2
            continue
        if ch == "%":
            nl = src.find("\n", i)
            i = n if nl < 0 else nl + 1
            continue
        if ch == "{":
            depth += 1
        elif ch == "}":
            depth -= 1
            if depth == 0:
                return i
        i += 1
    raise ValueError(f"Unmatched '{{' at offset {open_idx}")


def convert_segment(src: str, *, mode: str = "text", raw_issues: list[str] | None = None, file_label: str = "") -> str:
    """Recursively convert inline `$ ... $` to `\\( ... \\)` in a TeX string."""
    out: list[str] = []
    i = 0
    n = len(src)
    in_inline_dollar = mode == "inline_dollar"

    while i < n:
        ch = src[i]

        # 1. Comments (not escaped)
        if ch == "%":
            nl = src.find("\n", i)
            end = n if nl < 0 else nl + 1
            out.append(src[i:end])
            i = end
            continue

        # 2. Control sequences & special macros
        if ch == "\\":
            if i + 1 < n and src[i + 1] == "(":
                out.append(r"\(")
                i += 2
                continue
            if i + 1 < n and src[i + 1] == ")":
                out.append(r"\)")
                i += 2
                continue
            cmd, after_cmd = _read_control_word(src, i)

            # \verb<delim>...<delim>
            if cmd == "verb":
                j = after_cmd
                if j < n and src[j] == "*":
                    j += 1
                if j < n:
                    delim = src[j]
                    end_v = src.find(delim, j + 1)
                    if end_v >= 0:
                        out.append(src[i : end_v + 1])
                        i = end_v + 1
                        continue

            # \begin{verbatim}...\end{verbatim}
            if cmd == "begin":
                k = after_cmd
                while k < n and src[k] in " \t":
                    k += 1
                if k < n and src[k] == "{":
                    eb = _scan_balanced_braces(src, k)
                    env_name = src[k + 1 : eb].strip()
                    if env_name in ("verbatim", "verbatim*", "lstlisting"):
                        end_pat = rf"\end{{{env_name}}}"
                        end_idx = src.find(end_pat, eb + 1)
                        if end_idx >= 0:
                            out.append(src[i : end_idx + len(end_pat)])
                            i = end_idx + len(end_pat)
                            continue
                    if env_name in ("equation", "equation*", "align", "align*", "gather", "gather*", "multline", "multline*", "eqnarray", "eqnarray*"):
                        end_pat = rf"\end{{{env_name}}}"
                        end_idx = src.find(end_pat, eb + 1)
                        if end_idx >= 0:
                            body = src[eb + 1 : end_idx]
                            converted_body = convert_segment(
                                body, mode="math", raw_issues=raw_issues, file_label=file_label
                            )
                            out.append(src[i : eb + 1] + converted_body + end_pat)
                            i = end_idx + len(end_pat)
                            continue

            # Single raw-argument commands (\url{...}, etc.)
            if cmd in RAW_SINGLE_ARG_CMDS:
                opt, k = _skip_ws_and_opt_args(src, after_cmd)
                while k < n and src[k] in " \t":
                    k += 1
                if k < n and src[k] == "{":
                    eb = _scan_balanced_braces(src, k)
                    out.append(src[i : eb + 1])
                    i = eb + 1
                    continue

            # Commands whose first brace argument is literal metadata (e.g. \MmlIntent{$x}{...}, \href{url}{text})
            if cmd in RAW_FIRST_ARG_CMDS:
                k = after_cmd
                while k < n and src[k] in " \t":
                    k += 1
                if k < n and src[k] == "{":
                    eb = _scan_balanced_braces(src, k)
                    out.append(src[i : eb + 1])
                    i = eb + 1
                    continue

            # Text box inside math or text (may contain nested inline math)
            if cmd in TEXT_BOX_CMDS:
                k = after_cmd
                while k < n and src[k] in " \t":
                    k += 1
                if k < n and src[k] == "{":
                    eb = _scan_balanced_braces(src, k)
                    inner = src[k + 1 : eb]
                    conv_inner = convert_segment(
                        inner, mode="text", raw_issues=raw_issues, file_label=file_label
                    )
                    out.append(src[i : k + 1] + conv_inner + "}")
                    i = eb + 1
                    continue

            # \[ ... \] display math
            if cmd == "[":
                end_disp = src.find(r"\]", after_cmd)
                if end_disp >= 0:
                    body = src[after_cmd:end_disp]
                    conv_body = convert_segment(
                        body, mode="math", raw_issues=raw_issues, file_label=file_label
                    )
                    out.append(r"\[" + conv_body + r"\]")
                    i = end_disp + 2
                    continue

            out.append(src[i:after_cmd])
            i = after_cmd
            continue

        # 3. Skip TikZ alt={...}
        if src.startswith("alt", i) and (i == 0 or not src[i - 1].isalpha()):
            m_alt = re.match(r"alt\s*=\s*\{", src[i:])
            if m_alt:
                brace_idx = i + m_alt.end() - 1
                eb = _scan_balanced_braces(src, brace_idx)
                out.append(src[i : eb + 1])
                i = eb + 1
                continue

        # 4. Dollar signs ($ and $$)
        if ch == "$":
            if i + 1 < n and src[i + 1] == "$":
                # Display $$ ... $$
                if raw_issues is not None:
                    raw_issues.append(f"{file_label}: found display $$ at offset {i}")
                end_dd = src.find("$$", i + 2)
                if end_dd >= 0:
                    out.append(src[i : end_dd + 2])
                    i = end_dd + 2
                    continue
                out.append("$$")
                i += 2
                continue

            if in_inline_dollar:
                # Closing inline $
                out.append(r"\)")
                return "".join(out), i + 1  # type: ignore[return-value]

            if raw_issues is not None:
                raw_issues.append(f"{file_label}: found raw inline $ at offset {i}")
            # Opening inline $: recursively parse until matching closing $
            out.append(r"\(")
            inner_conv, next_i = _convert_inline_dollar_span(
                src, i + 1, raw_issues=raw_issues, file_label=file_label
            )
            out.append(inner_conv)
            i = next_i
            continue

        out.append(ch)
        i += 1

    if in_inline_dollar:
        raise ValueError(f"{file_label}: unclosed inline '$' math expression")
    return "".join(out)


def _convert_inline_dollar_span(
    src: str, start: int, *, raw_issues: list[str] | None = None, file_label: str = ""
) -> tuple[str, int]:
    """Parse from right after opening '$' up to and consuming matching closing '$'."""
    out: list[str] = []
    i = start
    n = len(src)
    while i < n:
        ch = src[i]
        if ch == "%":
            nl = src.find("\n", i)
            end = n if nl < 0 else nl + 1
            out.append(src[i:end])
            i = end
            continue
        if ch == "\\":
            cmd, after_cmd = _read_control_word(src, i)
            if cmd in RAW_FIRST_ARG_CMDS or cmd in RAW_SINGLE_ARG_CMDS:
                k = after_cmd
                while k < n and src[k] in " \t":
                    k += 1
                if k < n and src[k] == "{":
                    eb = _scan_balanced_braces(src, k)
                    out.append(src[i : eb + 1])
                    i = eb + 1
                    continue
            if cmd in TEXT_BOX_CMDS:
                k = after_cmd
                while k < n and src[k] in " \t":
                    k += 1
                if k < n and src[k] == "{":
                    eb = _scan_balanced_braces(src, k)
                    inner = src[k + 1 : eb]
                    conv_inner = convert_segment(
                        inner, mode="text", raw_issues=raw_issues, file_label=file_label
                    )
                    out.append(src[i : k + 1] + conv_inner + "}")
                    i = eb + 1
                    continue
            out.append(src[i:after_cmd])
            i = after_cmd
            continue
        if ch == "$":
            out.append(r"\)")
            return "".join(out), i + 1
        out.append(ch)
        i += 1
    raise ValueError(f"{file_label}: unclosed inline '$' starting at offset {start - 1}")


def collect_tex_files(paths: list[Path]) -> list[Path]:
    files: list[Path] = []
    for p in paths:
        if p.is_file():
            files.append(p)
        elif p.is_dir():
            files.extend(sorted(p.rglob("*.tex")))
        else:
            raise FileNotFoundError(f"Path not found: {p}")
    return files


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Convert LaTeX inline `$...$` to `\\(...\\)`.")
    parser.add_argument("paths", nargs="+", type=Path, help="Files or directories of .tex files.")
    parser.add_argument(
        "--check",
        action="store_true",
        help="Verify no raw inline `$` or `$$` delimiters remain; exit 1 if found.",
    )
    parser.add_argument("--dry-run", action="store_true", help="Report files that would change.")
    args = parser.parse_args(argv)

    tex_files = collect_tex_files(args.paths)
    issues: list[str] = []
    changed = 0

    for fpath in tex_files:
        raw = fpath.read_text(encoding="utf-8")
        converted = convert_segment(raw, mode="text", raw_issues=issues if args.check else None, file_label=str(fpath))
        if converted != raw:
            changed += 1
            if args.dry_run:
                print(f"WOULD CONVERT: {fpath}")
            elif not args.check:
                fpath.write_text(converted, encoding="utf-8")
                print(f"CONVERTED: {fpath}")

    if args.check:
        if issues:
            for item in issues[:30]:
                print(f"CHECK FAIL: {item}", file=sys.stderr)
            if len(issues) > 30:
                print(f"... and {len(issues) - 30} more", file=sys.stderr)
            return 1
        print(f"CHECK OK: {len(tex_files)} .tex files use \\(...\\) cleanly with 0 raw $ delimiters.")
        return 0

    print(f"Processed {len(tex_files)} files; modified {changed}.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
