#import "../lib.typ": *
#import "schule.typ": musterschule

#show: klausur.with(schule: musterschule, kurszeile: "Abitur 2028 Q1.1")

#pruefungsteil(
  titel: [1\. Klausur],
  kurs: [Mathematik Q1, Grundkurs],
  [Prüfungsteil A – ohne Hilfsmittel],
  zeit: [max. 20 Minuten],
)

#task(1)[
  Bestimmen Sie die Nullstellen von $f(x) = x^2 - 5x + 6$.
  #show-points(task: 1)
  #expectation(points: 2)[Gibt beide Nullstellen an.]
]

#hilfsmittel[Zeichengeräte]
