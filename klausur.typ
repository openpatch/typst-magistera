// klausur.typ - exam template built on top of @local/assessio

#import "@local/assessio:0.1.0": *
#import "common.typ": kopfzeile, dezimalkomma
#import "schule.typ" as _schule

// School header: the logo, if there is one, stands left of school name and town in its own column; the right column carries a course
// line (e.g. "Abitur 2028 Q1.1 (Ba / Bz)") and "Seite x von y"; the name
// field sits directly below the town, indented under the school name.
//
// - schule: school data from `schuldaten`; uses `name`, `stadt` and `logo`
// - kurszeile: bold text in the top right corner
// - namensfeld: whether to show the "Name: ___" field
// - klausur-ende: whether `klausur-ende()` limits "Seite x von y"; off for a
//   document that is not the exam itself (e.g. the Modelllösung)
#let schulkopf(schule: none, kurszeile: none, namensfeld: true, klausur-ende: true) = context {
  _schule.pruefe-schule(schule, "schulkopf")
  set text(font: ("Arial", "Liberation Sans"), size: 12pt)
  set par(justify: false)
  let seite = counter(page).get().first()
  // "Seite x von y" counts the exam on its own: `klausur-ende()` marks its last
  // page, and the pages after it (Erwartungshorizont) are counted again from 1.
  let ende = if klausur-ende { query(<magistera-klausur-ende>) } else { () }
  let letzte = counter(page).final().first()
  let gesamt = if ende.len() > 0 {
    counter(page).at(ende.first().location()).first()
  } else { letzte }
  let seitenangabe = if seite <= gesamt [Seite #seite von #gesamt] else [
    Seite #(seite - gesamt) von #(letzte - gesamt)
  ]
  let mit-logo = schule.logo != none
  grid(
    columns: (if mit-logo { 2.6cm } else { 0pt }, 1fr, auto),
    align: (left + top, left + top, right + top),
    row-gutter: 0.65em,
    // The logo has its own column left of the school name and reaches below
    // the text lines. It spans the name-field row too and
    // reserves its height, so the header never runs into the page content
    // (also without the name field).
    grid.cell(
      rowspan: if namensfeld { 2 } else { 1 },
      box(height: 2.15cm, if mit-logo {
        place(dx: -0.3cm, dy: -0.15cm, _schule.bild(schule.logo, height: 2.3cm))
      }),
    ),
    text(weight: "bold", (schule.name, schule.stadt).filter(z => z != none).join(linebreak())),
    [
      #if kurszeile != none [#text(weight: "bold", kurszeile) \ ]
      #seitenangabe
    ],
    // Name field directly below the town, indented under the school name; it
    // spans both text columns so the line does not wrap.
    ..if namensfeld {
      (
        grid.cell(colspan: 2)[#if mit-logo { h(2.6cm) }Name: #box(width: 5.5cm, stroke: (bottom: 0.5pt))[#h(1fr)]],
      )
    },
  )
}

// Marks the last page of the exam for "Seite x von y" in `schulkopf`; the pages
// after it are counted again from 1. Put it
// right before the `#pagebreak()` that starts the Erwartungshorizont.
#let klausur-ende() = [#metadata(none) <magistera-klausur-ende>]

// Kopf eines Prüfungsteils: Titel, Fach und
// Kurs kursiv, Trennlinie, Prüfungsteil mit Bearbeitungszeit; optional ein grauer
// Hinweiskasten darunter.
//
//   #pruefungsteil(titel: [1. Klausur am 02.10.2026], kurs: [Mathematik Q1, Grundkurs],
//     [Prüfungsteil A – ohne Hilfsmittel], zeit: [max. 20 Minuten])
//
// - teil: Prüfungsteil, z. B. [Prüfungsteil B – mit Hilfsmitteln]
// - titel / kurs: die beiden Zeilen über der Trennlinie (none lässt sie weg)
// - zeit: Bearbeitungszeit, erscheint in Klammern hinter dem Teil
// - hinweis: Inhalt des grauen Kastens, z. B. „Notieren Sie Ihren Ansatz …“
#let pruefungsteil(teil, titel: none, kurs: none, zeit: none, hinweis: none) = {
  {
    set text(font: ("Calibri", "Liberation Sans"))
    set par(justify: false)
    if titel != none or kurs != none {
      align(center)[
        #if titel != none { text(size: 15pt, weight: "bold", titel) }
        #if titel != none and kurs != none { v(0.1em) }
        #if kurs != none { text(size: 14pt, style: "italic", kurs) }
      ]
      line(length: 100%, stroke: 0.5pt + luma(40%))
    }
    align(center, text(size: 14pt, weight: "bold")[
      #teil#if zeit != none [ (Bearbeitungszeit: #zeit)]
    ])
  }
  v(0.6em)
  if hinweis != none {
    block(fill: luma(95%), inset: 8pt, radius: 3pt, width: 100%, hinweis)
  }
}

