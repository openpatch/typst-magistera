#import "../lib.typ": *

#show: klausur.with(fach: "Mathematik", kurs: "Q2 GK", titel: "Klausur 3")

Zugelassene Hilfsmittel sind ein grafikfähiger Taschenrechner sowie ein
Wörterbuch zur deutschen Rechtschreibung.

#task(1)[
  Löse die folgende quadratische Gleichung:
  $ x^2 - 5x + 6 = 0 $
  #show-points(task: 1)

  #expectation(points: 1)[Formt die Gleichung korrekt um oder faktorisiert sie.]
  #expectation(points: 1)[Gibt beide Lösungen korrekt an.]
]

#task(2)[
  Gegeben ist die Funktion $f(x) = 0.5 x^3 - 2x$.

  #subtask("a")[
    Berechne $f(2)$.
    #show-points(part: "a")
    #expectation(points: 1)[Setzt den Wert korrekt ein.]
    #expectation(points: 1)[Gibt das korrekte Ergebnis an.]
  ]

  #subtask("b")[
    Bestimme die Nullstellen von $f$.
    #show-points(part: "b")
    #expectation(points: 2)[Klammert $x$ korrekt aus und löst die verbleibende Gleichung.]
  ]

  #show-points(task: 2)
]

#additional-expectation(points: 1)[Arbeitet sauber und stellt den Lösungsweg nachvollziehbar dar.]

#pagebreak()

#show-rubric()
#show-grade-table(scale: german-grade-points-scale)
#show-final-grade-signature()
