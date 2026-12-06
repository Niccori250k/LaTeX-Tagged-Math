# Riemann (1867/1868): *Ueber die Hypothesen, welche der Geometrie zu Grunde liegen*

Semantically tagged, PDF/UA-2 compliant LuaLaTeX edition of Bernhard Riemann's 1854 Habilitation lecture, posthumously edited by Richard Dedekind:

> Bernhard Riemann: *Ueber die Hypothesen, welche der Geometrie zu Grunde liegen.* Aus dem Nachlass des Verfassers mitgetheilt durch R. Dedekind. In: *Abhandlungen der Königlichen Gesellschaft der Wissenschaften zu Göttingen*, Band 13 (1867/1868), S. 133–152.

## Provenance & Attribution

- **Source text & facsimiles**: Deutsches Textarchiv (DTA), Berlin-Brandenburgische Akademie der Wissenschaften (BBAW), DTAID `16174`, shelfmark `BBAW, Z 2038 (13.1867)` — <https://www.deutschestextarchiv.de/riemann_hypothesen_1867>.
- **Original work**: Public Domain (1854 / 1868).

## Licensing

- **LaTeX transcription & literal English translation** ([`Riemann1867-Hypothesen-deu.tex`](Riemann1867-Hypothesen-deu.tex), [`sections-deu/`](sections-deu/), [`Riemann1867-Hypothesen-eng.tex`](Riemann1867-Hypothesen-eng.tex), and [`sections-eng/`](sections-eng/)): Distributed under **CC BY-SA 4.0** (matching the Deutsches Textarchiv source license; see [`LICENSE-CC-BY-SA-4.0`](LICENSE-CC-BY-SA-4.0)).
- **Original style & build configuration** ([`riemann1867.sty`](riemann1867.sty) and [`latexmkrc`](latexmkrc)): Dedicated to the public domain under **CC0 1.0** (see [`../../LICENSE`](../../LICENSE)).

## Editorial & Accessibility Notes

1. **Historical orthography**: The German edition preserves the 1868 Göttingen spelling verbatim (`Theil`, `Massverhältnisse`, `giebt`, `nothwendig`, `willkührlich`, `in’s`, `Galliläi`, etc.). One obvious 1868 compositor transposition typo on p. 135 (`Ergeuzung`) has been corrected to `Erzeugung`. In the literal English translation, the historical German spelling `Galliläi` is normalized to `Galileo`.
2. **Literal English translation**: [`Riemann1867-Hypothesen-eng.tex`](Riemann1867-Hypothesen-eng.tex) translates the 1868 Göttingen edition sentence-by-sentence and clause-by-clause while preserving the layout, section/subsection structure, footnotes, *Sperrsatz*, MathML `intent` macros, and Overview (`”` ditto marks).
3. **Accessible *Sperrsatz***: Emphasis set in letterspaced type in the 1868 print (`<hi rendition="#g">`) is reproduced via font tracking (`microtype` `\textls`) with **zero space characters** between letters, preserving clean word extraction and screen-reader output.
4. **MathML 4 `intent` & PDF/UA-2**: Uses `luamml` (`math/setup=mathml-SE`) with semantic macros (`\Diff`, `\DiffSq`, `\InitDiff`, `\Sum`, `\Const`, `\Vinculum`, `\CoordTuple`) and `latex-lab` socket-based headings, footnotes, and alternating running heads.

## Building

```sh
latexmk Riemann1867-Hypothesen-deu.tex
latexmk Riemann1867-Hypothesen-eng.tex
```

Naive `lualatex Riemann1867-Hypothesen-deu.tex` or `lualatex Riemann1867-Hypothesen-eng.tex` also works directly via automatic `../../sty/` discovery in [`riemann1867.sty`](riemann1867.sty).
