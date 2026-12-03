# LaTeX-Tagged-Math

A workspace and shared LaTeX/Lua package suite (`sty/`) for producing **well-tagged, PDF/UA-2 compliant mathematical PDFs** with embedded **MathML 4 semantic `intent`** using **LuaLaTeX** and the LaTeX3 Tagging Project (`tagpdf`, `latex-lab`, and `luamml`).

---

## License (TL;DR)

**CC0 1.0 Universal (Public Domain Dedication) applies to everything in [`sty/`](sty/) and all original contents of this repository, except for specific files or works whose own license is specified in their respective directories.**

- Repository-wide public domain dedication: [`LICENSE`](LICENSE)
- Style & Lua suite dedication: [`sty/LICENSE`](sty/LICENSE)
- Third-party or copyleft adaptations (for example, `StacksProject-<Section>/` chapters adapted from the Stacks Project under the **GNU Free Documentation License**) include their own directory-level license file (such as `LICENSE-GFDL`) and upstream attribution.

---

## AI Agent Use

This repository is developed and maintained with AI assistance:

- **Agent / Orchestrator**: Antigravity Orchestrator
- **Model**: Gemini 4 Neon
- **Environment**: VS Code

---

## Examples of Equation Semantics in LaTeX

Standard LaTeX encodes visual appearance rather than mathematical meaning: vertical bars (`|X|`, `|f(p)|`, `f|_U`), slashes (`A/B`, `X/Y`), braces (`{a, b}`, `{x : P(x)}`), and superscript stars (`V^*`, `\varphi^*`, `\mathbb{C}^*`) look identical on the page but mean completely different things.

With `\DocumentMetadata{tagging=on, pdfversion=2.0, pdfstandard=ua-2, tagging-setup={math/setup=mathml-SE}}`, `luamml` generates Presentation MathML for every equation. The macros in [`sty/mathpaper-math.sty`](sty/mathpaper-math.sty) and [`sty/mathpaper-alggeom.sty`](sty/mathpaper-alggeom.sty) attach MathML 4 `intent` and `arg` attributes directly onto the underlying noads so assistive technologies and downstream tools preserve exact mathematical semantics.

### 1. Disambiguating Visually Identical Notation

| Mathematical Meaning | LaTeX Macro | Generated `intent` |
| :--- | :--- | :--- |
| Underlying topological space | `\Top{X}` | `underlying-space($x)` |
| Absolute value | `\Abs{f(p)}` | `absolute-value($x)` |
| Function / sheaf restriction | `f\rest{U}` | `restricted-to($u)` |
| Quotient object | `\Quot{A}{B}` | `modulo:infix($a,$b)` |
| Relative / over-space object | `\Over{X}{Y}` | `over:infix($x,$y)` |
| Skewed numeric/inline fraction | `\sfrac{1}{2}` | Scaled `\Uskewed` fraction (`luaskewfrac`) |
| Enumerated set | `\Set{a_1, \dots, a_n}` | `set($x)` |
| Set-builder comprehension | `\SetBuilder{x \in X}{f(x) = 0}` | `set(such-that:infix($x,$p))` |
| Dual space / module | `\Dual{V}` | `dual($x)` ($V^*$ or $V^\vee$ via `notation=original\|modern`) |
| Pullback functor | `\Pullback{\varphi}` | `pullback($f)` |
| Nonzero complex numbers | `\Cstar` | `nonzero-complex-numbers` ($\mathbb{C}^*$ or $\mathbb{C}^\times$) |

```latex
% Visually similar vertical bars, slashes, and stars carry distinct MathML intent:
\Top{X}, \quad \Abs{f(p)}, \quad f\rest{U}, \quad
\Quot{A}{B}, \quad \Over{X}{Y}, \quad \sfrac{1}{2}, \quad
\Set{a_1, \dots, a_n}, \quad \SetBuilder{x \in X}{f(x) = 0}, \quad
\Dual{V}, \quad \Pullback{\varphi}, \quad \Cstar
```

### 2. Derivatives, Extensible Arrows, and Sheaf Theory

