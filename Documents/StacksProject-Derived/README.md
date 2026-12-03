# Stacks Project: *Derived Categories*

Semantically tagged, PDF/UA-2 compliant LuaLaTeX showcase edition of the *Derived Categories* chapter from the Stacks Project.

## Upstream Attribution & Provenance

- **Work**: *The Stacks Project*, Chapter *Derived Categories* (`derived.tex`, Tag [`014I`](https://stacks.math.columbia.edu/tag/014I))
- **Author**: The Stacks Project Authors
- **Upstream repository**: <https://github.com/stacks/stacks-project>
- **`derived.tex` blob commit hash**: `c4fe5c4a3db63dab0f8c7b65f828662ef952ab2a`
- **Upstream repository commit hash**: `a04446e57ec1fbc252a871afcec7752fb2807b14`

## Licensing

- **Adapted chapter text** ([`StacksProject-Derived-eng.tex`](StacksProject-Derived-eng.tex), [`sections-eng/`](sections-eng/), and [`stacksderived.bib`](stacksderived.bib)): Distributed under the **GNU Free Documentation License, Version 1.2** (matching upstream `COPYING`; see [`LICENSE-GFDL`](LICENSE-GFDL)).
- **Original style & build configuration** ([`stacksderived.sty`](stacksderived.sty) and [`latexmkrc`](latexmkrc)): Dedicated to the public domain under **CC0 1.0 Universal** (see [`../../LICENSE`](../../LICENSE)).

## Tagging & Accessibility Enhancements

- **PDF/UA-2 + MathML 4 (`mathml-SE`)**: Built with LuaLaTeX, `tagpdf`, `latex-lab`, and `luamml` via [`../../sty/mathpaper.sty`](../../sty/mathpaper.sty).
- **Accessible commutative diagrams**: All 123 `\xymatrix` diagrams are converted either to native inline/display MathML sequences (for 1-row exact sequences) or to explicitly positioned `tikzpicture[mathdiagram, alt={...}]` diagrams inside `diagramdisplay` (keeping `<Figure>` out of `<Formula>`).
- **Clickable Stacks tags & cross-references**: Every labeled theorem-like environment displays its clickable Stacks tag (`https://stacks.math.columbia.edu/tag/<TAG>`), internal `\ref`s render as full-text local hyperlinks (`Lemma 4.1`, `Section 3`, `(3.1)`), and all 84 external Stacks Project cross-references link directly to `https://stacks.math.columbia.edu/tag/<TAG>`.
- **Semantic MathML `intent` & terminology links**: Category-theoretic, homological, and derived notation uses semantic macros (`\Cat`, `\OppCat`, `\Cplx`, `\DblCplx`, `\SliceCplx`, `\Shift`, `\DirectSum`, `\BigDirectSum`, `\Prod`, `\CompOp`, `\Iso`, `\HomotCat`, `\DerCat`, `\DerCatSub`, `\FiltDerCat`, `\RDer`, `\LDer`, `\TruncLe`/`\TruncGe`, `\StupidLe`/`\StupidGe`, `\OrthLeft`/`\OrthRight`, `\Fil`, `\gr`, `\Tot`, `\Ac`, `\Qis`, `\Cone`, `\Comp`, etc.) alongside `\colon` for maps and `\term` semantic definition links (`termlinks=norm`).

## Building

```sh
latexmk StacksProject-Derived-eng.tex
```

Naive `lualatex StacksProject-Derived-eng.tex` also works directly via automatic `../../sty/` discovery in [`stacksderived.sty`](stacksderived.sty) (after a `biber StacksProject-Derived-eng` pass for the bibliography).
