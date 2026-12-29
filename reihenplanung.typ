// reihenplanung.typ - teaching-sequence overview template

// Sets up a sequence-overview document: landscape A4, German text
// defaults, and an optional title block (Titel, Fach, Lerngruppe).
//
// - fach: subject shown under the title, e.g. "Informatik"
// - lerngruppe: class/grade shown next to fach, e.g. "9"
// - titel: optional heading rendered above the sequence table
#let reihenplanung(
  fach: none,
  lerngruppe: none,
  titel: none,
  body,
) = {
  set page(
    paper: "a4",
    flipped: true,
    margin: (left: 1.6cm, right: 1.6cm, top: 1.6cm, bottom: 2cm),
    numbering: "1",
  )

  set text(
    font: "New Computer Modern",
    size: 11pt,
    lang: "de",
  )

  set par(justify: true)

  let unterzeile = (fach, lerngruppe).filter(part => part != none)

  if titel != none {
    text(size: 16pt, weight: "bold")[#titel]
  }
  if unterzeile.len() > 0 {
    if titel != none { linebreak() }
    text(size: 11pt, style: "italic")[#unterzeile.join(" · ")]
  }
  if titel != none or unterzeile.len() > 0 {
    v(1em)
  }

  body
}

// Builds one row of a sequence overview for use with `reihentabelle`.
//
// - datum: date (or date range) of the lesson
// - art: "Einzelstunde"/"Doppelstunde" (or a short form such as "ES"/"DS")
// - inhalt: the lesson's content/topic
// - material: material used, e.g. a worksheet or link
// - kompetenz: reference to the addressed competency/competencies, e.g. a
//   `KOMP-...` id from a curriculum knowledge base
#let stunde(datum: none, art: none, inhalt: none, material: none, kompetenz: none) = (
  datum: datum,
  art: art,
  inhalt: inhalt,
  material: material,
  kompetenz: kompetenz,
)

// Renders a sequence overview table from `stunde(...)` rows: Datum, Std.
// (Einzel-/Doppelstunde), Inhalt, Material, Kompetenz. The header repeats
// on every page the table spans.
#let reihentabelle(..stunden) = {
  table(
    columns: (auto, auto, 1fr, 1fr, 1fr),
    align: (center, center, left, left, left),
    stroke: 0.5pt,
    inset: 6pt,
    table.header(
      repeat: true,
      [*Datum*], [*Std.*], [*Inhalt*], [*Material*], [*Kompetenz*],
    ),
    ..stunden.pos().map(s => (
      if s.datum != none { s.datum } else { [] },
      if s.art != none { s.art } else { [] },
      if s.inhalt != none { s.inhalt } else { [] },
      if s.material != none { s.material } else { [] },
      if s.kompetenz != none { s.kompetenz } else { [] },
    )).flatten(),
  )
}
