// arbeitsblatt.typ - worksheet template built on top of @local/assessio

#import "@local/assessio:0.1.0": set-language, task, elective-task, subtask,
  task-group, elective-group
#import "common.typ": kopfzeile, fusszeile, dezimalkomma

// Sets up a worksheet document: A4 page with a name field in the header, an
// optional date/version footer, and German text defaults. Task numbering
// (`task`/`subtask`/...) is re-exported from `assessio` so worksheets and
// exams share the same "Aufgabe N" look, without requiring the grading /
// rubric functions.
//
// - fach: subject shown in the header, e.g. "Informatik"
// - lerngruppe: class/grade shown next to fach, e.g. "9"
// - titel: optional heading rendered above the worksheet content
// - datum: optional text shown in the footer (e.g. a date or version string)
// - namensfeld: whether to show the "Name: ___" field in the header
#let arbeitsblatt(
  fach: none,
  lerngruppe: none,
  titel: none,
  datum: none,
  namensfeld: true,
  body,
) = {
  set-language(lang: "de")

  set page(
    paper: "a4",
    margin: (left: 2cm, right: 2cm, top: 2.5cm, bottom: 2.5cm),
    numbering: "1",
    header: kopfzeile(fach: fach, kurs: lerngruppe, namensfeld: namensfeld),
    footer: fusszeile(links: datum),
  )

  set text(
    font: "New Computer Modern",
    size: 11pt,
    lang: "de",
  )

  set par(justify: true)

  show: dezimalkomma

  if titel != none {
    text(size: 16pt, weight: "bold")[#titel]
    v(1em)
  }

  body
}