// Liste der zugelassenen Hilfsmittel, unten auf der Seite des Prüfungsteils.
//
//   #hilfsmittel[CAS TI-Nspire CX II-T][Zeichengeräte][Formelsammlung]
#let hilfsmittel(..liste) = {
  v(1fr)
  text(weight: "bold")[Zugelassene Hilfsmittel:]
  list(..liste.pos())
}

#let _modellloesung = state("magistera-modellloesung", none)

// Turns the next included exam into its Modelllösung: the exam is laid out
// invisibly (so tasks, expectations and `solution`s are collected) and only
// `show-solution` is printed, with the exam's header but without name field.
// Use it in a separate file next to the exam:
//
//   #import "@local/magistera:0.1.0": *
//   #nur-modellloesung(titel: [Modelllösung – 1. Klausur])
//   #include "K…_HT_Thema.typ"
//
// - titel: heading; auto is "Modelllösung", none omits it
// - intro: optional content below the heading
#let nur-modellloesung(titel: auto, intro: none) = _modellloesung.update((titel: titel, intro: intro))

// Changes the page settings from here on, inside an exam document:
//
//   #show: seiteneinstellung(header: none)
//
// A plain `#set page(...)` in the exam would break the separate Modelllösung
// (the exam is laid out inside a box there); this rule is skipped there.
#let seiteneinstellung(..einstellungen) = rest => context {
  if _modellloesung.get() != none { rest } else {
    set page(..einstellungen)
    rest
  }
}

#let _anhang = state("magistera-modellloesung-anhang", ())

// Content that stays where it is in the exam document and is repeated in the
// Modelllösung after the collected solutions — e.g. the model conversation of
// an oral exam (MPA), which is no task with subtasks.
//
//   #modellloesung-anhang[
//     = Modellhafter Verlauf des Gesprächs im 2. Prüfungsteil
//     …
//   ]
#let modellloesung-anhang(body) = {
  _anhang.update(liste => liste + (body,))
  body
}

// Sets up an exam document: A4 page with a name field in the header,
// German text defaults, and the decimal-comma math notation. The task,
// expectation, rubric, and grading API is re-exported from `assessio` so a
// single import of `magistera` is enough.
//
// - fach: subject shown in the header, e.g. "Mathematik"
// - kurs: course/class shown next to fach, e.g. "Q2 GK"
// - titel: optional heading rendered above the exam content
// - namensfeld: whether to show the "Name: ___" field in the header
// - schule: school data from `schuldaten`; switches to the school header
//   `schulkopf` with logo and "Seite x von y" instead of `kopfzeile`
// - kurszeile: top-right line of the school header, e.g. "Abitur 2028 Q1.1"
// - seite: extra `page` settings (dictionary) that override the defaults,
//   e.g. `(margin: 1.8cm, header: [...])`. Use this instead of a later
//   `#set page(...)`, which breaks the separate Modelllösung (the exam is laid
//   out inside a box there, and `set page` is not allowed in containers).
//   In the Modelllösung the header and footer stay the template's own.
#let klausur(
  fach: none,
  kurs: none,
  titel: none,
  namensfeld: true,
  schule: none,
  kurszeile: none,
  seite: (:),
  body,
) = context {
  // In a Modelllösung (see `nur-modellloesung`) the exam itself is hidden.
  let modellloesung = _modellloesung.get()
  let namensfeld = namensfeld and modellloesung == none

  set-language(lang: "de")

  set page(
    paper: "a4",
    margin: if schule == none {
      (left: 2cm, right: 2cm, top: 2.5cm, bottom: 2.5cm)
    } else {
      (left: 2cm, right: 2cm, top: 4.8cm, bottom: 2cm)
    },
    numbering: if schule == none { "1" } else { none },
    header-ascent: if schule == none { 30% } else { 0.9cm },
    header: if schule == none {
      kopfzeile(fach: fach, kurs: kurs, namensfeld: namensfeld)
    } else {
      schulkopf(schule: schule, kurszeile: kurszeile, namensfeld: namensfeld, klausur-ende: modellloesung == none)
    },
    ..if modellloesung == none { seite } else {
      seite.pairs().filter(((k, _)) => k not in ("header", "footer")).to-dict()
    },
  )

  set text(
    font: "New Computer Modern",
    size: 12pt,
    lang: "de",
  )

  set par(justify: true)

  show: dezimalkomma

  if modellloesung != none {
    // Lay the exam out without showing it: the states fill, nothing is printed.
    box(height: 0pt, clip: true, hide({
      show pagebreak: none
      body
    }))
    show-solution(title: modellloesung.titel, intro: modellloesung.intro)
    context for anhang in _anhang.final() {
      v(1em)
      anhang
    }
  } else {
    if titel != none {
      text(size: 14pt, weight: "bold")[#titel]
      v(1em)
    }
    body
  }
}
