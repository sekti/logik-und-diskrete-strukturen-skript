// catalan.typ
// Bilder für den Abschnitt über Catalanzahlen: Binärbäume und Dyck-Pfade.

#import "@preview/cetz:0.4.2": canvas, draw

#let catalanRot = rgb("#cc0000")
#let catalanBlau = rgb("#0050b0")

// Ein Binärbaum ist none (der leere Baum ∅) oder ein Paar (L, R) von Binärbäumen.
// Die Knoten werden in symmetrischer Reihenfolge (links, Wurzel, rechts) von
// links nach rechts nebeneinandergesetzt, die Tiefe bestimmt die Höhe.
// Ergebnis: Knoten (x, y, art), Kanten und die nächste freie x-Position.
#let _baumlayout(t, x, d) = {
  if t == none {
    (knoten: ((x, -d, "leer"),), kanten: (), naechstes: x + 1, wurzel: x)
  } else {
    let l = _baumlayout(t.at(0), x, d + 1)
    let wx = l.naechstes
    let r = _baumlayout(t.at(1), wx + 1, d + 1)
    (
      knoten: l.knoten + r.knoten + ((wx, -d, "innen"),),
      kanten: l.kanten + r.kanten + (((wx, -d), (l.wurzel, -d - 1)), ((wx, -d), (r.wurzel, -d - 1))),
      naechstes: r.naechstes,
      wurzel: wx,
    )
  }
}

// Zeichnet einen Binärbaum: innere Knoten als schwarze Kreise, leere Bäume (∅)
// als kleine Quadrate. sx und sy sind horizontaler bzw. vertikaler Abstand.
#let binbaumbild(t, sx: 0.6, sy: 1.0) = canvas(length: 1em, {
  import draw: *
  let lay = _baumlayout(t, 0, 0)
  let p((x, y)) = (x * sx, y * sy)
  for (a, b) in lay.kanten {
    line(p(a), p(b), stroke: (paint: luma(30%), thickness: 0.7pt))
  }
  for (x, y, art) in lay.knoten {
    if art == "innen" {
      circle(p((x, y)), radius: 0.17, fill: black, stroke: none)
    } else {
      let (px, py) = p((x, y))
      rect((px - 0.13, py - 0.13), (px + 0.13, py + 0.13), fill: white,
        stroke: (paint: black, thickness: 0.6pt))
    }
  }
})

// Zeichnet ein Wort über {↑, ↓} als Gitterweg; "(" und ")" sind ebenfalls
// erlaubt und stehen für ↑ bzw. ↓. Jeder Schritt geht um 1 nach rechts.
//   farben:     Liste von (von, bis, farbe): die Schritte von, …, bis-1
//               (ab 0 gezählt) werden in dieser Farbe gezeichnet.
//   gespiegelt: Index j: Die Schritte ab j werden zusätzlich an der Höhe nach
//               j Schritten gespiegelt (in Rot) gezeichnet.
//   linie:      Höhe einer gestrichelten Hilfslinie.
//   von, bis:   kleinste bzw. größte gezeichnete Höhe (sonst automatisch).
//               Damit lassen sich mehrere Bilder auf dieselbe Grundlinie bringen.
//   gepunktet:  Liste von (von, bis): diese Schritte werden fein gepunktet gezeichnet.
//   achse:      Liste von (x, inhalt): Beschriftungen unter der x-Achse.
//   texte:      Liste von (x, y, inhalt): Beschriftungen an Gitterposition (x, y).
//   verboten:   (a, b): Der Streifen zwischen x = a und x = b und zwischen
//               y = 0 und y = 1 wird grau hinterlegt.
#let dyckbild(w, s: 0.65, farben: (), gespiegelt: none, linie: none, von: none, bis: none,
  gepunktet: (), achse: (), texte: (), verboten: none) = canvas(length: 1em, {
  import draw: *
  let schritte = w.clusters().filter(c => c != " ").map(c => if c == "(" or c == "↑" { 1 } else { -1 })
  let n = schritte.len()
  let hoehen = (0,)
  for d in schritte { hoehen.push(hoehen.last() + d) }
  let spiegel = if gespiegelt == none { () } else {
    let h = hoehen.at(gespiegelt)
    hoehen.slice(gespiegelt).map(y => 2 * h - y)
  }
  let ymin = calc.min(0, ..hoehen, ..spiegel, if linie == none { 0 } else { linie },
    if von == none { 0 } else { von })
  let ymax = calc.max(0, ..hoehen, ..spiegel, if bis == none { 0 } else { bis })
  let p(x, y) = (x * s, y * s)

  // Verbotener Bereich über der x-Achse
  if verboten != none {
    let (a, b) = verboten
    rect(p(a, 0), p(b, 1), fill: luma(88%), stroke: none)
  }
  // Gitterpunkte, auch die nicht erreichbaren mit ungerader Koordinatensumme
  for x in range(n + 1) {
    for y in range(ymin, ymax + 1) {
      circle(p(x, y), radius: 0.04, fill: luma(65%), stroke: none)
    }
  }
  // Achse y = 0 und Hilfslinie
  line(p(0, 0), p(n, 0), stroke: (paint: luma(55%), thickness: 0.5pt))
  if linie != none {
    line(p(0, linie), p(n, linie), stroke: (paint: luma(40%), thickness: 0.6pt, dash: "dashed"))
  }
  // Gespiegelter Teil
  if gespiegelt != none {
    for i in range(spiegel.len() - 1) {
      line(p(gespiegelt + i, spiegel.at(i)), p(gespiegelt + i + 1, spiegel.at(i + 1)),
        stroke: (paint: catalanRot, thickness: 1.2pt, dash: "densely-dashed"))
    }
  }
  // Der Weg selbst
  for i in range(n) {
    let farbe = black
    for (von, bis, f) in farben { if von <= i and i < bis { farbe = f } }
    let strich = (paint: farbe, thickness: 1.2pt)
    for (von, bis) in gepunktet {
      if von <= i and i < bis { strich.insert("dash", "dotted"); strich.insert("thickness", 0.9pt) }
    }
    line(p(i, hoehen.at(i)), p(i + 1, hoehen.at(i + 1)), stroke: strich)
  }
  // Ecken; innerhalb eines gefärbten Stücks in dessen Farbe
  for i in range(n + 1) {
    let farbe = black
    for (von, bis, f) in farben { if von < i and i < bis { farbe = f } }
    circle(p(i, hoehen.at(i)), radius: 0.07, fill: farbe, stroke: none)
  }
  // Beschriftungen
  for (x, inhalt) in achse {
    line(p(x, 0), (x * s, -0.25), stroke: (paint: luma(55%), thickness: 0.5pt))
    content((x * s, ymin * s - 0.35), anchor: "north", inhalt)
  }
  for (x, y, inhalt) in texte { content(p(x, y), inhalt) }
})