- **Partial derivatives** (`mathpaper-math.sty`):
  - `\pdiff{f}{x}` $\to$ `partial-derivative($f,$v)`
  - `\pdiff[2]{f}{x}` $\to$ `nth-partial-derivative($n,$f,$v)`
  - `\pdiff{}{x}` $\to$ `partial-derivative-operator($v)`
- **Tag-safe extensible arrows** (never use `\xrightarrow` or `\xleftarrow`, which trigger `tagpdf` `mathml:mo --> mathml:math` parent-child warnings):
  - `\overto{f}` $\to$ `maps-via($f)`
  - `\overto{\sim}` or `\longisoto` $\to$ `isomorphism-to`
  - `\overinto{i}` $\to$ `embeds-via($f)`
  - `\defeq` $\to$ `defined-as`
- **Algebraic & analytic geometry** (`mathpaper-alggeom.sty`, enabled with `alggeom=true`):
  - `\Cohom{k}{X}{\ShF}` $\to$ `cohomology-group($k,$x,$f)`
  - `\DirectIm{k}{\varphi}` $\to$ `higher-direct-image($k,$f)`
  - `\Pushforward{\varphi}` $\to$ `pushforward($f)`
  - `\RingHom{\varphi}` $\to$ `induced-sheaf-homomorphism($f)`
  - `\StrSh_{X}` $\to$ `structure-sheaf` (note the braces around `_{X}`)
  - `\Tensor[R]` $\to$ `tensor-product-over($r)` and `\FibreProd{Y}` $\to$ `fibre-product-over($y)`

```latex
\[
  0 \to \Pushforward{\varphi}\StrSh_{X}
    \overto{\RingHom{\varphi}} \StrSh_{Y}
    \overto{\sim} \DirectIm{0}{\varphi}\StrSh_{X},
  \qquad
  \Cohom{k}{X}{\ShF \Tensor[\StrSh_{X}] \Pullback{\varphi}\ShG},
  \qquad
  \pdiff[2]{f}{x} \defeq \pdiff{}{x}\!\left(\pdiff{f}{x}\right).
\]
```

### 3. Authoring Custom Semantic Macros

[`sty/mathpaper-math.sty`](sty/mathpaper-math.sty) exposes three tagging primitives:

- `\MmlIntent{<intent>}{<expr>}`: for unscripted single atoms or multi-noad `<mrow>` expressions.
- `\MmlIntentGroup{<intent>}{<expr>}`: required whenever `<expr>` is scripted (`_{...}`, `^{...}`), accented (`\widetilde`, `\overline`), a fraction, or a radical.
- `\MmlArg{<argname>}{<expr>}`: marks an argument slot referenced as `$<argname>` in the enclosing `intent`.

```latex
% Unscripted single atom:
\newcommand{\Complex}{\MmlIntent{complex-numbers}{\symbb{C}}}

% Accented expression (must use \MmlIntentGroup):
\newcommand{\Closure}[1]{%
  \MmlIntentGroup{topological-closure($x)}{\overline{\MmlArg{x}{#1}}}%
}

% Multi-argument expression:
\NewDocumentCommand{\HomSet}{m m m}{%
  \MmlIntent{hom-set($c,$a,$b)}{\operatorname{Hom}_{\MmlArg{c}{#1}}(\MmlArg{a}{#2}, \MmlArg{b}{#3})}%
}
```

> [!IMPORTANT]
> Under `luamml`, always brace macro subscripts and superscripts—write `X_{\Complex}` or `\StrSh_{X}`, never `X_\Complex`.

### 4. Accessible Commutative Diagrams

Avoid `tikzcd` and `matrix of math nodes` when math tagging is enabled. Instead, wrap explicit `tikzpicture` nodes inside `diagramdisplay` with a plain-text `alt={...}` description (which keeps `<Figure>` outside `<Formula>`), and optionally use `\AlignTarget` / `align on` from [`sty/tikzalignon.sty`](sty/tikzalignon.sty) to align nodes on subexpressions:

```latex
\begin{diagramdisplay}[1]
  \begin{tikzpicture}[
    mathdiagram,
    alt={Commutative square from A tensor_R B to C via f and g}
  ]
    \node[align on] (TL) at (0, 1.5) {\(A \AlignTarget{\Tensor[R]} B\)};
    \node           (TR) at (3, 1.5) {\(C\)};
    \node           (BL) at (0, 0)   {\(A'\)};
    \node           (BR) at (3, 0)   {\(C'\)};
    \draw[->] (TL) -- node[above] {\(f\)} (TR);
    \draw[->] (TL) -- node[left]  {\(u\)} (BL);
    \draw[->] (TR) -- node[right] {\(v\)} (BR);
    \draw[->] (BL) -- node[below] {\(g\)} (BR);
  \end{tikzpicture}
\end{diagramdisplay}
```

---

## Shared Style Suite (`sty/`)

| File(s) | Role |
| :--- | :--- |
| [`mathpaper.sty`](sty/mathpaper.sty) | Base package: options (`text`/`math`, `notation`, `termlinks`, `alggeom`, `diagrams`, `hyperref`, `typearea`, `biblatex`, `index`, `theorems`), `fontsetup` + New Computer Modern, language/actualtext spans, BibLaTeX `langid` spans, and unique equation destinations |
| [`mathpaper-math.sty`](sty/mathpaper-math.sty) | Semantic math macros, `\MmlIntent` / `\MmlIntentGroup` / `\MmlArg`, extensible tagged arrows, and PDF bookmark fallbacks |
| [`mathpaper-alggeom.sty`](sty/mathpaper-alggeom.sty) | Algebraic and analytic geometry sheaves, cohomology, pushforward/pullback, and invariants |
| [`mathpaper-terms.sty`](sty/mathpaper-terms.sty), [`mathpaper-terms.lua`](sty/mathpaper-terms.lua) | Lua-backed $\mathcal{O}(1)$ terminology and named-theorem tracking (`\term`, `\thm`) with per-scope link cooldowns and undefined-key checks |
| [`mathpaper-patches.sty`](sty/mathpaper-patches.sty) | Toggleable upstream workarounds for `latex-lab-testphase-tikz` `/BBox` (`tikz-bbox`) and `luamml` `mathflatten` (`luamml-flatten`) |
| [`luaskewfrac.sty`](sty/luaskewfrac.sty), [`luaskewfrac.lua`](sty/luaskewfrac.lua) | Scaled `\sfrac` via LuaTeX `\Uskewed` using mirror math families remapped after `luamml` |
| [`tikzalignon.sty`](sty/tikzalignon.sty), [`tikzalignon.lua`](sty/tikzalignon.lua) | Single-pass subexpression horizontal alignment (`\AlignTarget`, `align on`) for TikZ diagram nodes |
| [`sty/LICENSE`](sty/LICENSE) | CC0 1.0 Universal legal code for the shared `sty/` suite |

---

## Repository Layout, Requirements & Quick Start

### Layout
- `sty/` — CC0 shared LaTeX/Lua suite.
- `Documents/<Author><Year>-<AbbreviatedTitle>/` — Public-domain or openly licensed works and literal translations using 3-letter ISO 639-3 suffixes (`-eng`, `-fra`, `-deu`, `-jpn`, etc.).
- `Documents/StacksProject-<Section>/` — GNU FDL adaptations of Stacks Project chapters with directory-local `LICENSE-GFDL` and upstream attribution.

### Requirements
- **TeX Live 2026** (up to date) with **LuaLaTeX** (`LuaHBTeX`), `tagpdf`, `latex-lab`, `luamml`, `fontsetup` (New Computer Modern), and `biblatex` + `biber`.

### Minimal Document Preamble

```latex
\DocumentMetadata{
  language=en,
  tagging=on,
  pdfversion=2.0,
  pdfstandard=ua-2,
  tagging-setup={math/setup=mathml-SE}
}
\documentclass[10pt,oneside,leqno]{article}
\usepackage[alggeom=true,theorems=section]{mathpaper}

\begin{document}
...
\end{document}
```

Compile from a work directory (with a local `latexmkrc` adding `../sty//` to `TEXINPUTS` and `LUAINPUTS`, or with the `input@path` / `package.searchers` snippet in the local `.sty`) using `latexmk <MainFile>-eng.tex` or `lualatex <MainFile>-eng.tex`.
