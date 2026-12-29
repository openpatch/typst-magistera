#import "../lib.typ": *

#show: reihenplanung.with(
  fach: "Informatik",
  lerngruppe: "9",
  titel: "Künstliche Intelligenz",
)

#reihentabelle(
  stunde(
    datum: "08.05",
    art: "ES",
    inhalt: [Einführung in Künstliche Intelligenz im Alltag und Erarbeitung von
      Entscheidungsbäumen als erste Methode des überwachten Lernens von KI],
    material: [Arbeitsblatt 1],
    kompetenz: [KOMP-INF-SEK1-SYS-02],
  ),
  stunde(
    datum: "11.05",
    art: "ES",
    inhalt: [Einübung des Erstellens von Entscheidungsbäumen zu selbstgewählten
      Kontexten],
    material: [Arbeitsblatt 2],
    kompetenz: [KOMP-INF-SEK1-IUD-03],
  ),
  stunde(
    datum: "15.05",
    art: "DS",
    inhalt: [Einführung von neuronalen Netzen als weitere Methode des überwachten
      Lernens; Erkundung des Trainierens von neuronalen Netzen zur Klassifizierung
      von Spam],
    material: [Teachable Machine],
    kompetenz: [KOMP-INF-SEK1-IMG-02],
  ),
)
