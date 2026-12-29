# magistera

`magistera` is a Typst library that gives presentations, worksheets, exams, and sequence
overviews for school one consistent look and one consistent import. It builds on
[`assessio`](https://github.com/openpatch/typst-assessio) for task numbering, expectations,
rubrics, and grading, and on
[polylux](https://typst.app/universe/package/polylux)/[metropolis-polylux](https://typst.app/universe/package/metropolis-polylux)
for slide decks.

[`mathora`](https://github.com/openpatch/typst-mathora) (school maths) and
[`computo`](https://github.com/openpatch/typst-computo) (computer science diagrams) are separate,
optional sibling packages — `magistera` does not bundle them, import them yourself where needed.

## Importing the library

magistera is not on Typst Universe yet. Clone it and `assessio` and link both as local
packages (on Linux; see the
[Typst docs](https://github.com/typst/packages#local-packages) for other systems):

```sh
git clone https://github.com/openpatch/typst-assessio
git clone https://github.com/openpatch/typst-magistera
data="${XDG_DATA_HOME:-$HOME/.local/share}/typst/packages/local"
mkdir -p "$data/assessio" "$data/magistera"
ln -s "$PWD/typst-assessio" "$data/assessio/0.1.0"
ln -s "$PWD/typst-magistera" "$data/magistera/0.1.0"
```

```typ
#import "@local/magistera:0.1.0": *
```

## Your school

magistera contains no school. `schuldaten` describes yours once; the letterhead, the
document head and the exam header take it as `schule:`.

```typ
#let meine-schule = schuldaten(
  name: "Gesamtschule Musterstadt",
  stadt: "Musterstadt",
  traeger: "Stadt Musterstadt",
  strasse: "Musterstraße 1",
  ort: "12345 Musterstadt",
  telefon: "01234 567-0",
  logo: read("logo.svg", encoding: none),
  signet: read("logo.svg", encoding: none),
)
```

Only `name` is required; whatever is missing is left out of the document. Images are passed
as bytes, because a package cannot read files of your project. All fields are described in
`schule.typ`. To use the data in many documents, put it in a small local package that
re-exports magistera and presets the school:

```typ
#import "@local/magistera:0.1.0": *
#import "@local/magistera:0.1.0" as magistera
#let meine-schule = schuldaten(name: "Gesamtschule Musterstadt")
#let briefbogen = magistera.briefbogen.with(schule: meine-schule)
```

## Quick start

### Präsentation

```typ
#import "@local/magistera:0.1.0": *

#show: praesentation.with(
  titel: "Spieleentwicklung",
  untertitel: "Vom Prototyp zum fertigen Spiel",
  version: "Version 2.0",
)

#new-section[Grundlagen]

#slide[
  = Was ist ein Spiel?

  Ein Spiel besteht aus Regeln, Zielen und Feedback.
]
```

`praesentation` sets up the metropolis theme and, unless disabled with `agenda: false` or
`titel: none`, renders a title slide and an agenda slide from the section outline before the
rest of the deck. `slide`, `new-section`, and `focus` are re-exported from
polylux/metropolis-polylux.

Pass `a4-panel` to widen every page with an A4-proportioned area to the right of the
untouched 16:9 slide. The slides themselves are not modified — header, footer and body stay
within the original slide width. The A4 area is for live annotation during class.

`a4-panel` accepts `false` (no panel), `true` (blank), or a paper pattern string:

| Value | Pattern |
|---|---|
| `"grid"`, `"lineatur-22"` | 5 mm grid (kariert) |
| `"dots"`, `"lineatur-gr"` | 5 mm dot grid (Punkteraster) |
| `"lines"`, `"lineatur-21"` | 9 mm horizontal lines (liniert) |

```typ
#show: praesentation.with(
  titel: "Quadratwurzeln",
  a4-panel: "lineatur-22",
)
```

### Arbeitsblatt

```typ
#import "@local/magistera:0.1.0": *

#show: arbeitsblatt.with(fach: "Informatik", lerngruppe: "9", titel: "Spiele analysieren")

#task(1)[
  Beschreibe in eigenen Worten, wie das Spiel funktioniert.
]

#task(2)[
  #subtask("a")[Nenne zwei Elemente, die dir gefallen haben.]
  #subtask("b")[Nenne zwei Verbesserungsvorschläge.]
]
```

`task`/`subtask`/`elective-task`/`task-group`/`elective-group` are re-exported from
`assessio`, so worksheets and exams share the same "Aufgabe N" numbering. The grading/rubric
functions are available too if a worksheet should carry point values, but are not required.

### Klausur

```typ
#import "@local/magistera:0.1.0": *

#show: klausur.with(fach: "Mathematik", kurs: "Q2 GK", titel: "Klausur 3")

#task(1)[
  Löse die folgende quadratische Gleichung:
  $ x^2 - 5x + 6 = 0 $
  #show-points(task: 1)

  #expectation(points: 1)[Formt die Gleichung korrekt um oder faktorisiert sie.]
  #expectation(points: 1)[Gibt beide Lösungen korrekt an.]
]

#pagebreak()
#show-rubric()
#show-grade-table(scale: german-grade-points-scale)
#show-final-grade-signature()
```

For a school header — logo, school name and town on the left,
a course line and "Seite x von y" on the right, the name field below — pass `schule:`:

```typst
#show: klausur.with(
  schule: meine-schule,
  kurszeile: "Abitur 2028 Q1.1",
)
```

Each exam part starts with `pruefungsteil` (title, course line, separator, part with
working time, optional grey hint box) and ends with `hilfsmittel` (permitted aids at the
bottom of the page):

```typst
#pruefungsteil(titel: [1\. Klausur], kurs: [Mathematik Q1, Grundkurs],
  [Prüfungsteil B – mit Hilfsmitteln], zeit: [min. 70 Minuten],
  hinweis: [Notieren Sie bei jeder Teilaufgabe Ihren Ansatz.])
…
#hilfsmittel[CAS TI-Nspire CX II-T][Zeichengeräte][Formelsammlung]
```

For a separate Modelllösung, write the results as `#solution[...]` inside the tasks and
add a small file next to the exam. It lays the exam out invisibly and prints only the
solutions (`show-solution`), with the school header but without name field:

```typst
#import "@local/magistera:0.1.0": *
#nur-modellloesung(titel: [Modelllösung – 1. Klausur], intro: [Alternativen zählen.])
#include "KQ1_2026_HT_Thema.typ"
```

Content that is no task — e.g. the model conversation of an oral exam — goes into
`#modellloesung-anhang[...]`: it stays in the exam and is repeated after the solutions.
The exam must not contain a plain `#set page(...)`, because it is laid out inside a box for
the Modelllösung. Pass own page settings to `klausur.with(seite: (margin: …, header: …))`,
and change them mid-document with `#show: seiteneinstellung(header: none)`.

`klausur` sets German as the active language and re-exports the complete `assessio` task,
expectation, rubric, and grading API — including `german-grade-scale` and
`german-grade-points-scale` (NRW grade scales) — so a single import is enough. It also renders
decimal numbers in math mode with a German decimal comma (`0.5` → `0,5`).

### Unterrichtsreihe

```typ
#import "@local/magistera:0.1.0": *

#show: reihenplanung.with(fach: "Informatik", lerngruppe: "9", titel: "Künstliche Intelligenz")

#reihentabelle(
  stunde(
    datum: "08.05",
    art: "ES",
    inhalt: [Einführung in Künstliche Intelligenz im Alltag],
    material: [Arbeitsblatt 1],
    kompetenz: [KOMP-INF-SEK1-SYS-02],
  ),
  stunde(
    datum: "15.05",
    art: "DS",
    inhalt: [Einführung von neuronalen Netzen],
    material: [Teachable Machine],
    kompetenz: [KOMP-INF-SEK1-IMG-02],
  ),
)
```

`reihenplanung` sets up a landscape A4 page with German text defaults and an optional title
block (Titel, Fach, Lerngruppe). `stunde(...)` builds one row (Datum, Einzel-/Doppelstunde,
Inhalt, Material, Kompetenz-Verweis — the latter free-form, e.g. a `KOMP-...` id from a
curriculum knowledge base); `reihentabelle(...)` renders the rows as a table whose header
repeats on every page it spans.

### Briefbogen

```typ
#import "@local/magistera:0.1.0": *

#show: briefbogen.with(
  schule: meine-schule,
  empfaenger: [
    Frau \
    Erika Musterfrau \
    Musterstraße 12 \
    12345 Musterstadt
  ],
  az: "GM/2026-123",
  email: "info@schule.example",
  betreff: [Elternsprechtag am 12. November 2026],
  anrede: [Sehr geehrte Frau Musterfrau,],
  unterschrift: [
    Kim Beispiel \
    Lehrkraft für Mathematik und Informatik
  ],
  anlagen: ([Terminübersicht], [Anfahrtsskizze]),
)

am Donnerstag, dem 12. November 2026, findet der Elternsprechtag statt.
```

`briefbogen` sets a letter according to **DIN 5008:2020**, with signet and wordmark at the top
and the contact details of the school in a margin column. The body follows the standard's zones — address field, subject line at 97.4 mm,
one blank line between paragraphs, three blank lines for the signature, fold and punch marks.
Form A is the default (`form: "b"` moves the address field to 45 mm). `datum` carries today's
date unless given; leaving `datum`, `az` or `email` at `none` drops their label from the
margin column as well. Continuation pages are numbered and carry no letterhead.

Without `empfaenger` the address field is dropped entirely — return address and `vermerk`
included, since both belong to the window envelope — and subject and body move up from
97.4 mm to 35 mm, just below the letterhead. That saves about twelve lines on notices that
are handed out rather than posted. Use `betreff-oben: 60mm` to set the height yourself.

### Dokument

```typ
#import "@local/magistera:0.1.0": *

#show: dokument.with(schule: meine-schule, titel: [Hinweise zur Nutzung der Fachräume])

Die Fachräume werden nur in Begleitung einer Lehrkraft betreten.
```

`dokument` carries only the head of the letterhead — the signet and the wordmark
— and none of the letter form: no margin
column, no address field, no fold marks. The head comes from
`briefbogen.typ`, so both heads stay in sync; the body keeps the same 14 pt baseline grid but
runs the full 160 mm, since no margin column takes up the right edge. The text starts at
35 mm, just below the signet; `oben: 45mm` sets the height yourself. Continuation pages are
numbered (`seitenzahlen: false` turns that off) and carry no head. Use it for what is handed
out rather than posted: notices, handouts, minutes, forms.

## Design

- `common.typ` — `kopfzeile` (name field + subject/course label) and `fusszeile` (free-form
  footer) used by `arbeitsblatt` and `klausur`; `dezimalkomma` (the decimal-comma show rule)
  used by `klausur`.
- `arbeitsblatt.typ`, `klausur.typ`, `praesentation.typ`, `reihenplanung.typ`,
  `briefbogen.typ`, `dokument.typ` — the six document templates. `praesentation.typ`
  also accepts `a4-panel` to add a blank or patterned A4-proportioned area next to the slides.
  `dokument.typ` builds on `briefbogen.typ`, reusing its head and measurements.
- `schule.typ` — `schuldaten`, the school as data.
- `lib.typ` — re-exports everything above. `briefbogen.typ` is re-exported selectively
  (`briefbogen`) and `dokument.typ` as `dokument`, because their layout
  helpers carry generic names.

See `examples/` for complete, compilable documents for all six templates.
