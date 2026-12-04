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

- **PDF/UA-2 + MathML 4 (`mathml-SE`)**: Built with LuaLaTeX, `tagpdf`, `latex-lab`, and `luamml` via [`../../sty/mathpaper.sty`](../../sty/mathpaper.sty), using `\( ... \)` for all inline math (verified with [`../../scripts/convert_inline_math.py`](../../scripts/convert_inline_math.py)).
- **Clickable Stacks tags, cross-references & back-linked items**: Every labeled theorem-like environment displays its clickable Stacks tag (`https://stacks.math.columbia.edu/tag/<TAG>`), all 376 `\item`s carry unique keys (`\label` / `\StacksAnchor`) with back-linked prose references (`\RefItem` for axioms `TR1`–`TR4`, `MS5`–`MS6`, and statement parts), internal `\ref`s render as full-text local hyperlinks (`Lemma 4.1`, `Section 3`, `(3.1)`), and all external Stacks Project references link to `https://stacks.math.columbia.edu/tag/<TAG>` via `\StacksExtCite{<tag>}[<Chapter>]{<Kind>}` / `\StacksExtParen` (rendered with slashed-zero monospace tags).
- **Context-sensitive semantic MathML `intent` & terminology links**: Categories (`\Cat{D'}` with scripts kept inside), object sets (`\ObjSet{P}`), distinguished-triangle classes (`\TriSet{T}`), ringed-space sheaves (`\RingSheaf[X]`), named categories (`\AbCat`, `\ModCat`, `\PModCat` in [`stacksderived.sty`](stacksderived.sty)), object shifts (`\Shift{Y}{-1}`), homology/cohomology (`\Homology`, `\Cohomology`), inverses vs localizations (`\Inv`, `\LocCat`), quotients vs quotient/slice categories (`\Quot`, `\QuotCat`, `\SliceCat`, `\CosliceCat`), sets/families/systems (`\Set`, `\SetBuilder` with `set-sep=mid`, `\SetDesc`, `\Family`, `\SysFamily`), intervals & shift ranges (`\Abs`, `\ClosedInt`, `\ShiftRange`), derived functors/limits (`\RDer`, `\LDer`, `\LDer*`, `\Rlim[1]`), long display-math arrows, section-scoped `\term` cooldowns (`termscope=section`), and semantic text wrappers (`\strong`, `\term` with `termlinks=norm`) replace raw formatting macros throughout.

```sh
latexmk StacksProject-Derived-eng.tex
```

Naive `lualatex StacksProject-Derived-eng.tex` also works directly via automatic `../../sty/` discovery in [`stacksderived.sty`](stacksderived.sty) (after a `biber StacksProject-Derived-eng` pass for the bibliography).
