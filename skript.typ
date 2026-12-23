// Projektionsfassung (true) oder Skript (false). Der hier gesetzte Wert gilt im
// Editor; auf der Kommandozeile hat „--input folien=true/false“ Vorrang.
#let folienModus = if "folien" in sys.inputs { sys.inputs.folien == "true" } else { false }
// Nur ein Kapitel setzen, z.B. 5 (im Editor deutlich schneller); none = alles.
// Lange Kapitel sind in Teile gespalten: 5.2 setzt nur Teil 2 von Kapitel 5.
// Auf der Kommandozeile hat „--input kapitel=5“ (oder 5.2) bzw. „--input kapitel=alle“ Vorrang.
#let nurKapitel = if "kapitel" in sys.inputs { if sys.inputs.kapitel == "alle" { none } else { sys.inputs.kapitel } } else { 10 }

// imports
  #import "@preview/ctheorems:2.0.0": *
  #import "venn.typ": venn
  #import "graph.typ": *
  #import "induktion.typ": *
  #import "aequivalenz.typ": *
  #import "maechtigkeit.typ": *
  #import "catalan.typ": *
  #import "modulo.typ": uhrbild, spiralbild
  #import "@preview/cetz:0.4.2" as cetz
  #import "@preview/ratchet:0.0.4": *


// Styling
  #set text(size: 12pt, lang: "de", costs: (hyphenation: 50%))
  #show: thm-rules.with(qed-symbol: $square$)
  // Wird nur ein Kapitel gesetzt, fehlen die Labels der anderen. Verweise darauf
  // erscheinen dann rot statt als Fehler. Im Gesamtdokument bleibt ein fehlendes Label ein Fehler.
  #show ref: it => if nurKapitel != none and it.element == none { text(fill: red)[[#str(it.target)]] } else { it }
  // Spacing des Doppelpunkts (passend für Quantoren)
    #show math.equation: it => {
      show sym.colon: $class("punctuation", colon)$
      it
    }
    // Definitorisches Äquivalenzzeichen “:⇔”. Spacing stimmt sonst nicht
    #let defiff = math.class("relation", $∶arrow.l.r.double$)
  // Index an Pfeilen unten rechts
  #show math.equation: it => {
    show "⇝": math.scripts
    show "↭": math.scripts
    show "~": math.scripts
    show "∼": math.scripts
    show "≡": math.scripts
    it
  }
  // Relationszeichen als Objekt, z.B. $nrm(~) = A × A$. Sonst bekommt es
  // Relationsabstände, die dort nicht hingehören.
  #let nrm(r) = math.class("normal", r)
  // Quotientenmenge $quot(A, ~)$, analog zu nrm.
  #let quot(a, r) = $#a slash nrm(#r)$
  #show link: it => if type(it.dest) == str {
    text(fill: blue)[#it]
  } else {
    it
  }
  #set par(justify: true,
         justification-limits: (tracking: (min: -0.01em, max: 0.02em)))
  // Enger Abstand zwischen den Umgebungen auf den Folien. Der Abstand gehört
  // zum Block der Umgebung selbst (siehe blockArgs); eine Hülle per show-Regel
  // würde für ausgeblendete Umgebungen einen leeren Block mit Abstand erzeugen.
  #let folienAbstand = if folienModus { (above: 3pt, below: 3pt) } else { (:) }
  #show table: set table(stroke: none)
  // Tabellen nicht umbrechen. Falls eine lange Tabelle doch umbrechen soll:
  // Ausnahme per Label <lang>
  #show table: it => if it.at("label", default: none) == <lang> { it } else { block(breakable: false, it) }

// Functionality

  // „#weil“
  #let bogenpfeil(farbe: luma(45%)) = box(baseline: -0.45em, cetz.canvas(length: 1em, {
    cetz.draw.arc-through(
      (0, 0.42), (0.34, 0), (0, -0.42),
      stroke: 0.6pt + farbe,
      mark: (end: ">", scale: 0.4, fill: farbe),
    )
  }))
  #let weil(begruendung, dy: 0.8em, farbe: luma(45%)) = box(height: 0pt,
    move(dy: dy, text(size: 0.8em, fill: farbe)[
      #h(1em) #bogenpfeil(farbe: farbe) #h(0.4em) #begruendung
    ]))

// Unicode:
  #let tiefziffern = (
    "₀": "0",  "₁": "1",  "₂": "2",  "₃": "3",  "₄": "4",  "₅": "5",  "₆": "6",  "₇": "7",  "₈": "8",  "₉": "9",  "₊": "+",  "₋": "-",  "ₙ": "n",
  )
  #let hochziffern = (
    "⁰": "0",  "¹": "1",  "²": "2",  "³": "3",  "⁴": "4",  "⁵": "5",  "⁶": "6",  "⁷": "7",  "⁸": "8",  "⁹": "9",  "⁺": "+",  "⁻": "-",  "ⁿ": "n",
  )
  #show regex("[₀₁₂₃₄₅₆₇₈₉₊₋]+"): m => math.attach(none, br: m.text.clusters().map(c => tiefziffern.at(c)).join())
  #show regex("[⁰¹²³⁴⁵⁶⁷⁸⁹⁺⁻]+"): m => math.attach(none, tr: m.text.clusters().map(c => hochziffern.at(c)).join())

// Geometry:
#let pageConfig = if folienModus {
  (
    paper: "a5",
    height: auto,
    numbering: none,
    margin: 1.3cm,
  )
} else {
  (
    paper: "a5",
    numbering: "1",
    margin: (left: 1.3cm, right: 1.3cm, bottom: 2cm, top: 1.6cm),
  )
}
#set page(..pageConfig)

// numbering and environments
#set heading(numbering: "1.1.1")
#show: ratchet.with(
  fig-depth: 2,
  fig-outline: "1.1",
)
#set math.equation(numbering: none)

/////////////////////////////
// Umgebung für Inhalte:
/////////////////////////////
#let makeEnv(name, colour: rgb("#ffffff"), slidesStandard: 1) = {
  let blockArgs = if folienModus {
    (inset: 5pt, fill: colour, radius: 0.3em, ..folienAbstand)
  } else {
    (inset: 0pt)
  }
  let locEnv = thm.with(
    supplement: name,
    counter: "env",
    base-level: 2,
    body-fmt: x => x,
    ..blockArgs,
  )
  if not folienModus {
    // Im Skript werden kurz und slides verworfen.
    return (kurz: none, slides: none, ..args) => locEnv(..args)
  }
  return (kurz: none, slides: slidesStandard, ..args) => {
    // Alle Positionsargumente außer dem letzten, das ist der Inhalt.
    let ohneInhalt = args.pos().slice(0, -1)
    if kurz != none {
      locEnv(..args.named(), ..ohneInhalt, kurz)
    } else if slides == 1 {
      locEnv(..args)
    } else if slides == "titel" {
      locEnv(separator: [*.*], ..args.named(), ..ohneInhalt, [])
    } else if slides == 0 {
      // Die Umgebung wird weiterhin angelegt (Zähler, Nummer, Verweisziel),
      // nur ihre Darstellung ist leer.
      locEnv(fmt: thm => [], ..args)
    } else {
      panic("Unbekannter Wert für slides: " + repr(slides) + ". Erlaubt sind 0, 1 und \"titel\".")
    }
  }
}

// Farben für Folienmodus
#let satzFarbe = rgb("#ddddff")
#let uebungFarbe = rgb("#ffdddd")

// Benannte Umgebungen
#let theorem = makeEnv("Theorem", colour: satzFarbe)
#let satz = makeEnv("Satz", colour: satzFarbe)
#let satzOhneFarbe = makeEnv("Satz")
#let lemma = makeEnv("Lemma", colour: satzFarbe)
#let definition = makeEnv("Definition", slidesStandard: 1)
#let beispiel = makeEnv("Beispiel", slidesStandard: 0)
#let korollar = makeEnv("Korollar", colour: satzFarbe)
#let uebung = makeEnv("Übung", colour: uebungFarbe)
#let notation = makeEnv("Notation", slidesStandard: 1)
#let konvention = makeEnv("Konvention", slidesStandard: 1)
#let bemerkung = makeEnv("Bemerkung", slidesStandard: 0)
#let beobachtung = makeEnv("Beobachtung", slidesStandard: 1)
#let technik = makeEnv("Technik")

// Beweise tragen keine Nummer
#let makeProofEnv(name, qed: true) = {
  let locEnv = thm.with(
    supplement: name,
    numbering: none,
    title-fmt: emph,
    name-fmt: emph,
    body-fmt: if qed { proof-body-fmt } else { x => x },
    separator: [#h(0.1em):#h(0.2em)],
    ..folienAbstand,
  )
  if not folienModus {
    return (kurz: none, slides: none, ..args) => locEnv(..args)
  }
  return (kurz: none, slides: 0, ..args) => {
    let ohneInhalt = args.pos().slice(0, -1)
    if kurz != none {
      locEnv(..args.named(), ..ohneInhalt, kurz)
    } else if slides == 1 {
      locEnv(..args)
    } else if slides == "titel" {
      locEnv(separator: [], ..args.named(), ..ohneInhalt, [])
    } else if slides == 0 {
      []
    } else {
      panic("Unbekannter Wert für slides: " + repr(slides) + ". Erlaubt sind 0, 1 und \"titel\".")
    }
  }
}

#let loesung = makeProofEnv("Lösung", qed: false)
#let beweis = makeProofEnv("Beweis")
#let beweisansatz = makeProofEnv("Beweisansatz", qed: false)
#let begründung = makeProofEnv("Begründung", qed: false)

// Abbildungen können auf Folien deaktiviert werden
#show figure: it => if it.body == metadata("folien-aus") { none } else { it }
#let abbildung(inhalt, slides: 1, kind: image, ..args) = {
  if not folienModus or slides > 0 {
    figure(inhalt, kind: kind, ..args)
  } else {
    // Die Abbildung bleibt als leeres figure-Element erhalten, damit Nummer
    // und Verweisziel stimmen; die Darstellung übernimmt die Regel unten.
    figure(metadata("folien-aus"), kind: kind, outlined: false, ..args)
  }
}

#let skript(block) = {
  if folienModus { [] } else { block }
}
#let folien(block) = {
  if not folienModus { [] } else { block }
}
// Gerahmter Kasten mit zentriertem Inhalt; die obere Linie wird vom Namen der
// Regel unterbrochen. Beispiel: #merkregel("Größter Term")[…]<regelGroessterTerm>
// Ein Verweis @regelGroessterTerm erscheint als: Regel „Größter Term“.
#let merkregel(name, inhalt) = figure(kind: "merkregel", supplement: none, numbering: none,
  caption: name, {
    let farbe = luma(35%)
    let oben = 1em
    let titel = box(fill: white, inset: (x: 0.4em), text(size: 0.75em, fill: farbe, name))
    block(width: 100%, breakable: false, stroke: 0.6pt + farbe, radius: 0.25em,
      inset: (x: 1em, top: oben, bottom: 0.8em), above: 1.6em, below: 1.2em, {
        context place(top + center, dy: -oben - measure(titel).height / 2, titel)
        align(center, inhalt)
      })
  })
#show figure.where(kind: "merkregel"): it => it.body
#show ref: it => {
  let el = it.element
  if el != none and el.func() == figure and el.kind == "merkregel" {
    link(it.target)[Regel „#el.caption.body“]
  } else { it }
}
// Kapitelweise setzen (siehe nurKapitel). Ein nicht genommener #if-Zweig wird
// weder ausgewertet noch umbrochen; daher #if und kein Funktionsaufruf.
// auswahl ist none (alles) oder (Kapitel, Teil), Teil none = ganzes Kapitel.
#let auswahl = if nurKapitel == none { none } else {
  let t = str(nurKapitel).split(".")
  (int(t.at(0)), if t.len() > 1 { int(t.at(1)) } else { none })
}
#let zeige(n, teil: none) = (auswahl == none or auswahl.at(0) == n
  and (auswahl.at(1) == none or teil == none or auswahl.at(1) == teil))
// Stellt den Überschriftenzähler so, dass die Nummern auch im Einzelkapitel stimmen.
#let kapitelstart(n) = if auswahl != none { counter(heading).update(n - 1) }
// Dasselbe für einen späteren Teil eines Kapitels, der nach Abschnitt n.abschnitt
// beginnt. Die Abschnittsnummer ist von Hand gepflegt; stimmt sie nicht, sind
// nur im Einzelteil die Nummern verschoben.
#let teilstart(n, abschnitt) = if auswahl != none and auswahl.at(1) != none { counter(heading).update((n, abschnitt)) }

#let slidebreak() = {
  if folienModus { pagebreak() }
}

// Grenze zwischen dem ausformulierten Teil und den bloßen Stichpunkten
#let stichpunktgrenze = [
  #block(above: 1.8em, below: 1.2em,line(length: 100%, stroke: 2.5pt))
  #align(center)[Ende des ausformulierten Teils (es folgen Entwürfe und Stichpunkte)]
  #block(above: 1.2em, below: 1.8em,line(length: 100%, stroke: 2.5pt))
]

// Bis hierher ist die Vorlesung gekommen, z.B. #stand[28.10.2026]. Unter dem
// Titel erscheint ein Link auf die (letzte) so markierte Stelle.
// Die Marke steht im Block, damit sie mit ihm auf die nächste Seite rutscht.
#let stand(datum) = block(above: 1.5em, below: 1.5em, breakable: false)[
  #metadata(datum)<vorlesungsstand>
  #grid(
    columns: (1fr, auto, 1fr),
    column-gutter: 0.6em,
    align: horizon,
    line(length: 100%, stroke: 0.8pt),
    text(size: 0.9em)[Stand der Vorlesung: #datum],
    line(length: 100%, stroke: 0.8pt),
  )
]
#let standLink = context {
  let marken = query(<vorlesungsstand>)
  if marken.len() > 0 {
    let marke = marken.last()
    link(marke.location(), text(fill: blue)[→ Zum Stand der Vorlesung (#marke.value)])
  }
}

// begin{document}

// Titel
#align(center)[
  #text(size: 20pt, weight: "bold")[Logik und Diskrete Strukturen]\
  Universität Stuttgart,
  Wintersemester 2026\
  Dozent: Stefan Walzer\
  #text(size: 16pt)[Vorlesungsskript #if folienModus { [ — Projektionsfassung] }]

  #standLink
]
#v(2em)

#outline()

#if zeige(1) [
#kapitelstart(1)
#slidebreak()
= Vorrede

== Was soll das alles?

#skript[
  Sie haben eine turbulente Zeit erwischt um ein Informatikstudium zu beginnen. Die Informatik ist im Umbruch. Wichtige Aufgaben von der Programmierung bis hin zur Spitzenforschung können ganz oder in Teilen von KI-Systemen übernommen werden. Es ist unklar, wie sich das Feld in den kommenden Jahren wandeln wird.#footnote([Wenn Sie die Perspektive des wohl bekanntesten lebenden Mathematikers interessiert, dann sei Ihnen ein #link("https://www.youtube.com/watch?v=M0--ZH1lOzg", "Wortbeitrag von Terence Tao") zum Thema „Mathematics in the Age of AI“ ans Herz gelegt.])
]

=== Was soll ein Informatikstudium?

#skript[
  Im Informatikstudium lernen Sie informationsverarbeitende Systeme zu verstehen, zu verwenden und zu entwickeln.
  Lange Zeit galt ein Informatikstudium vor allem als Eintrittskarte in die Softwareindustrie. Wie sich das Berufsbild des Informatikers durch KI-Systeme verändert, ist offen.

  Vermutlich werden sich die Anforderungen verschieben: weg vom bloßen Schreiben von Code, hin zum Modellieren von Problemen, und zum Verstehen und Überprüfen von Lösungen.
]

=== Was soll dieses Modul?

#skript[
  Die Informatik bedient sich der Sprache der Mathematik. Auch und gerade dann, wenn KI-Systeme zur Problemlösung eingesetzt werden, ist eine präzise mathematische Ausdrucks- und Denkweise nützlich. Diese soll in dieser Vorlesung vermittelt werden, zusammen mit den notwendigen mathematischen Grundbegriffen.

  Ohne Anwendungen wären die „Mathematikvokabeln“ dieser Vorlesung sehr trocken. Als wiederkehrendes Anwendungsbeispiel dienen uns Graphen, eine der wichtigsten diskreten Strukturen der Informatik.
]

=== Was soll die Vorlesung?

#skript[
  Wie Sie sich die Inhalte der Vorlesung erarbeiten, ist Ihnen selbst überlassen (eine Anwesenheitspflicht gibt es nicht).

  Mit entsprechender Disziplin können Sie ohne den Besuch der Vorlesung auskommen und stattdessen das Skript oder andere Quellen studieren. Für die meisten dürfte der Vorlesungsbesuch aber gut investierte Zeit sein.

  Ein Gedicht vorgetragen zu bekommen, ist etwas anderes, als es selbst vom Papier zu lesen. In einem ähnlichen Sinne hat ein mathematischer Beweis etwas Performatives: Im Vortrag liegen — gerade an der Tafel — Betonungen und Details, die im Aufschrieb teilweise verloren gehen.
]

== Lernen mit und ohne KI-Systeme

#skript[
  Alex Kontorovich kommentierte auf dem
  #link("https://www.quantamagazine.org/live-from-icm-2026-what-is-math-for-in-the-age-of-ai-20260903/", [International Congress of Mathematicians (September 2026)])
  die Nutzung von KI-Systemen im Studium mit einer Analogie. Sinngemäß sagte er:

  _Einen Gabelstapler zu benutzen, um Paletten zu verladen oder um ein besserer Gabelstaplerfahrer zu werden, ist eine Sache. Wer aber mit dem Gabelstapler ins Fitnessstudio fährt, um Gewichte zu stemmen, verkennt das eigentliche Ziel der Übung._

  In diesem Sinne ist der Umgang mit ChatGPT, Claude und Co. zwar eine wichtige und nützliche Fähigkeit. Er ist aber kein Ersatz für das Verständnis der Inhalte; da hilft nur ernsthaftes und ausdauerndes Training.

  Lassen Sie sich gerne Inhalte zusammenfassen oder mit anderen Worten erklären. Bearbeiten Sie Übungsaufgaben aber selbstständig. Eine KI-generierte Lösung nachzuvollziehen ist zwar besser als nichts, Ihr Verständnis ist dann aber womöglich weniger tief, als Sie denken.
]

== Entstehung dieses Skripts

#skript[
  Skript und Vorlesung basieren auf der gleichnamigen Veranstaltung aus dem Vorjahr, gehalten von Dr. Manfred Kufleitner. Dieses Skript entsteht im Verlauf des Semesters. Dabei kommt auch generative KI zum Einsatz.#footnote([Ich verwende vorwiegend Claude Opus 5. Bewährt hat sich der Ablauf: (1) Ich entscheide mich für Inhalte und verfasse eine Liste von Stichpunkten. (2) Claude formuliert sie aus und erstellt Illustrationen. (3) Ich behalte ein Drittel, überarbeite ein Drittel und werfe ein Drittel weg. (4) Claude findet Fehler und Unstimmigkeiten.])

  Technisch ist das Skript ein #link("https://typst.app/", [Typst])-Dokument. Die zugrundeliegende Textdatei `skript.typ` können Sie in einem beliebigen Texteditor lesen. Mit entsprechender Software wird aus der Textdatei ein PDF-Dokument generiert. Wenn Sie oben `#let slides = true` setzen, entsteht die gekürzte Form, die in der Vorlesung per Beamer angeworfen wird.

  Es gibt ein öffentliches Repository auf #link("https://github.com/sekti/logik-und-diskrete-strukturen-skript", [GitHub]), wo sie alle Dateien finden. Wenn Sie Fehler finden, können Sie diese dort als #link("https://github.com/sekti/logik-und-diskrete-strukturen-skript/issues",[Issues]) melden (alternativ auch persönlich nach der Vorlesung oder über Ilias).
]
]

#if zeige(2) [
#kapitelstart(2)
#slidebreak()
= Mengen

== Naiver Mengenbegriff

#skript[Die Mengenlehre ist die gemeinsame Sprache der Mathematik und
  Informatik: Zahlen, Graphen, Automaten, Datenbanken — praktisch jedes
  mathematische Objekt wird mengentheoretisch beschrieben. Wir beginnen
  mit einem informellen, sogenannten *naiven* Mengenbegriff, wie ihn Georg
  Cantor Ende des 19. Jahrhunderts formulierte.]

#definition(slides: 1)[Menge nach Cantor][
  Eine *Menge* ist eine Zusammenfassung wohlunterschiedener Objekte unserer
  Anschauung oder unseres Denkens zu einem Ganzen. Die Objekte einer Menge
  $M$ heißen *Elemente* von $M$.
]

#skript[
  Zugehörigkeit zur Menge darf nicht unscharf sein, jedes Objekt gehört zur Menge oder eben nicht.
  "Wohlunterschieden" meint: Für je zwei Objekte muss feststehen, ob sie gleich oder verschieden sind.
  Diese naive Definition ist kein exaktes
  mathematisches Axiom und kann zu Problemen führen (entsprechend unscharf ist auch folgende Übung). Für unsere Zwecke reicht sie dennoch aus.
]

#uebung[
  Welche der folgenden Ausdrücke beschreiben eine Menge?
  + Der Dreck an meinem Schuh.
  + Die Studierenden, die im WS26/27 dieses Modul bestehen.
  + Die großen Studierenden im Hörsaal.
  + Die natürlichen Zahlen, also 0,1,2,3,….
]

#loesung[
  + ✗ Dreck besteht zunächst nicht aus wohlunterschiedenen Einzelobjekten. Die Menge der Sandkörner an meinem Schuh wäre schon eher eine Menge, wobei es schwierig sein dürfte zu definieren, was ein Sandkorn ist.
  + ✓ Dies ist eine Menge, obwohl wir sie noch nicht kennen.
  + ✗ Groß ist eine graduelle Eigenschaft.#footnote[Wenn man einen künstlichen Schwellwert für "groß" festlegt (z.B. 1,80 m), könnte man das Beispiel vielleicht retten.]
  + ✓ Ein wichtiges Beispiel für uns.
]

== Notation

#notation(kurz: [„:=“])[
  Wir schreiben *„A := B“*, um auszudrücken, dass das Symbol $A$ im Folgenden durch den Ausdruck $B$ _definiert_ ist. Dann gilt selbstverständlich auch $A = B$. Der Doppelpunkt weist darauf hin, dass es an der Gleichheit nichts zu hinterfragen gibt.
]

#notation(kurz: [${a,...,b}$, ${x ∈ A | P(x)}$, ${f(x) | x ∈ A}$])[
  Eine endliche Menge kann durch Auflisten ihrer Elemente in geschweiften
  Klammern angegeben werden, z.B. $ {1, 2, 3}. $ Reihenfolge und
  Wiederholungen spielen dabei keine Rolle:
  $ {1,2,3} = {3,2,1} = {1,1,2,3}. $
  Zwei Mengen sind gleich genau dann, wenn sie dieselben Elemente haben.
  Für regelmäßige, aber größere Mengen verwendet man auch Auslassungspunkte,
  z.B. $ {4, dots, 10} = {4,5,6,7,8,9,10}. $
  Unendliche Mengen lassen sich häufig ebenso andeuten; etwa wäre
  $ M := {4,5,6, dots} $
  die Menge aller natürlichen Zahlen ab 4. Alternativ beschreibt man eine Menge durch die Angabe einer zuvor definierten Menge und einer zusätzlichen Eigenschaft, etwa:
  $ { n in M | n "ist gerade"} = {4,6,8,dots}. $
  Oder man beschreibt alle Elemente, die aus einem mathematischen Ausdruck herauspurzeln können, wenn man Elemente aus schon definierten Mengen in den Ausdruck einsetzt:
  $ {3⋅n + b | n in M, b in {0,1}} = {12,13,15,16,18,19,dots}. $
]

#notation(kurz: [$∅$])[
  Die *leere Menge* $emptyset := {}$ enthält kein Element.
]

#notation(kurz: [$x∈M, x∉M$])[
  Wir schreiben *$x ∈ M$* für die Aussage „$x$ ist Element der Menge $M$“ und schreiben *$x ∉ M$* für die Aussage „$x$ ist nicht Element der Menge $M$“.
]

#notation(kurz: [$ℕ$, $ℕ₀$, $ℕ⁺$, $ℤ$])[
  Wir definieren
  - die Menge $ℕ := ℕ₀ := {0,1,2,3,…}$ der *natürlichen Zahlen*,
  - die Menge $ℕ⁺ := {1,2,3,…}$ der positiven natürlichen Zahlen, und
  - die Menge $ℤ := {…,-2,-1,0,1,2,…}$ der *ganzen Zahlen*.
]

#bemerkung(slides: 0)[
  Das Symbol $ℕ$ wird nicht einheitlich verwendet und bedeutet je nach Autor dasselbe wie $ℕ₀$ oder dasselbe wie $ℕ⁺$. Wenn wir die Anwesenheit oder Abwesenheit der $0$ betonen wollen, schreiben wir explizit $ℕ₀$ oder $ℕ⁺$. Ansonsten schreiben wir $ℕ$, was bei uns die $0$ einschließt.
]

#definition("Vereinigung", kurz: $A ∪ B$)[
  Seien $A$ und $B$ Mengen. Die *Vereinigung* $A union B$ ist die Menge
  aller Elemente, die in $A$ oder in $B$ (oder in beiden) liegen:
  $ A union B := {x | x in A "oder" x in B}. $
]

#abbildung(slides: 0, caption: [Vereinigung $A union B$])[#venn("vereinigung")]

#definition("Schnitt", kurz: $A ∩ B$)[
  Seien $A$ und $B$ Mengen. Der *Schnitt* (oder *Durchschnitt*) $A inter B$
  ist die Menge aller Elemente, die sowohl in $A$ als auch in $B$ liegen:
  $ A inter B := {x | x in A "und" x in B}. $
]
#abbildung(slides: 0, caption: [Schnitt $A inter B$])[#venn("schnitt")]


#definition("Differenz", kurz: $A without B$)[
  Seien $A$ und $B$ Mengen. Die *Differenz* $A without B$ („$A$ ohne $B$“)
  ist die Menge aller Elemente von $A$, die nicht in $B$ liegen:
  $ A without B := {x in A | x in.not B}. $
]

#abbildung(slides: 0, caption: [Differenz $A without B$])[#venn("differenz")]

#definition("Disjunkt", kurz: [$A ∩ B = ∅$])[
  Seien $A$ und $B$ Mengen. Wir sagen, $A$ und $B$ sind *disjunkt*, falls $A ∩ B = ∅$.
]
#abbildung(slides: 0, caption: [Zwei disjunkte Mengen $A$ und $B$])[#venn("disjunkt")]

#notation("Teilmenge", kurz: $A ⊆ B$)[
  Für Mengen $A, B$ schreiben wir $A ⊆ B$ für die Aussage
  „jedes Element von $A$ ist auch ein Element von $B$“.
  Wir sagen dann „$A$ ist *Teilmenge* von $B$“.
]

#abbildung(slides: 0, caption: [$A$ ist Teilmenge von $B$])[#venn("teilmenge")]

#bemerkung[
  Für jede Menge $A$ gilt $∅ ⊆ A$ und $A ⊆ A$.
]

#notation("echte Teilmenge", kurz: [$A ⊊ B$])[
  Für Mengen $A$ und $B$ nennen wir $A$ *echte Teilmenge* von $B$, wenn $A ⊆ B$ und zusätzlich $A ≠ B$ gilt. Wir schreiben dann $A ⊊ B$.
]

#bemerkung($A ⊂ B$)[
  Manche Autoren schreiben für die echte Teilmengenbeziehung $A ⊂ B$ — in Analogie zu $<$ bei Zahlen.
  Andere benutzen $⊂$ synonym zu $⊆$.
]

#definition("Komplement", kurz: $A^C$)[
  Ist eine feste *Grundmenge* $U$ gegeben und ist $A ⊆ U$, so heißt
  $ A^C := U without A $
  das *Komplement* von $A$ (bezüglich $U$).#footnote[Die Schreibweise $A^C$ nennt $U$ nicht; die Grundmenge muss daher aus dem Zusammenhang hervorgehen.]
]

#abbildung(slides: 0, caption: [Komplement $A^C$ bezüglich einer Grundmenge $U$])[#venn("komplement")]

#notation("Kardinalität", kurz: $|A|$)[
  Für eine endliche Menge $A$ schreiben wir $|A|$ für die Anzahl ihrer Elemente und nennen diese Anzahl die *Kardinalität* von $A$.
]

#beispiel(slides: 0)[
  Sei $U := {1,2,3,4,5}$ die Grundmenge, $A := {1,2,3}$ und $B := {3,4}$. Dann ergibt sich:

  #table(
    columns: 2,
    table.header[*Sprechweise*][*Schreibweise und Ergebnis*],
    table.hline(),
    [Vereinigung von $A$ und $B$], [$A ∪ B = {1,2,3,4}$],
    [Schnitt von $A$ und $B$], [$A ∩ B = {3}$],
    [Differenz "$A$ ohne $B$"], [$A ∖ B = {1,2}$],
    [Differenz "$B$ ohne $A$"], [$B ∖ A = {4}$],
    [Komplement von $A$], [$A^C = {4,5}$],
    [Kardinalität von $A$], [$|A| = 3$],
  )
]

#bemerkung([Unendliche Mengen], kurz: $|ℕ| = ∞.$)[
  Für eine unendliche Menge $A$ schreibt man manchmal $|A| = ∞$. In @sec:cardinality revidieren wir das allerdings zugunsten einer ausdrucksstärkeren Schreibweise.
]<unendlicheMengen>

#uebung[
  Begründen Sie die Richtigkeit folgender Gleichungen.
  + ${2⋅n | n ∈ ℕ} ∩ {3⋅n | n ∈ ℕ} = {6⋅n | n ∈ ℕ}$
  + ${1,3,5,7,…}^C = {…,-2,-1,0} ∪ {2⋅n | n ∈ ℕ}$\
    wenn das Komplement bezüglich $U := ℤ$ gebildet wird
  + $abs(lr({A mid(|) A ⊆ {1,2,3,4,5}, |A| = 2}, size: #120%)) = 10$
]
#loesung[
  + Beide Seiten beschreiben die Menge der durch sechs teilbaren natürlichen Zahlen. Hier kommt die Einsicht zum Tragen, dass eine Zahl genau dann durch sechs teilbar ist, wenn sie sowohl durch zwei als auch durch drei teilbar ist (was wir hier ohne Beweis glauben wollen).
  + Auf der linken Seite wird das Komplement der ungeraden natürlichen Zahlen gebildet. Da wir das Komplement in $ℤ$ bilden sollen, sind im Komplement neben den geraden natürlichen Zahlen auch die negativen ganzen Zahlen vertreten. Dass die 0 auf beiden Seiten der Vereinigung auftritt, spielt keine Rolle.
  + Hier werden alle Teilmengen von ${1,2,3,4,5}$ der Größe $2$ zu einer Menge zusammengefasst. Diese sind ${1,2}$, ${1,3}$, ${1,4}$, ${1,5}$, ${2,3}$, ${2,4}$, ${2,5}$, ${3,4}$, ${3,5}$, ${4,5}$. Die Kardinalität dieser Menge ist $10$.
]

#uebung[Eigenheiten][
  Kommentieren Sie:
  + ${2⋅n | n ∈ ℕ} = {2⋅x | x ∈ ℕ} = {2⋅ξ | ξ ∈ ℕ}$
  + ${k² | k ∈ ℕ} = {n ∈ ℕ | "es gibt ein" k ∈ ℕ "mit" n = k²}$
  + $|{}| = 0$, $|∅| = 0, |{∅}| = 1, |{{},∅,{∅}}| = 2$
  + $|{1+1, 2}| = 1$ aber $|{#[`"1+1"`,`"2"`]}| = 2$
  + Seien $x,y ∈ ℕ$. Gilt dann ${x} ⊊ {x,y}$?
  
]
#loesung[
  + Hier wird jeweils die Menge der geraden Zahlen beschrieben. Wie die Variable heißt, die dabei als Hilfsmittel verwendet wird, spielt keine Rolle.
  + Wir sehen zwei Arten, die Menge der Quadratzahlen zu notieren. Im ersten Fall nehmen wir jedes $k ∈ ℕ$ her, quadrieren es und sammeln die Ergebnisse auf. Im zweiten Fall nehmen wir jedes $n ∈ ℕ$ her, nehmen es aber nur in die Menge auf, wenn eine andere natürliche Zahl $k$ bezeugt, dass $n$ eine Quadratzahl ist (in dem Fall ist $k$ die Wurzel von $n$).
  + Die leere Menge hat keine Elemente, egal ob man sie "${}$" oder "$∅$" schreibt. Die Menge ${∅}$ hat ein Element, nämlich die leere Menge. Die Menge ${{},∅,{∅}}$ hat zwei Elemente, nämlich ${}$ und ${∅}$. Das vermeintlich dritte Element $∅$ ist identisch mit dem ersten.
  + Im ersten Fall verweist der Ausdruck $1+1$ auf seine Bedeutung $2$, und für die gebildete Menge gilt damit
    $ |{1+1,2}| = |{2,2}| = |{2}| = 1. $
    Eine Menge kann ein Element nicht zweimal enthalten, und das zweite Vorkommen in der Liste wird daher ignoriert.
    Im zweiten Fall drücken die Anführungszeichen aus, dass es hier um Folgen von Symbolen geht, nicht um deren Bedeutung. Weil $1+1$ und $2$ zwei verschiedene Ausdrücke sind, ist die Kardinalität der Menge $2$.
  + Es kommt darauf an. Wenn $x ≠ y$ gilt (z.B. $x = 3$ und $y = 4$), dann ist in der Tat ${x} ⊊ {x,y}$. Gilt dagegen $x = y$, so gilt ${x,y} = {x}$ und somit ist ${x} ⊊ {x,y}$ falsch.
]

== Exkurs: Probleme der naiven Mengenlehre

#bemerkung(slides: 1)[Barbierparadoxon][
  _“You can define the barber as ‘one who shaves all those, and those only, who do not shave themselves.’ The question is, does the barber shave himself?” — Bertrand Russell 1918_.
]

#bemerkung(slides: "titel")[Die Menge aller Mengen?][
  Der naive Mengenbegriff hat das Problem, dass es Beschreibungen von Mengen gibt, die einen inneren Widerspruch enthalten, ähnlich wie das oben abgedruckte Barbierparadoxon.

  Wir definieren

  + Sei $ℳ$ die Menge aller Mengen.\ _Beachte: Da $ℳ$ eine Menge ist, muss $ℳ$ sich selbst enthalten._
  + Sei $R = { m ∈ ℳ | m ∉ m }$.
  + Frage: Gilt $R ∈ R$? Beide Antworten führen auf einen Widerspruch.#footnote[Nach 2 soll $R$ dann und nur dann in die Menge $R$ aufgenommen werden, wenn $R ∉ R$ gilt. Das heißt, es müsste $R ∈ R$ genau dann gelten, wenn $R ∉ R$ gilt.]

  Das Problem wird gelöst, indem Formulierungen wie in 1 für unzulässig erklärt werden: Mengen dürfen nur auf bestimmte Art und Weise gebildet werden (gemäß dem Zermelo-Fraenkel-Axiomensystem). Insbesondere gibt es keine Menge aller Mengen. Ein weiteres Axiom schließt außerdem aus, dass Mengen sich selbst enthalten. In dieser Vorlesung werden wir mit der naiven Mengenlehre arbeiten. Die Gefahr, dabei in eine Paradoxie zu laufen, ist gering, wenn man es nicht darauf anlegt.
]<mengeAllerMengen>

#bemerkung(slides: "titel")[Sind Zahlen auch Mengen?][
  Die axiomatische Mengenlehre ist ein bewährtes Fundament der Mathematik. Daher bilden Mathematiker zuweilen auch solche Objekte in der Mengenlehre nach, die viel älter als die Mengenlehre sind, um diese in der Mengenlehre zu _fundieren_.

  Die _Konstruktion_ der natürlichen Zahlen gemäß John von Neumann kommt mit einer Schachtelung von Mengen ausgehend von der leeren Menge aus. Die 0 entspricht ∅, und entspricht die Menge $M$ der Zahl $n$, so entspricht $M ∪ {M}$ der Zahl $n+1$. Dann gilt#footnote[Wir schreiben $hat(=)$ für „entspricht“. Die Vorstellung ist nicht, dass wir die natürlichen Zahlen _definieren_. Die natürlichen Zahlen gibt es bereits. Vielmehr identifizieren wir Mengen, die sich wie die natürlichen Zahlen verhalten.]:
  - $0 hat(=) ∅$
  - $1 hat(=) {∅}$
  - $2 hat(=) {∅,{∅}}$
  - $3 hat(=) {∅,{∅},{∅,{∅}}}$
  - $4 hat(=) {∅,{∅},{∅,{∅}},{∅,{∅},{∅,{∅}}}}$
  - …
  In dieser Vorlesung werden wir die Existenz der Zahlen nicht weiter hinterfragen und auf der Schulmathematik aufbauen. Wir werden aber sehr wohl Konzepte wie Funktionen oder Relationen mengentheoretisch fundieren.
]
]

#if zeige(3) [
#kapitelstart(3)
#slidebreak()
= Graphen

#skript[
  Graphen sind eine zentrale diskrete Struktur der Informatik: Beispiele sind Straßennetze, Rechnernetze, soziale Netzwerke, Zustandsübergänge eines Automaten oder Dreiecksnetze in der Computergrafik (siehe Beispielabbildungen unten).

  Wir führen Graphen bereits jetzt ein, weil sie uns durch die ganze Vorlesung als Beispielmaterial für andere Konzepte begleiten. Am Ende der Vorlesung folgt ein Abschnitt mit etwas anspruchsvollerer Graphentheorie (dann als Selbstzweck).
]

// Bildquellen (alle Wikimedia Commons, alle gemeinfrei / Public Domain).
// Abgerufen am 24.09.2026.
//
// bilder/Road_map_graph_plain.svg
//   „Road map graph plain.svg“ von Dimitris131, 12.01.2024, 518×367
//   https://commons.wikimedia.org/wiki/File:Road_map_graph_plain.svg
//   Lizenz: gemeinfrei (PD-self)
//
// bilder/Dolphin_triangle_mesh.png
//   „Dolphin triangle mesh.png“ von Chrschn (en:User:Chrschn), 27.03.2007, 634×391
//   https://commons.wikimedia.org/wiki/File:Dolphin_triangle_mesh.png
//   Lizenz: gemeinfrei (PD-self)
//
// bilder/DFAexample.svg
//   „DFAexample.svg“ von Cepheus, 01.10.2006, 500×299
//   https://commons.wikimedia.org/wiki/File:DFAexample.svg
//   Lizenz: gemeinfrei (PD-self)
//
// bilder/AST_binary_tree_arithmetic.svg
//   „AST binary tree arithmetic.svg“ von Emergie, 333×265
//   https://commons.wikimedia.org/wiki/File:AST_binary_tree_arithmetic.svg
//   Lizenz: gemeinfrei (PD-self); basiert auf File:Sorted_binary_tree.svg
//   Bearbeitet: Beschriftungen geändert

#let H = 3cm
#grid(
  columns: 2,
  gutter: 8pt,
  row-gutter: 10pt,
  abbildung(image("bilder/Road_map_graph_plain.svg", height: H, fit: "contain"), caption: [Straßennetz]),
  abbildung(image("bilder/Dolphin_triangle_mesh.png", height: H, fit: "contain"), caption: [Dreiecksnetz]),

  [#abbildung(
    image("bilder/DFAexample.svg", height: H, fit: "contain"),
    caption: [Einfacher endlicher Automat],
  )<endlicherAutomat>],
  abbildung(
    image("bilder/AST_binary_tree_arithmetic.svg", height: H, fit: "contain"),
    caption: [Syntaxbaum des arithmetischen Ausdrucks $3⋅(2-3)+(2+7)$],
  ),
)

== Definition

#definition("Graph", kurz: $G = (V,E)$)[
  Ein *(einfacher, ungerichteter) Graph* ist ein Paar $G = (V,E)$ aus einer endlichen, nichtleeren Menge $V$ von *Knoten* (englisch „vertex“ mit Plural „vertices“) und einer Menge
  $ E ⊆ {{v,w} | v,w ∈ V, v ≠ w} $
  von *Kanten* (englisch „edges“).
]

#konvention(kurz: [$n := |V|$, $m := |E|$])[Knotenzahl, Kantenzahl][
  Wenn wir mit einem Graphen $G = (V,E)$ arbeiten, bezeichnen wir in der Regel mit $n := |V|$ die Knotenzahl und mit $m := |E|$ die Kantenzahl.
]<graph-nm>

#definition("Nachbar, Grad, adjazent, isoliert", slides: "titel")[
  Sei $G = (V,E)$ ein Graph und $v,w ∈ V$. Falls ${v,w} ∈ E$ gilt, nennt man $v$ und $w$ *adjazent* oder *Nachbarn*. Der *Grad* $deg(v)$ von $v$ ist die Anzahl seiner Nachbarn:
  $ deg(v) := |{w ∈ V | {v, w} ∈ E}|. $
  Ein Knoten vom Grad 0 heißt *isoliert*.
]

#let gKnoten = (
  "1": (0, 0.9),
  "2": (1.2, 0.9),
  "3": (0.6, 0),
  "4": (2.0, -0.3),
  "5": (3.1, 0.4),
  "6": (4.1, 0.4),
)
#let gKanten = (("1", "2"), ("1", "3"), ("2", "3"), ("3", "4"), ("4", "5"))

#beispiel(slides : 0)[
  Sei $G = (V,E)$ gegeben durch
  $ V := {1,2,3,4,5,6} quad "und" quad E := {{1,2},{1,3},{2,3},{3,4},{4,5}}. $
  Um ihn visuell darzustellen, zeichnen wir einen Kreis (oder Punkt) für jeden Knoten. Für jede Kante ${v,w} ∈ E$ zeichnen wir eine Verbindungslinie zwischen den zugehörigen Kreisen.
  $ #graphbild(gKnoten, gKanten, radius: 0.3) $
  Im Beispiel gilt $n = |V| = 6$ und $m = |E| = 5$. Der Knoten 6 ist isoliert. Die Knoten $1$ und $2$ sind adjazent. Die Knoten $2$ und $4$ sind hingegen nicht adjazent. Eine Tabelle der Knotengrade ist:
  $
    #table(
      columns: 7,
      align: center,
      [$v$], [1], [2], [3], [4], [5], [6],
      table.hline(),
      [$deg(v)$], [2], [2], [3], [2], [1], [0],
      table.vline(x: 1),
    )
  $
]<bspgraph>

#bemerkung[
  Unsere Definition fängt nicht alle Details der Beispielbilder oben ein. Nicht vorgesehen haben wir zum Beispiel:
  - Kantenrichtung (Pfeilspitzen)
  - Schlingen (Kanten von einem Knoten zu sich selbst)
  - Knotenbeschriftungen und besonders ausgezeichnete Knoten
  - Kantenbeschriftungen
  - Positionen von Knoten im zweidimensionalen oder dreidimensionalen Raum
  - Verlauf von Kanten in der Ebene
  Für manche dieser Eigenschaften werden wir später in der Vorlesung sehen, wie man sie "nachrüsten" kann. Kantenrichtungen und Schlingen erlauben zum Beispiel die gerichteten Graphen aus @gerichteterGraph.
]

== Galerie einfacher Graphen

// Ein Element der Galerie: Bild fester Höhe mit Unterschrift, aber ohne
// eigene Abbildungsnummer. Die Nummer vergibt die umschließende Abbildung.
#let galeriebild(inhalt, titel, h: 2.4cm) = align(center)[
  #box(height: h, align(horizon, inhalt))
  #v(0.3em, weak: true)
  #text(size: 0.85em, titel)
]

#abbildung(
  grid(
    columns: 3,
    gutter: 6pt,
    row-gutter: 8pt,
    align: center + top,
    galeriebild(pfadbild(5, beschriftung: false), [Pfad $P_5$]),
    galeriebild(kreisbild(6, beschriftung: false), [Kreis $C_6$]),
    galeriebild(vollstaendigbild(5, beschriftung: false), [vollständiger Graph $K_5$]),

    galeriebild(sternbild(6, beschriftung: false), [Stern $S_6$]),
    galeriebild(bipartitbild(3, 4, beschriftung: false), [vollständiger bipartiter Graph $K_(3,4)$]),
  ),
  kind: image,
  caption: [Einige Graphen. Die Knotennamen sind uns nicht wichtig, daher fehlen sie in der Zeichnung.],
)<galerie>

#uebung[Definitionen von $P_n$, $C_n$, $S_n$, $K_n$ und $K_(m,n)$][
  Generalisieren Sie die Beispiele aus @galerie. Welche Werte von $n$ bzw. $m$ sind jeweils zulässig?
]<graphengallerie-uebung>

#loesung[
  Mögliche Definitionen (der Form $G = (V,E)$) sind:
  $
    P_n & := ({1,…,n},{{i,i+1} | i ∈ {1,…,n-1}}) \
    C_n & := ({1,…,n},{{i,i+1} | i ∈ {1,…,n-1}} ∪ {{n,1}}) \
    K_n & := ({1,…,n},{{i,j} | i,j ∈ {1,…,n}, i ≠ j}) \
    S_n & := ({0,…,n}, {{0,i} | i ∈ {1,…,n}})
  $
  Für $K_(m,n)$ nehme man beliebige disjunkte Mengen $A$, $B$ mit $|A| = m$ und $|B| = n$ und definiere: $ K_(m,n) := (A ∪ B, {{a,b} | a ∈ A, b ∈ B}) $
  Beachte: Der Graph $K_(m,n)$ hat Knotenzahl $m+n$ und der Graph $S_n$ hat Knotenzahl $n+1$. Der Index zählt hier also nicht die Knoten, anders als bei $P_n$, $C_n$ und $K_n$ und anders als in @graph-nm.

  Die Parameter $n,m$ sind beliebig aus $ℕ⁺$ zu wählen, mit Ausnahme von $C_n$, wo $n = 1$ und $n = 2$ nicht sinnvoll sind.
]

#bemerkung[
  Es kommt bei den Definitionen in @graphengallerie-uebung nicht auf die Wahl der Knotenmenge an, solange die Struktur stimmt.#footnote[Das relevante Konzept ist die _Graphisomorphie_, siehe @isomorphismus.]
]

#bemerkung[
  Schreibweisen wie ${1,…,n}$ können verwirrend sein, wenn für $n$ kleine Zahlen eingesetzt werden. Gemeint ist:
  $ {1,…,n} := {i ∈ ℕ | 1 ≤ i ≤ n } $
  Die intendierte Interpretation von ${1,…,n}$ ist also:
  - für $n = 3$: ${1,2,3}$
  - für $n = 2$: ${1,2}$
  - für $n = 1$: ${1}$
  - für $n = 0$: ${} = ∅$.
]

== Wege, Pfade, Kreise, Zusammenhang

#definition(slides: "titel")[Weg, Pfad, Zyklus, Kreis][
  Gegeben sei ein Graph $G = (V,E)$ und eine Folge $(v₀,…,v_ℓ)$ von Knoten aus $V$ für ein $ℓ ∈ ℕ$, im Folgenden meist in Kurzschreibweise als $v₀ … v_ℓ$. Wir nennen die Knotenfolge *Weg* / *Pfad* / *Zyklus* / *Kreis* unter folgenden Bedingungen.#footnote[Die englischen Bezeichnungen sind in der Literatur weitgehend einheitlich, die deutschen nicht.]
  #table(
    columns: 3,
    [Konzept], [englisch], [Bedingung],
    table.hline(),
    [Weg], [walk], [für alle $i ∈ {0,…,ℓ-1}$ gilt ${v_i,v_(i+1)} ∈ E$],
    [Pfad], [path], [Weg und $|{v_0,…,v_ℓ}| = ℓ+1$ ],
    [Zyklus], [closed walk], [Weg und $v₀ = v_ℓ$ ],
    [Kreis], [cycle], [Zyklus und $|{v₀,…,v_ℓ}| = ℓ$ und $ℓ ≥ 3$],
  )
  Ein Pfad ist also ein Weg ohne wiederholte Knoten und ein Kreis ein Zyklus, bei dem $v₀ = v_ℓ$ die einzige Wiederholung ist. Die *Länge* eines Wegs/Pfads/Zyklus/Kreises ist die Anzahl der „Schritte“, also $ℓ$. Einen Weg bzw. Pfad $v₀ … v_ℓ$ nennen wir auch einen Weg bzw. Pfad *von $v₀$ nach $v_ℓ$*.

  Die Bedingung $ℓ ≥ 3$ beim Kreis schließt aus, dass man eine Kante einfach hin und zurück durchläuft: Die Folge $v₀ v₁ v₀$ ist ein Zyklus der Länge 2, aber kein Kreis. Ein Kreis hat also mindestens die Länge 3.
]<wegpfadkreis>

#beispiel[
  Im Graphen aus @bspgraph sind enthalten:
  - der Weg $43123$ der Länge 4,
  - der Pfad $5431$ der Länge 3,
  - der Zyklus $123123431$ der Länge 8,
  - der Kreis $1231$ der Länge 3,
  - der Pfad $4$ der Länge 0.
]

#definition("zusammenhängend")[
  Ein Graph $G = (V,E)$ heißt *zusammenhängend*, falls es für alle $v,w ∈ V$ einen Pfad von $v$ nach $w$ gibt.
]

== Bäume

#definition[azyklisch][
  Ein Graph heißt *azyklisch*, wenn er keine Kreise hat.
]

#definition[Baum][
  Ein *Baum* ist ein zusammenhängender azyklischer Graph.
]

#definition[Blatt][
  Ein *Blatt* eines Baumes ist ein Knoten vom Grad 1.
]

#let baumKnoten = (
  "1": (0, 0.9),
  "2": (1.2, 0.9),
  "3": (0.6, 0),
  "4": (2.0, -0.3),
  "5": (3.1, 0.4),
)
#let baumKanten = (("1", "3"), ("2", "3"), ("3", "4"), ("4", "5"))

#abbildung(
  slides: 1,
  graphbild(baumKnoten, baumKanten, radius: 0.3),
  kind: image,
  caption: [Ein Baum mit den Blättern 1, 2 und 5.],
)
]

#if zeige(4) [
#kapitelstart(4)
#slidebreak()
= Aussagen und Beweise

== Aussagen und Formeln

#definition[Aussage][
  Eine *Aussage* ist ein formales oder sprachliches Gebilde, das entweder wahr oder falsch ist.
]

#uebung[
  Sind folgende Gebilde Aussagen?
  + $4 ∈ {2⋅n | n ∈ ℕ}$
  + $7 < 5$
  + Am 12.1.2042 regnet es in Stuttgart.
  + Hurrah!
  + $x < 5$
]

#loesung[
  + Ja (wahre Aussage).
  + Ja (falsche Aussage).
  + Ja. Wir wissen derzeit nicht, ob die Aussage wahr oder falsch ist.
  + Keine Aussage.
  + „$x < 5$“ ist eine _Aussageform_ und wird erst zu einer Aussage, wenn der Kontext dem Symbol $x$ eine Bedeutung verleiht. Solche Gebilde nennen wir gleich _Formeln_.
]

#bemerkung[„beliebig, aber fest“][
  In folgendem Zusammenhang ist „$x < 5$“ eine Aussage:
  #align(center, [Sei $x ∈ ℕ$ _beliebig, aber fest_. Gilt $x² < 25$, dann auch $x < 5$.])
  Die Floskel „beliebig, aber fest“ wird oft implizit mitgedacht. _Fest_ heißt: Im folgenden bezeichnet $x$ immer dieselbe Zahl, und „$x² < 25$“ sowie „$x < 5$“ sind Aussagen über diese Zahl. _Beliebig_ heißt: Wir wissen zunächst nichts über $x$, das folgende Argument muss jede möglichen Wert mitdenken. In diesem Sinne ist $x$ trotzdem eine Variable.
]

#definition[Formel][
  Eine *Formel* ist ein Gebilde, in dem *freie Variablen*#footnote[Nicht frei ist dagegen $n$ in der Aussage $4 ∈ {2⋅n | n ∈ ℕ}$ aus der vorherigen Übung: Die Mengenschreibweise legt fest, welche Werte $n$ durchläuft. Man sagt, $n$ ist dort *gebunden*. Weitere gebundene Variablen lernen wir mit den Quantoren kennen.] vorkommen dürfen, deren Werte durch die Formel selbst nicht festgelegt sind. Werden für die Variablen konkrete Werte eingesetzt, dann entsteht eine Aussage, die wahr oder falsch ist.

  Ausdrücke, die keinen Wahrheitswert bezeichnen, sondern andere Objekte (Zahl, Menge, Graph, …), heißen *Terme*.
]

#beispiel[
  Der Ausdruck „$2⋅x+1 ∈ A$“ ist eine Formel mit freien Variablen $x$ und $A$. Beispiele für Terme darin sind $2⋅x$, $2⋅x+1$ und $A$.
]

=== Formeln mit $∧, ∨, ¬, →, ↔$

#let ALF-tabelle = table(
    columns: 3,
    table.header[*Konzept*][*schreibe*][*sprich*],
    table.hline(y: 1),
    [Konjunktion], [$P ∧ Q$], [$P$ und $Q$],
    [Disjunktion], [$P ∨ Q$], [$P$ oder $Q$ (oder beides)],
    [Negation], [$¬P$], [nicht $P$],
    [Implikation], [$P → Q$], [wenn $P$, dann $Q$],
    [Äquivalenz], [$P ↔ Q$], [$P$ genau dann, wenn $Q$],
)

#definition(slides: "titel")[Elementaraussagen und aussagenlogische Formeln][
  Eine *aussagenlogische Formel* ist eine Formel, die aus Variablensymbolen, den aussagenlogischen Verknüpfungen $∧$, $∨$, $→$, $↔$, dem Negationssymbol $¬$ und, wenn nötig, Klammern besteht. Die Variablen heißen auch *Elementaraussagen* und können nur die Werte _wahr_ oder _falsch_ annehmen.
  Die Bedeutung der Symbole $∧$, $∨$, $→$, $↔$, $¬$ ist wie folgt:
  #ALF-tabelle
  Anmerkungen zur präzisen Bedeutung:
  / $P ∧ Q$: heißt _sowohl_ $P$ _als auch_ $Q$ sind wahr.
  / $P ∨ Q$: heißt $P$ ist wahr oder $Q$ ist wahr _oder beide sind wahr_.
  / $¬P$: heißt $P$ ist falsch.
  / $P → Q$: ist definiert als $¬P ∨ Q$. Insbesondere ist eine Implikation wahr, wenn die linke Seite falsch ist. Die Verwendung von „wenn-dann“ in der Alltagssprache unterscheidet sich hiervon teilweise. #footnote[
      Marie sagt „Wenn ich diesen Stein loslasse, dann fällt er nach oben“. Marie lässt den Stein nicht los. Ist Maries Aussage wahr? Ein Logiker, der an „$→$“ denkt, könnte zustimmen. Versteht man den Satz als „Wenn ich diesen Stein _losließe_, dann _fiele_ er nach oben“, dann ist der Satz falsch. Was dieser Satz formal bedeutet, ist nicht leicht zu fassen.
    ]
  / $P ↔ Q$: ist definiert als $(P → Q) ∧ (Q → P)$.
]<logischeVerknüpfungen>

#konvention(kurz: [$¬$ stark; $→, ↔$ schwach])[Bindungsstärke][
  Um Klammern zu sparen, vereinbaren wir: $¬$ bindet am stärksten, danach folgen $∧$ und $∨$, am schwächsten binden $→$ und $↔$. Zwischen $∧$ und $∨$ sowie zwischen $→$ und $↔$ legen wir keine Rangfolge fest und setzen immer Klammern. So bedeutet etwa
  $ ¬P ∧ Q → P ∨ ¬Q quad "dasselbe wie" quad ((¬P) ∧ Q) → (P ∨ (¬Q)). $
]<bindungsstaerke>

#definition[Wahrheitstabelle][
  Eine *Wahrheitstabelle* für eine aussagenlogische Formel stellt dar, wie sich der Wahrheitswert aus den Wahrheitswerten der Elementaraussagen ergibt. Wir schreiben dabei $0$ für „falsch“ und $1$ für „wahr“.
]

#abbildung(slides: 0, caption: [Wahrheitstabelle für $¬$.])[
  #table(
    columns: 2,
    table.header[*$P$*][*$¬P$*],
    table.hline(),
    table.vline(x: 1),
    [0], [1],
    [1], [0],
  )
]

#abbildung(slides: 0, caption: [Wahrheitstabelle für $∧,∨,→,↔$.])[
  #table(
    columns: 6,
    table.header[*$P$*][*$Q$*][*$P ∧ Q$*][*$P ∨ Q$*][*$P → Q$*][*$P ↔ Q$*],
    table.hline(),
    table.vline(x: 2),
    [0], [0], [0], [0], [1], [1],
    [0], [1], [0], [1], [1], [0],
    [1], [0], [0], [1], [0], [0],
    [1], [1], [1], [1], [1], [1],
  )
]<wahrheitstabelle-verknüpfungen>

#definition[Äquivalente Formeln][
  Zwei aussagenlogische Formeln heißen *äquivalent*, wenn sich für jede Belegung der Elementaraussagen mit Wahrheitswerten derselbe Wahrheitswert insgesamt ergibt (mit anderen Worten: wenn die Wahrheitstabellen übereinstimmen).#footnote[In einem späteren Kapitel wird es noch eine formalere Definition geben.]
]

#uebung[
  Weisen Sie durch Anfertigung einer Wahrheitstabelle nach, dass die Formeln $P ↔ Q$ und $(P ∧ Q) ∨ (¬P ∧ ¬Q)$ äquivalent sind.
]
#loesung[
  Die Wahrheitstabelle für $P ↔ Q$ haben wir schon. Die Wahrheitstabelle für die andere Formel erhalten wir Schritt für Schritt aus Wahrheitstabellen ihrer Teilformeln.

  #block(width: 110%)[
    #table(
      columns: 7,
      align: center,
      table.header[*$P$*][*$Q$*][*$P ∧ Q$*][*$¬P$*][*$¬Q$*][*$¬P ∧ ¬Q$*][*$(P ∧ Q) ∨ (¬P ∧ ¬Q)$*],
      table.hline(),
      table.vline(x: 2),
      [0], [0], [0], [1], [1], [1], [1],
      [0], [1], [0], [1], [0], [0], [0],
      [1], [0], [0], [0], [1], [0], [0],
      [1], [1], [1], [0], [0], [0], [1],
    )
  ]
  Da die Spalte für $P ↔ Q$ in @wahrheitstabelle-verknüpfungen und die Spalte für $(P ∧ Q) ∨ (¬P ∧ ¬Q)$ hier den gleichen Inhalt haben, sind beide Formeln äquivalent.
]

#uebung[
  Ein Zeuge beschuldigt Paul des Mordes. Wir betrachten die Elementaraussagen:
  / Z: Der Zeuge spricht die Wahrheit.
  / M: Paul ist der Mörder.
  / G: Paul muss ins Gefängnis.
  Formulieren Sie formale Aussagen, die folgenden Äußerungen möglichst nahekommen.
  + Paul beteuert: „Ich war's nicht.“
  + Der Staatsanwalt fordert: „Mörder müssen ins Gefängnis.“
  + Der Verteidiger fordert: „Wer unschuldig ist, wird freigesprochen.“
  + Journalist A schreibt: „Wenn der Zeuge die Wahrheit sagt, ist Paul der Mörder.“
  + Journalist B schreibt: „Wenn Paul unschuldig ist, hat der Zeuge gelogen.“
  + Journalist C schreibt: „Paul war der Mörder oder der Zeuge lügt.“
]

#loesung[
  + $¬M$
  + $M → G$
  + $¬M → ¬ G$. Diese Aussage ist äquivalent zu $G → M$: Nach Definition von „$→$“ bedeutet die erste dasselbe wie $¬¬M ∨ ¬G$, wegen $¬¬M ↔ M$ also dasselbe wie $M ∨ ¬G$. Die zweite bedeutet $¬G ∨ M$.
  + $Z → M$
  + $¬M → ¬Z$
  + $M ∨ ¬Z$

  Die letzten drei Aussagen sind äquivalent. Wir überlegen uns das formal in @kontraposition.
]

#uebung[
  Inwiefern „passt“ $∧$ zu $∩$ und $∨$ zu $∪$?
]
#loesung[
  Für beliebige Mengen $A$ und $B$ und jedes Objekt $x$ gilt
  $
    x ∈ A ∧ x ∈ B "genau dann, wenn" x ∈ A ∩ B\
    x ∈ A ∨ x ∈ B "genau dann, wenn" x ∈ A ∪ B.
  $
]

=== Formeln mit den Quantoren ∀ und ∃

#let quantorenTabelle = table(
    columns: 3,
    table.header[*Konzept*][*schreibe*][*sprich*],
    table.hline(y: 1),
    [Allquantor], [$∀x ∈ M: P$], [für _alle_ $x$ aus $M$ gilt $P$],
    [Existenzquantor], [$∃x ∈ M: P$], [für _mindestens ein_ $x$ aus $M$ gilt $P$],
    [], [$∃!x ∈ M: P$], [für _genau ein_ $x$ aus $M$ gilt $P$],
  )

#notation(slides: "titel")[Quantoren $∀,∃$][
  Ist $P$ eine Formel, in der die Variable $x$ (typischerweise) frei vorkommt, und $M$ eine Menge von Werten, die man sinnvoll für $x$ einsetzen kann, dann können wir folgende komplexere Formeln bilden.
  #quantorenTabelle
  Der Ausdruck $∀x ∈ M: P$ meint: Aus $P$ wird eine wahre Aussage, ganz egal welchen Wert aus $M$ man für $x$ einsetzt.
  Analog bedeutet $∃x ∈ M: P$, dass es mindestens ein Element in $M$ gibt, das, wenn man es für $x$ einsetzt, zu einer wahren Aussage führt. Die Variante "$∃!$" wird nur selten verwendet.

  Man sagt, die Variable $x$ wird durch den Quantor *gebunden* und ist entsprechend in der resultierenden Formel nicht mehr frei (der Quantor legt fest, wie die Variable mit Werten zu belegen ist).
]

#uebung[
  Sind folgende Aussagen wahr oder falsch?
  + $∃x ∈ ℕ: 4⋅x = 20$
  + $∃x ∈ ℕ: 4⋅x = 10$
  + $∃!x ∈ ℤ: x² = 25$
  + $∃x ∈ ℕ: ∀y ∈ ℕ: x > y$
  + $∀y ∈ ℕ: ∃x ∈ ℕ: x > y$
  + $∀x ∈ ℕ: ∃k ∈ ℕ: x = 2⋅k+1 ∨ x = 2⋅k$
]

#loesung[
  + Wahr, wähle $x = 5$.
  + Falsch, keine zulässige Wahl von $x$ ist möglich (beachte: 2,5 $∉ ℕ$).
  + Falsch, es gibt zwei zulässige Wahlen, nämlich $x = 5$ und $x = -5$.
  + Falsch, gesucht ist eine Zahl $x$, die größer ist als jede Zahl. Die gibt es nicht.
  + Wahr. Zu jeder Zahl $y$ lässt sich eine größere Zahl finden, etwa $x := y+1$.
  + Wahr. Für jedes ungerade $x$ gibt es ein $k$, um die linke Seite der Disjunktion zu erfüllen, für jedes gerade $x$ gibt es ein $k$, um die rechte Seite der Disjunktion zu erfüllen.
]

#bemerkung[
  Die vierte und die fünfte Aussage der vorherigen Übung zeigen, dass man einen Allquantor und einen Existenzquantor nicht vertauschen darf. Das ist auch in der Alltagssprache so: "Für jeden Topf gibt es einen passenden Deckel." ist etwas anderes als "Es gibt einen Deckel, der auf jeden Topf passt".
  Das ist eine häufige Fehlerquelle.
]<quantorenTauschen>

#uebung[Spitzfindigkeiten][
  Sind folgende Aussagen wahr oder falsch?
  + $∀x ∈ ℕ: 1+1=2$
  + $∃x ∈ ∅: 1+1=2$
  + $∀x ∈ ∅: 1+1=3$
]

#loesung[
  Das Eigentümliche an diesen Aussagen ist, dass $x$ nicht in der inneren Formel vorkommt und dass in 2 und 3 über die leere Menge quantifiziert wird. Man darf solche Formeln trotzdem bilden.
  + Wahr.
  + Falsch (es gibt kein $x$ in der leeren Menge).
  + Wahr ("alle" Elemente aus ∅, wovon es 0 gibt, erfüllen die Formel).
]


#uebung[
  Erstellen Sie Formeln, die folgende natürlichsprachliche Aussagen ausdrücken. Die Objekte, über die gesprochen wird, seien eine Zahl $x ∈ ℕ$, ein Graph $G = (V,E)$ und ein Knoten $v₀ ∈ V$. Diese dürfen frei in den Formeln vorkommen.
  + $x$ ist eine Primzahl
  + $G$ enthält einen Kreis der Länge 3.
  + $v₀$ hat mindestens zwei Nachbarn.
  + Jeder Knoten von $G$ hat mindestens einen Nachbarn.
  + $G$ ist vollständig.
  + $G$ hat einen Knoten, der zu allen anderen Knoten benachbart ist.
]<uebung-formeln>

#loesung[
  + $x > 1 ∧ ∀a ∈ ℕ : ∀b ∈ ℕ: x = a ⋅ b → (a = 1 ∨ b = 1)$
  + $∃u ∈ V: ∃v ∈ V: ∃w ∈ V: {u,v} ∈ E ∧ {v,w} ∈ E ∧ {u,w} ∈ E$
  + $∃w₁ ∈ V: ∃w₂ ∈ V: w₁ ≠ w₂ ∧ {v₀,w₁} ∈ E ∧ {v₀,w₂} ∈ E$
  + $∀v ∈ V: ∃w ∈ V: {v,w} ∈ E$
  + $∀v ∈ V: ∀w ∈ V: (v ≠ w → {v,w} ∈ E)$
  + $∃v ∈ V: ∀w ∈ V: (v ≠ w → {v,w} ∈ E)$

  Zu 2: Dass die drei Knoten paarweise verschieden sind, muss nicht gefordert werden. Kanten sind zweielementige Mengen, aus ${u,v} ∈ E$ folgt also bereits $u ≠ v$.

  Zu 5 und 6: Die Bedingung $v ≠ w$ ist dagegen nötig, denn ${v,v}$ ist keine Kante. Ohne sie wären die Formeln für jeden Graphen falsch.

  Zu 3, 4, 5, 6: Mit der Notation $deg(v)$ für Knotengrade lassen sich kompaktere äquivalente Formeln finden.
]

=== Rechenregeln für Quantoren und Negation

#skript[
  Folgende Regeln benutzen wir im Rest der Vorlesung ständig, teils ohne sie zu erwähnen. Besonders wichtig ist es, eine Aussage negieren zu können.
]

#satz[Doppelnegation][
  $¬(¬P)$ ist äquivalent zu $P$.
]

#satz[De-Morgansche Regeln][
  Für alle Aussagen $P$ und $Q$ gilt:
  - $¬(P ∧ Q)$ ist äquivalent zu $¬P ∨ ¬Q$.
  - $¬(P ∨ Q)$ ist äquivalent zu $¬P ∧ ¬Q$.
  Allgemeiner gilt für alle $n ∈ ℕ⁺$ und Aussagen $P₁,…,P_n$:
  - $¬(P₁ ∧ P₂ ∧ … ∧ P_n)$ ist äquivalent zu $¬P₁ ∨ ¬P₂ ∨ … ∨ ¬P_n$.
  - $¬(P₁ ∨ P₂ ∨ … ∨ P_n)$ ist äquivalent zu $¬P₁ ∧ ¬P₂ ∧ … ∧ ¬P_n$.

]

#begründung[
  Für den Fall mit zwei Aussagen ist die Äquivalenz leicht mit einer Wahrheitstabelle überprüfbar.
  Für den allgemeinen Fall geben wir nur die Intuition an:

  Eine Konjunktion $A ∧ B ∧ C ∧ …$ ("der Mörder ist alt und bärtig und charismatisch und …") ist genau dann falsch, wenn mindestens eine der beteiligten Aussagen falsch ist, also wenn $¬A ∨ ¬B ∨ ¬C ∨ …$ gilt.

  Eine Disjunktion $A ∨ B ∨ C ∨ …$ ("der Mörder war Alice oder Bob oder Carol oder …") ist genau dann falsch, wenn keine der genannten Möglichkeiten zutrifft, also wenn $¬A ∧ ¬B ∧ ¬C ∧ …$ gilt.
]

#bemerkung(slides: 1)[De-Morgan in Worten][
  Beim Negieren einer Konjunktion oder Disjunktion wird die Negation auf alle Teilformeln in der Klammer angewendet, und $∧$ und $∨$ vertauschen ihre Rollen.
]

#satz[Kontraposition][
  $P → Q$ ist äquivalent zu $¬Q → ¬P$.
]<kontraposition>

#beweis[
  Nach Definition von „$→$“ ist $¬Q → ¬P$ dasselbe wie $¬(¬Q) ∨ ¬P$. Nach dem Satz über die Doppelnegation ist das äquivalent zu $Q ∨ ¬P$. Weil es bei $∨$ nicht auf die Reihenfolge ankommt, ist das äquivalent zu $¬P ∨ Q$, was nach Definition von „$→$“ dasselbe ist wie $P → Q$.
]

#bemerkung(slides: 1)[
  Achtung: $P → Q$ ist _nicht_ äquivalent zu $Q → P$.
  #skript[Beispiel: „Wenn es regnet, ist die Straße nass“ ist etwas anderes als „Wenn die Straße nass ist, regnet es“.]
]

#satz[
  $¬(P → Q)$ ist äquivalent zu $P ∧ ¬Q$.
]

#beweis[
  Nach Definition von „$→$“ ist $¬(P → Q)$ dasselbe wie $¬(¬P ∨ Q)$. Nach der zweiten de-Morganschen Regel ist das äquivalent zu $¬(¬P) ∧ ¬Q$ und nach dem Satz über die Doppelnegation zu $P ∧ ¬Q$.
]

#satz[
  Sei $P$ eine Formel und seien $A, B, M$ Mengen. Dann gilt:
  + $¬ ∀x ∈ M: P$ ist äquivalent zu $∃x ∈ M: ¬ P$
  + $¬ ∃x ∈ M: P$ ist äquivalent zu $∀x ∈ M: ¬ P$
  + $∃x ∈ A: ∃y ∈ B: P$ ist äquivalent zu $∃y ∈ B: ∃x ∈ A: P$
  + $∀x ∈ A: ∀y ∈ B: P$ ist äquivalent zu $∀y ∈ B: ∀x ∈ A: P$
]

#beweis[
  + Eine Allaussage ist falsch genau dann, wenn es ein _Gegenbeispiel_ gibt: _"Alle Studenten bestehen die Prüfung" ist falsch genau dann, wenn es einen Studenten gibt, der die Prüfung nicht besteht._
  + Eine Existenzaussage ist falsch genau dann, wenn für alle Kandidaten die Aussage falsch ist. _"Es gibt einen Studenten, der die Prüfung besteht" ist falsch genau dann, wenn alle Studenten die Prüfung nicht bestehen._
  + Beide Formeln besagen, dass es ein $x ∈ A$ und ein $y ∈ B$ gibt, sodass $P$ wahr wird. Auf die Reihenfolge, in der man die Elemente festlegt, kommt es dabei nicht an.
  + Beide Formeln besagen, dass für jede Kombination aus einem $x ∈ A$ und einem $y ∈ B$ die Formel $P$ wahr wird. Die Reihenfolge der Festlegung ist wieder egal. $qedhere$
]

#notation(slides: 1)[Zusammenfassen gleichartiger Quantoren][
  - man schreibt $∃x₁,x₂ ∈ V: …$ für $∃x₁ ∈ V: ∃x₂ ∈ V: …$
  - man schreibt $∀x₁,x₂ ∈ V: …$ für $∀x₁ ∈ V: ∀x₂ ∈ V: …$
]

#uebung[
  Negieren Sie die Aussagen aus @uebung-formeln und formulieren Sie die Negation auch natürlichsprachlich.
]

#loesung[
  Wir ziehen die Negation jeweils mit den obigen Regeln nach innen.
  + $x ≤ 1 ∨ ∃a,b ∈ ℕ: x = a ⋅ b ∧ a ≠ 1 ∧ b ≠ 1$ \
    „$x$ ist höchstens 1 oder lässt sich als Produkt zweier Zahlen schreiben, von denen keine 1 ist.“
  + $∀u,v,w ∈ V: {u,v} ∉ E ∨ {v,w} ∉ E ∨ {u,w} ∉ E$ \
    „Unter je drei Knoten fehlt mindestens eine der drei Kanten.“
  + $∀w₁,w₂ ∈ V: w₁ = w₂ ∨ {v₀,w₁} ∉ E ∨ {v₀,w₂} ∉ E$ \
    „$v₀$ hat höchstens einen Nachbarn.“
  + $∃v ∈ V: ∀w ∈ V: {v,w} ∉ E$ \
    „$G$ hat einen isolierten Knoten.“
  + $∃v,w ∈ V: v ≠ w ∧ {v,w} ∉ E$ \
    „Es gibt zwei verschiedene Knoten, die nicht benachbart sind.“
  + $∀v ∈ V: ∃w ∈ V: v ≠ w ∧ {v,w} ∉ E$ \
    „Zu jedem Knoten gibt es einen anderen Knoten, der nicht sein Nachbar ist.“
]

== Beweise

#definition[Beweis][
  Ein *Beweis* einer Behauptung ist ein Text in natürlicher Sprache, gemischt mit Formeln. Er begründet die Behauptung lückenlos und für den (menschlichen) Leser nachvollziehbar.#footnote[Was _lückenlos_ und _nachvollziehbar_ bedeutet, könnte davon abhängen für wen der Beweis gedacht ist, z.B. Erstsemester oder ausgebildete Mathematiker.]
  Jeder Schritt darf sich stützen auf
  - Voraussetzungen bzw. getroffene Annahmen,
  - Definitionen,
  - bereits bewiesene Aussagen, und
  - Schlüsse, die als offensichtlich gelten dürfen.
]

#bemerkung(slides: "titel")[Formaler Beweis][
  Ein *formaler Beweis* besteht aus einer Folge von
  Formeln, die jeweils Axiome sind oder durch feste Schlussregeln aus vorherigen Formeln
  entstehen. Ob ein Text ein formaler Beweis ist, kann mechanisch überprüft werden.
  Formale Beweise sind meist erheblich länger und für Menschen weniger erhellend als Beweise in natürlicher Sprache.

  Formale Beweise haben deutlich an Wichtigkeit gewonnen, weil KI-Systeme gut darin geworden sind sie zu schreiben, zum Beispiel in der Sprache #link("https://lean-lang.org/", "Lean").

  In dieser Vorlesung diskutieren wir kein Axiomensystem und führen keine formalen Beweise.
]

#notation[Implikation und Äquivalenz][
  Seien $A$ und $B$ Formeln. Wir schreiben
  $ A ⇒ B, $
  gesprochen „aus $A$ folgt $B$“, für die Behauptung: Bei _jeder Belegung der
  vorkommenden Variablen_, bei der $A$ wahr ist, ist auch $B$ wahr.

  Wir schreiben $A ⇔ B$, wenn sowohl $A ⇒ B$ als auch $B ⇒ A$ gilt und nennen $A$ und $B$ *äquivalent*. Die Gegenteile sind $arrow.r.double.not$ und $arrow.l.r.double.not$.
]

#beispiel[
  Sei $x ∈ ℕ$ eine Variable.
  - Es gilt $x > 2 ⇒ x > 1$, denn jede Zahl größer als 2 ist größer als 1.
  - Es gilt $x > 1 arrow.r.double.not x > 2$: Für $x := 2$ ist die linke Seite wahr und die
    rechte falsch.
  - Die Formel $x > 1 → x > 2$ ist dagegen nicht einfach falsch: Für $x := 1$ ist sie
    wahr, für $x := 2$ ist sie falsch.
  - „$A ⇒ B$“ ist gleichbedeutend mit „$A → B$ ist _allgemeingültig_ (d.h. bei jeder Belegung der vorkommenden Variablen wahr)“.
]

#bemerkung(slides: "titel")[Weitere Unterschiede zwischen $→$ und $⇒$][
  Die Unterschiede zwischen $→$ und $⇒$ sind subtil und manche Autoren verwenden $⇒$ für beide Bedeutungen.
  - $A → B$ ist eine Formel (mit Teilformeln $A$ und $B$), während $A ⇒ B$ eine Aussage _über_ die Formeln $A$ und $B$ ist.
  - Wir verwenden die Schreibweise $A ⇒ B ⇒ C$ um auszudrücken, dass beide Folgerungen $A ⇒ B$ und $B ⇒ C$ gelten. Für $→$ ist der analoge Ausdruck nicht gebräuchlich. Schlimmer noch: $(A → B) → C$ und $A → (B → C)$ sind nicht äquivalent und beide sind nicht äquivalent zu $(A → B) ∧ (B → C)$.
]

== Beweistechniken

#technik[Beweisstruktur aus Formelstruktur][
  Will man eine Formel beweisen, so kann man sich oft an ihrer Struktur orientieren:

  #table(
    columns: 2,
    [zu zeigen], [Beweisstruktur],
    table.hline(),
    [$∀x ∈ M: F$], [Führe eine Variable $x ∈ M$ ein und beweise $F$ (ohne weitere Annahmen über $x$ zu treffen).],
    [$A ⊆ B$],[Führe eine Variable $x ∈ A$ ein. Beweise $x ∈ B$.],
    [$∃x ∈ M: F$],
    [Definiere $x$ „geschickt“, oft in Abhängigkeit anderer Variablen. Beweise dann, dass für diese Wahl von $x$ sowohl $x ∈ M$ als auch $F$ gelten.],
    [$F ∧ G$], [Beweise $F$ und beweise $G$.],
    [$F → G$], [Triff $F$ als Annahme. Beweise dann $G$.],
    [$F ↔ G$], [Zeige $F → G$ und $G → F$.],
    [$F ∨ G$],
    [Verwende, dass $F ∨ G$ und $¬F → G$ äquivalent sind (alternativ auch $¬G → F$). Verwende dann die Technik für die Implikation.],
    [$¬F$], [Negation „reinziehen“ oder Beweis durch Widerspruch (siehe unten).],
  )
]

#technik[Dekonstruktion von Annahmen][
  Hat man eine Formel als _Annahme_ gegeben, so gibt ihre Struktur vor, wie man sie verwenden kann.

  #table(
    columns: 2,
    [Annahme], [Verwendung],
    table.hline(),
    [$∀x ∈ M: F$], [Ist bereits ein $x ∈ M$ gegeben, so darf angenommen werden, dass für dieses $x$ auch $F$ gilt.],
    [$∃x ∈ M: F$], [Wir dürfen eine neue Variable $x ∈ M$ einführen und annehmen, dass $F$ für $x$ gilt.],
    [$F ∧ G$], [Wir dürfen sowohl $F$ als auch $G$ annehmen.],
    [$F → G$], [Gelingt es uns, $F$ zu beweisen, so dürfen wir anschließend $G$ annehmen.],
    [$F ∨ G$],
    [Fallunterscheidung: Zeige die Behauptung einmal unter der zusätzlichen Annahme $F$ und einmal unter der zusätzlichen Annahme $G$ (siehe unten).],
  )
]

#skript[
  Die obigen Tabellen sind nicht vollständig.
  Im Folgenden lernen wir zusätzliche Argumentationsmuster kennen, die in vielen Beweisen nützlich sind. Das Finden eines Beweises bleibt dennoch eine kreative Aufgabe: Oft ist eine Idee nötig, die sich aus der Struktur der Aussage allein nicht ablesen lässt.
]

=== Einschub: Summen- und Produktzeichen

#notation(kurz: [$sum$, $product$])[Summen- und Produktzeichen][
  Ist $I$ eine Indexmenge und ist für jedes $i ∈ I$ eine Zahl $a_i$ definiert, so schreiben wir
  $
        sum_(i ∈ I) & a_i "für die Summe dieser Zahlen und" \
    product_(i ∈ I) & a_i "für das Produkt dieser Zahlen."
  $
  Ist $I = {k, k+1, …, ℓ}$, so schreiben wir alternativ $sum_(i = k)^ℓ a_i "bzw." product_(i = k)^ℓ a_i$.
]

#beispiel[
  $sum_(i∈{3,4,5}) i² = sum_(i=3)^5 i² = 9 + 16 + 25 = 50$.
]

#notation(slides: "titel")[Leere Summe, leeres Produkt][
  Wir vereinbaren $sum_(i ∈ ∅) a_i = 0$ und $product_(i ∈ ∅) a_i = 1$. So ist sichergestellt, dass für disjunkte (möglicherweise leere) Mengen $I$ und $J$ gilt:
  $
    sum_(i ∈ I) a_i + sum_(i ∈ J) a_i = sum_(i ∈ I ∪ J) a_i quad "sowie" quad product_(i ∈ I) a_i ⋅ product_(i ∈ J) a_i = product_(i ∈ I ∪ J) a_i.
  $
]<leeresProdukt>

=== Doppeltes Abzählen

#technik[Doppeltes Abzählen][
  Wir wollen eine Gleichung $a = b$ beweisen. Wir definieren dazu eine Menge $X$ „geschickt“ und zählen ihre Elemente auf zwei Weisen. Ergibt die eine Zählung $|X| = a$ und die andere $|X| = b$, so folgt $a = b$.
]<doppeltesAbzählen>

#satz[Handschlaglemma][
  Sei $G = (V,E)$ ein Graph. Dann gilt
  $ sum_(v ∈ V) deg(v) = 2 ⋅ |E|. $
]<handschlaglemma>

#beweis[
  Sei $X$ die Menge der „Kantenenden“. Einerseits hat jede Kante in $E$ genau zwei Enden, also gilt $|X| = 2⋅|E|$. Andererseits ist jedes Kantenende einem Knoten zugeordnet und die Anzahl der Kantenenden, die einem Knoten $v ∈ V$ zugeordnet sind, ist genau $deg(v)$. Summation über alle Knoten ergibt daher $|X| = sum_(v ∈ V) deg(v)$. Somit ergibt sich die Behauptung nach @doppeltesAbzählen.
]

#bemerkung[Der Name „Handschlaglemma“][
  Auf einer Party schütteln sich einige der Anwesenden die Hände. Zählt man für jede Person, wie viele Hände sie geschüttelt hat, und addiert diese Zahlen, so erhält man das Doppelte der Anzahl der Handschläge. Das Handschlaglemma ist genau diese Aussage für den Graphen, dessen Knoten die Anwesenden sind und dessen Kanten die Handschläge.
]

=== Beweis durch Widerspruch und indirekter Beweis

#technik[Beweis durch Widerspruch][
  Wir wollen eine Aussage $A$ beweisen. Wir nehmen $¬A$ an und leiten einen Widerspruch her. Dann folgt $A$.
]<beweisDurchWiderspruch>

#uebung[
  Zeigen Sie: Es gibt keinen Graphen mit genau 7 Knoten, in dem jeder Knoten Grad 3 hat.
]

#loesung[Beweis durch Widerspruch][
  Die zu beweisende Aussage lässt sich so formulieren:#footnote[Die Schreibweise „$∃"Graph" G = (V,E)$:“ weicht von der Form „$∃ x ∈ M$“ ab, weil es die „Menge aller Graphen“ nicht gibt. Der Quantor funktioniert aber genauso.]
  $
    ¬∃"Graph" G = (V,E): (∀v ∈ V: deg(v) = 3) ∧ |V| = 7.
  $
  Wir nehmen das Gegenteil an. Dann gibt es also einen Graphen $G = (V,E)$, für den gilt:
  $
    (∀v ∈ V: deg(v) = 3) "und" |V| = 7.
  $
  Wir wenden das Handschlaglemma (@handschlaglemma) auf $G$ an und rechnen:
  $
    2⋅|E| = sum_(v ∈ V) deg(v) = sum_(v ∈ V) 3 = |V|⋅3 = 7⋅3 = 21.
  $
  Das kann nicht stimmen, da $2⋅|E|$ gerade ist, 21 dagegen ungerade. Dieser Widerspruch zeigt, dass die Annahme falsch gewesen sein muss. Somit ergibt sich die Behauptung nach @beweisDurchWiderspruch.
]

#bemerkung[Es geht meist ohne Widerspruch][
  In der Regel ist es nicht schwierig, einen Widerspruchsbeweis so umzuschreiben, dass kein expliziter Widerspruch auftaucht.
]

#loesung[Direkter Beweis][
  Wieder ist zu zeigen (kurz „z.Z.“):
  $ "z.Z.:" ¬∃"Graph" G = (V,E): (∀v ∈ V: deg(v) = 3) ∧ |V| = 7 $
  Wir ziehen die Negation nach innen:
  $ "z.Z.:" ∀"Graph" G = (V,E): ¬((∀v ∈ V: deg(v) = 3) ∧ |V| = 7) $
  Sei also $G = (V,E)$ ein beliebiger Graph. Wir müssen für diesen Graphen zeigen:
  $ "z.Z.:" ¬((∀v ∈ V: deg(v) = 3) ∧ |V| = 7) $
  Nach der Regel von de Morgan ist das äquivalent zu
  $ "z.Z.:" ¬(∀v ∈ V: deg(v) = 3) ∨ |V| ≠ 7 $
  und nach Definition von $→$ äquivalent zu
  $ "z.Z.:" (∀v ∈ V: deg(v) = 3) → |V| ≠ 7. $
  Um eine Implikation zu zeigen, nehmen wir an, dass die linke Seite gilt, und zeigen die rechte Seite. Wir nehmen also $∀v ∈ V: deg(v) = 3$ an und es ist $|V| ≠ 7$ zu zeigen. Dann ergibt sich nach dem Handschlaglemma (@handschlaglemma):
  $ 2⋅|E| = sum_(v ∈ V) deg(v) = sum_(v ∈ V) 3 = |V|⋅3. $
  Die linke Seite ist gerade, also ist auch $|V|⋅3$ gerade. Weil 3 ungerade ist, muss $|V|$ gerade sein. Damit folgt $|V| ≠ 7$ wie behauptet.
]

#technik[Indirekter Beweis][
  Wir wollen eine Implikation $A ⇒ B$ beweisen. Wir zeigen stattdessen die *Kontraposition* $¬B ⇒ ¬A$. Dann folgt $A ⇒ B$.
]<indirekterBeweis>

#bemerkung[
  Im Grunde nutzen wir hier @kontraposition.
]

#satz[
  Sei $n ∈ ℕ$. Es gilt die Implikation „$n²$ ist gerade“ $⇒$ „$n$ ist gerade“.
]

#beweis[
  Wir zeigen die Kontraposition „$n$ ist ungerade“ $⇒$ „$n²$ ist ungerade“.

  Sei also $n$ ungerade. Dann gilt $n = 2k+1$ für ein $k ∈ ℕ$. Somit
  $ n² = (2k+1)² = 4k² + 4k + 1 = 2⋅(2k²+2k) + 1, $
  also ist $n²$ ungerade. Nach @indirekterBeweis folgt die behauptete Implikation.
]

#bemerkung[
  Hier lohnt sich die Kontraposition, weil „$n$ ist ungerade“ eine leichter zu verwendende Annahme ist als „$n²$ ist gerade“.
]

=== Fallunterscheidung

#technik[Fallunterscheidung][
  Wir wollen eine Aussage $A$ zeigen. Dazu wählen wir Aussagen $F₁,F₂,…,F_k$ für ein $k ∈ ℕ⁺$, die *Fälle*, und zeigen einzeln
  $ F₁ ⇒ A, quad F₂ ⇒ A, quad …, quad F_k ⇒ A. $
  Zudem überprüfen wir, dass die Fälle *erschöpfend* sind, dass also $F₁ ∨ F₂ ∨ … ∨ F_k$ gilt. Dann folgt $A$.
]<fallunterscheidung>

#uebung[Sei $n ∈ ℕ$. Dann endet die Dezimaldarstellung von $n²$ auf 0, 1, 4, 5, 6 oder 9.]

#loesung[
  Sei $n ∈ ℕ$ beliebig. Sei $j ∈ {0,1,…,9}$ die letzte Ziffer von $n$. Dann gilt $n = 10⋅a + j$ für ein $a ∈ ℕ$. Ferner gilt:
  $ n² = 100⋅a² + 20⋅a⋅j + j² = 10⋅(10⋅a² + 2⋅a⋅j) + j². $
  Die letzte Ziffer von $n²$ ist also die letzte Ziffer von $j²$.

  Die Fälle $j = 0$, $j = 1$, …, $j = 9$ sind erschöpfend. Wir gehen sie durch:
  #table(
    columns: 11,
    [$j$], [0], [1], [2], [3], [4], [5], [6], [7], [8], [9],
    table.hline(),
    table.vline(x: 1),
    [letzte Ziffer von $j²$], [0], [1], [4], [9], [6], [5], [6], [9], [4], [1],
  )
  In jedem der zehn Fälle endet $j²$ (und damit $n²$) auf 0, 1, 4, 5, 6 oder 9 wie behauptet.
]

=== Schubfachprinzip

#technik[Schubfachprinzip][
  Gegeben seien eine endliche Indexmenge $I$, eine endliche Wertemenge $M$ und für jedes $i ∈ I$ ein Element $x_i ∈ M$. Wir wollen zeigen, dass eine Dopplung auftritt, also $∃i,j ∈ I: i ≠ j ∧ x_i = x_j$. Dafür genügt es zu zeigen, dass $|I| > |M|$.
]<schubfachprinzip>

#bemerkung[Zum Namen][
  Eine anschauliche Formulierung ist: Wenn man Objekte auf Schubfächer verteilt und es mehr Objekte als Schubfächer gibt, dann gibt es ein Schubfach, in dem mindestens zwei Objekte landen.

  Der englische Name ist _pigeonhole principle_; dort stellt man sich Tauben vor, die sich in die Löcher eines Taubenschlags setzen.
]

#satz[
  Sei $G = (V,E)$ ein Graph mit $|V| ≥ 2$. Dann gibt es zwei verschiedene Knoten gleichen Grades.
]

#beweis[
  Jeder Knoten hat höchstens $n-1$ Nachbarn, die möglichen Grade sind also $0,1,…,n-1$. Da es ebenso viele Knoten wie mögliche Grade gibt, genügt das Schubfachprinzip zunächst noch nicht. Eine Fallunterscheidung hilft weiter. In beiden Fällen wenden wir das Schubfachprinzip mit der Indexmenge $I = V$ und den Werten $x_v = deg(v)$ an; nur die Wertemenge $M$ ist verschieden.
  / Fall 1\: Kein Knoten von $G$ hat Grad $n-1$.: Für die Knoten aus $V$ kommen also nur Grade aus $M := {0,1,…,n-2}$ in Frage. Weil $|V| = n > n-1 = |M|$ gilt, haben nach dem Schubfachprinzip zwei verschiedene Knoten den gleichen Grad.
  / Fall 2\: Mindestens ein Knoten von $G$ hat Grad $n-1$.: Ein solcher Knoten ist zu allen anderen Knoten benachbart. Jeder andere Knoten hat also mindestens Grad 1, und wegen $n ≥ 2$ hat auch der Knoten selbst Grad $n-1 ≥ 1$. Es gibt also keinen Knoten von Grad $0$, und für die Knoten aus $V$ kommen nur Grade aus $M := {1,…,n-1}$ in Frage. Weil $|V| = n > n-1 = |M|$ gilt, haben nach dem Schubfachprinzip zwei verschiedene Knoten den gleichen Grad.#qedhere
]

=== Extremalprinzip

#technik[Extremalprinzip][
  Gegeben sei eine nichtleere Menge $M$. Anstatt ein beliebiges Objekt $x ∈ M$ zu betrachten, lohnt es sich zuweilen, ein extremales Objekt zu betrachten; z.B. das kleinste, größte oder längste. Ein solches Objekt hat oft nützliche Eigenschaften.#footnote[Für potentiell unendliche $M$ ist Vorsicht geboten. So hat eine nichtleere Menge $M ⊆ ℕ$ nur dann ein größtes Element, wenn $M$ endlich ist (garantiert aber ein kleinstes Element).]
]<extremalprinzip>

#lemma[Weg $⇒$ Pfad][
  Sei $G = (V,E)$ ein Graph und seien $u,v ∈ V$, sodass es einen Weg von $u$ nach $v$ gibt. Dann gibt es auch einen Pfad von $u$ nach $v$.
]<wegPfad>

#beweis[
  Sei $M$ die Menge der Längen der Wege von $u$ nach $v$. Weil $M ≠ ∅$ ist, gibt es nach dem Extremalprinzip ein kleinstes Element von $M$. Entsprechend gibt es einen kürzesten Weg von $u$ nach $v$. Wir zeigen, dass dieser Weg ein Pfad ist.

  Wir nehmen zum Widerspruch an, dies sei nicht der Fall. Dann gibt es einen Knoten $w ∈ V$, der mindestens zweimal auf dem Weg vorkommt, das heißt, der Weg hat die Form $u … w … w … v$. Wenn wir das Zwischenstück $w … w$ durch $w$ ersetzen, erhalten wir einen kürzeren Weg von $u$ nach $v$. Das widerspricht der Wahl des Weges. Also ist der kürzeste Weg von $u$ nach $v$ ein Pfad.
]

#lemma[Bäume haben Blätter][
  Jeder Baum mit mindestens einer Kante hat mindestens zwei Blätter.
]<blattlemma>

#beweis[
  Sei $G = (V,E)$ ein Baum mit mindestens einer Kante. Ein Pfad in $G$ hat Länge höchstens $n-1$ (jeder Knoten darf nur einmal vorkommen), also gibt es eine _größte_ Länge $ℓ$ eines Pfades in $G$ (hier verwenden wir das Extremalprinzip). Sei $v₀ v₁ … v_ℓ$ ein Pfad dieser Länge. Wegen $E ≠ ∅$ gilt $ℓ ≥ 1$ und insbesondere $v₀ ≠ v_ℓ$.

  Wir behaupten, dass $v₀$ und $v_ℓ$ Blätter sind. Wir zeigen das für $v₀$, für $v_ℓ$ folgt es analog.
  $ "z.Z.:" deg(v₀) = 1 $
  Weil $v₀$ zu $v₁$ benachbart ist, gilt $deg(v₀) ≥ 1$. Wir führen die Annahme $deg(v₀) ≥ 2$ zu einem Widerspruch.
  Nach Annahme gibt es also $u ∈ V$ mit $u ≠ v₁$ und ${v₀,u} ∈ E$.
  / Fall 1\: $u$ kommt im Pfad nicht vor.: Dann sind die Knoten $u v₀ v₁ … v_ℓ$ paarweise verschieden und je zwei aufeinanderfolgende benachbart. Also ist $u v₀ … v_ℓ$ ein Pfad der Länge $ℓ+1$. Das widerspricht der Wahl von $v₀ … v_ℓ$ als längstem Pfad.
  / Fall 2\: $u$ kommt im Pfad vor.: Wegen $u ∉ {v₀,v₁}$ gilt $u = v_j$ für ein $j ≥ 2$. Die Folge $v₀ v₁ … v_j v₀$ hat dann mindestens vier Folgeglieder und ist ein Kreis. Damit ist $G$ nicht azyklisch. Das widerspricht der Annahme, dass $G$ ein Baum ist.

  Beide Fälle sind unmöglich, also gilt $deg(v₀) = 1$.
]

=== Vollständige Induktion

#skript[
  Wir betrachten nun Aussagen, die für alle (oder fast alle) natürlichen Zahlen gelten sollen. Dafür gibt es eine eigene Beweistechnik.
]
// bilder/Dominoes_falling.jpg
//   „Dominoes falling.jpg“ von Kurt:S, 12.10.2015, Original 6016×4000
//   https://commons.wikimedia.org/wiki/File:Dominoes_falling.jpg
//   ursprünglich https://www.flickr.com/photos/testlab/21496317363/
//   Lizenz: CC BY 2.0 (Namensnennung nötig, kein Share-alike)
//   Bearbeitet: auf 1920 px Breite verkleinert

#let credits(content) = text(size: 0.8em, fill: gray, content)

#abbildung(slides: 1, caption: [
  Die Anschauung zur vollständigen Induktion: Der erste Stein fällt nach Induktionsanfang. Der Induktionsschritt garantiert, dass mit jedem fallenden Stein der folgende Stein ebenfalls fällt.\
  #credits[Foto: Kurt:S, #link("https://commons.wikimedia.org/wiki/File:Dominoes_falling.jpg")[Wikimedia Commons], CC BY 2.0.]
])[#image("bilder/Dominoes_falling.jpg", width: 50%)]<domino>

#technik[Vollständige Induktion][
  Für jedes $n ∈ ℕ$ sei $A(n)$ eine Aussage und sei $n₀ ∈ ℕ$ ein *Startwert*. Wir wollen zeigen, dass $A(n)$ für alle $n ≥ n₀$ gilt. Dazu zeigen wir zwei Dinge:

  / $quad$ Induktionsanfang (IA): $A(n₀)$ gilt.
  / $quad$ Induktionsschritt (IS): Für jedes $n ≥ n₀$ gilt $A(n) ⇒ A(n+1)$.

  Dann folgt $A(n)$ für alle $n ≥ n₀$. Die im Induktionsschritt verwendete Annahme $A(n)$ heißt *Induktionsvoraussetzung (IV)*.
]<induktion>


#bemerkung[Beweisschema][
  Induktionsbeweise schreibt man nach einem mehr oder minder festen Muster auf. Man benennt _Induktionsanfang_ (IA) und _Induktionsschritt_ (IS) explizit als solche. Der Induktionsschritt ist die Implikation $A(n) ⇒ A(n+1)$. Er beginnt daher mit „Sei $n ≥ n₀$ beliebig, aber fest.“ und der Annahme, dass $A(n)$ gilt. Diese Annahme markiert man als _Induktionsvoraussetzung_ (IV). Danach folgt das Argument für $A(n+1)$.
]

#satz(kurz: [$sum_(i=1)^n (2i-1) = n²$])[
  Für jedes $n ∈ ℕ⁺$ ist die Summe der ersten $n$ ungeraden Zahlen gleich $n²$. Als Formel:
  $ ∀n ∈ ℕ⁺: sum_(i=1)^n (2i-1) = 1 + 3 + 5 + … + (2n-1) = n². $
]<ungeradeSumme>

#abbildung(slides: 0, caption: [
  Die ersten $n$ ungeraden Zahlen setzen sich zu einem $n × n$-Quadrat zusammen: Der $k$-te Winkel besteht aus $2k-1$ Feldern.
])[#quadratbild()]

#beweis[
  Induktion über $n$ mit Startwert $n₀ = 1$.

  / IA: Für $n = 1$ gilt $sum_(i=1)^1 (2i-1) = 1 = 1²$. ✓
  / IS: Sei $n ≥ 1$ beliebig, aber fest. Es gelte $sum_(i=1)^(n) (2i-1) = n²$ (IV). Zu zeigen ist $sum_(i=1)^(n+1) (2i-1) = (n+1)²$. Tatsächlich gilt:
  $
    sum_(i=1)^(n+1) (2i-1) & = sum_(i=1)^n (2i-1) + (2(n+1)-1) \
                           & =^"(IV)" n² + 2n + 1 = (n+1)². qedhere
  $
]

#bemerkung[impliziter Startwert][
  Da der Startwert aus dem Induktionsanfang hervorgeht, muss man ihn nicht explizit erwähnen.
]

#bemerkung(slides: "titel")[$n-1 ⇝ n$ statt $n ⇝ n+1$][
  Manchmal ist es bequemer, im Induktionsschritt $A(n)$ aus $A(n-1)$ herzuleiten (für alle $n > n₀$), anstatt $A(n+1)$ aus $A(n)$ herzuleiten (für alle $n ≥ n₀$).
]

#uebung[Gaußsche Summenformel][
  Zeigen Sie durch vollständige Induktion: Für jedes $n ∈ ℕ⁺$ gilt $sum_(i=1)^n i = (n ⋅ (n+1))/2$.
]<gaussformel>

#loesung[
  Induktion über $n$ mit Schritten der Form "$n-1 ⇝ n$".

  / IA: Für $n = 1$ ist $sum_(i=1)^1 i = 1 = (1 ⋅ 2)/2$. ✓
  / IS: Sei $n > 1$ beliebig, aber fest. Es gelte $sum_(i=1)^(n-1) i = ((n-1) ⋅ n)/2$ (IV). Zu zeigen ist $sum_(i=1)^n i = (n ⋅ (n+1))/2$. Tatsächlich gilt:
  $ sum_(i=1)^n i &= sum_(i=1)^(n-1) i + n =^"(IV)" ((n-1) ⋅ n)/2 + n
                   = (n² - n + 2n)/2
                   = (n ⋅ (n+1))/2. $
]

#bemerkung[
  @ungeradeSumme und @gaussformel gelten auch für $n = 0$. Man kann für die Induktion den Startwert $n₀ = 0$ wählen. Dann kommen leere Summen vor (siehe @leeresProdukt).
]

#bemerkung[Bezug zum Extremalprinzip][
  Vollständige Induktion lässt sich auf das Extremalprinzip (@extremalprinzip) zurückführen. #footnote[Umgekehrt lässt sich aus der Induktion auch eine Form des Extremalprinzips herleiten, nämlich dass jede nichtleere Teilmenge von $ℕ$ ein kleinstes Element hat.]

  Um im Dominobeispiel aus @domino zu zeigen, dass alle Steine fallen, würde man mit dem Extremalprinzip folgendermaßen argumentieren. Wir führen die Annahme, dass nicht alle Steine fallen, zu einem Widerspruch. In dem Fall gibt es eine kleinste Zahl $n ∈ ℕ$, sodass der $n$-te Stein nicht fällt. Dieser Stein ist aber entweder der erste Stein (und wird direkt angestoßen) oder der vorherige Stein fällt (nach Wahl von $n$) und stößt Stein $n$ um. In beiden Fällen erhält man einen Widerspruch, also fallen alle Steine.
]

#skript[
  Wir wollen noch ein Beispiel für einen Induktionsbeweis auf Graphen zeigen. Eine kleine Vorbereitung ist nötig.
]

#lemma[
  Sei $G = (V,E)$ ein Baum mit einem Blatt $v ∈ V$, dessen Nachbar $u ∈ V$ ist. Dann ist
  $G - v := (V ∖ {v}, E ∖ {{u,v}})$
  ebenfalls ein Baum.
]<blattEntfernen>

#beweis[
  Dass $G-v$ ein Graph ist, ist ziemlich klar.#footnote[Zu prüfen ist, dass $V ∖ {v}$ nicht leer ist und dass jedes Element aus $E ∖ {{u,v}}$ ganz in $V ∖ {v}$ liegt. Beides folgt, weil $v$ ein Blatt von $G$ ist, also Grad 1 hat.]
  Zu prüfen ist, dass $G-v$ zusammenhängend und azyklisch ist.
  / azyklisch: _Intuitiv_: $G$ hat keinen Kreis und durch das _Löschen_ von Knoten und Kanten kann kein Kreis entstehen.\ _Formaler_: Angenommen $G - v$ hätte einen Kreis. Dieser Kreis wäre auch ein Kreis in $G$ — Widerspruch.
  / zusammenhängend: Seien $x,y ∈ V ∖ {v}$. Wir müssen zeigen, dass es einen Pfad von $x$ nach $y$ in $G - v$ gibt. Weil $G$ zusammenhängend ist, gibt es in $G$ einen Pfad von $x$ nach $y$. Dieser Pfad enthält $v$ nicht: Käme $v$ darin vor, so wäre $v$ wegen $x ≠ v$ und $y ≠ v$ ein innerer Knoten des Pfades und hätte damit zwei verschiedene Nachbarn auf dem Pfad, im Widerspruch zu $deg(v) = 1$. Der Pfad liegt also ganz in $G - v$. #qedhere
]


#satz[
  Sei $n ∈ ℕ⁺$. Hat ein Baum $n$ Knoten so hat er $n-1$ Kanten.
]<baumKanten>

#beweis[
  Induktion über die Knotenzahl $n$ mit Schritten der Form "$n-1 ⇝ n$".

  / IA: Kanten sind nur in Graphen mit mindestens zwei Knoten möglich. Also hat ein Baum mit $n = 1$ Knoten genau $n-1 = 0$ Kanten. ✓
  / IS: Sei $n ≥ 2$ beliebig, aber fest. Es gelte: Jeder Baum mit $n-1$ Knoten hat $n-2$ Kanten (IV). Wir betrachten einen beliebigen Baum $G$ mit $n$ Knoten. Zu zeigen ist, dass er $n-1$ Kanten hat. Weil $G$ zusammenhängend ist und mindestens zwei Knoten hat, hat $G$ mindestens eine Kante. Nach @blattlemma gibt es also ein Blatt $v$. Nach @blattEntfernen ist $G - v$ ein Baum mit $n-1$ Knoten. Nach Induktionsvoraussetzung hat $G-v$ genau $n-2$ Kanten. Der Baum $G$ hat genau eine Kante mehr, nämlich die an $v$, und damit $n-1$ Kanten.#qedhere
]

#technik[Starke Induktion][
  Manchmal ist es nützlich, im Induktionsschritt nicht nur einen Schritt zurückzublicken ("$n-1 ⇝ n$"), sondern auf _alle_ vorherigen Schritte ("$(0 ∧ … ∧ n-1) ⇝ n$"). Der Beweis hat dann die Form:
  / IA: Zeige, dass $A(n₀)$ gilt.
  / IS: Sei $n > n₀$ beliebig, aber fest. Es gelte $A(m)$ für _alle_ $m ∈ {n₀,…,n-1}$ (IV). Zeige, dass $A(n)$ gilt.
  Diese Form nennt man manchmal *starke Induktion*.
]<starkeInduktion>

#satz[Primfaktorzerlegung][
  Jedes $n ∈ ℕ⁺$ ist ein Produkt von Primzahlen.#footnote[Eine *Primzahl* ist eine natürliche Zahl $p ≥ 2$, deren einzige Teiler $1$ und $p$ sind.]
]<primfaktorzerlegung>

#beweis[
  Starke Induktion über $n$ mit Startwert $n₀ = 1$.
  / IA: $n = 1$ ist das _leere Produkt_ (siehe @leeresProdukt). ✓
  / IS: Sei $n > 1$ beliebig, aber fest. Es gelte, dass jedes $m ∈ {1,…,n-1}$ ein Produkt von Primzahlen ist (IV). Zu zeigen ist, dass $n$ ein Produkt von Primzahlen ist.
    / Fall 1\: $n$ ist eine Primzahl.: $n$ ist das Produkt bestehend aus einem primen Faktor (nämlich $n$).
    / Fall 2\: $n$ ist keine Primzahl.: Dann hat $n$ einen Teiler $a ∈ {2,…,n-1}$. Für $b := n/a$ gilt dann ebenfalls $b ∈ {2,…,n-1}$. Also ist $n = a ⋅ b$ das Produkt zweier kleinerer Zahlen. Nach Induktionsvoraussetzung sind $a$ und $b$ Produkte von Primzahlen, also ist es auch $n = a ⋅ b$.#qedhere
]

#bemerkung(slides: "titel")[Induktion in der Philosophie][
  In der Philosophie und Wissenschaftstheorie ist ein _induktiver Schluss_ ein (problematischer) Schluss von endlich vielen Beobachtungen auf eine allgemeine Regel, etwa
  $
           & "alle Raben, die ich gesehen habe, waren schwarz" \
    ⇒^"?!" & "alle Raben sind schwarz"
  $
  Ein Gegenbegriff ist der (respektable) _deduktive Schluss_.
  Mathematische Induktion ist nicht in einem vergleichbaren Sinne defizitär. Das meint man, wenn man von _vollständiger_ Induktion spricht.
]

=== Strukturelle Induktion

#technik[Strukturelle Induktion][
  Sei $M$ eine Menge, die durch Regeln rekursiv definiert ist: Einige Regeln
  erzeugen Elemente ohne Rückgriff auf andere, die übrigen bauen aus bereits
  vorhandenen Elementen neue. Wir wollen zeigen, dass eine Aussage $A(x)$ für
  alle $x ∈ M$ gilt. Dazu zeigen wir für jede Regel einzeln: Erzeugt die Regel
  aus $x₁,…,x_r ∈ M$ das Element $x$, so folgt $A(x)$ aus $A(x₁),…,A(x_r)$.
  Für Regeln ohne Rückgriff ist das der Induktionsanfang.
]<strukturelleInduktion>

#definition("Wohlgeformte Klammerausdrücke")[
  Die Menge $K$ der *wohlgeformten Klammerausdrücke* ist rekursiv definiert:
  + Der leere Ausdruck `""` ist in $K$.
  + Sind $u, v ∈ K$, so ist auch $u v ∈ K$ (Hintereinanderschreiben).
  + Ist $u ∈ K$, so ist auch $(u) ∈ K$.
  Implizit: Nichts anderes ist ein wohlgeformter Klammerausdruck.
]<klammerDef>

#beispiel[
  $(())()$ ist wohlgeformt, $())($ ist es nicht.
]

#satz[
  Sei $k ∈ K$. Die Anzahl der öffnenden Klammern in $k$ ist gleich der Anzahl der schließenden Klammern in $k$.
]<klammerBalance>


#beweis[
  Strukturelle Induktion über den Aufbau von $k$.
  / IA (Regel 1): Ist $k$ das leere Wort, so enthält es $0$ öffnende und $0$ schließende Klammern.
  / IS (Regel 2): Wir betrachten $k = u v$ für $u,v ∈ K$. Wir dürfen annehmen, dass $u$ gleich viele öffnende wie schließende Klammern enthält; diese Zahl sei $x_u$. Ebenso dürfen wir annehmen, dass $v$ gleich viele öffnende wie schließende Klammern enthält; diese Zahl sei $x_v$. Die Anzahlen öffnender und schließender Klammern in $k$ sind damit beide $x_u + x_v$ und damit gleich.
  / IS (Regel 3): Wir betrachten $k = (u)$ für $u ∈ K$. Wir dürfen annehmen, dass $u$ gleich viele öffnende wie schließende Klammern enthält; diese Zahl sei $x_u$. Dann enthält $k$ genau $x_u + 1$ öffnende und $x_u + 1$ schließende Klammern, also gleich viele. #qedhere
]

#uebung[
  Sei $k ∈ K$, sei $p$ ein Präfix#footnote[Ein Präfix ist ein Anfangsstück. Die Menge der Präfixe von `"APFEL"` ist {`""`,`"A"`,`"AP"`,`"APF"`,`"APFE"`,`"APFEL"`}.] von $k$. Sei $x$ die Anzahl öffenender Klammern in $p$ und $y$ die Anzahl schließender Klammern in $p$. Dann gilt $x ≥ y$.
]<klammerPraefix>
#skript[
  Die Aufgabe ist Teil von Übungsblatt 2, daher keine Lösung hier.
]

=== Ringschluss

#technik[Ringschluss][
  Wir wollen zeigen, dass Aussagen $A₁, A₂, …, A_k$ zueinander *äquivalent* sind. Wir zeigen dazu den „Ring“
  $ A₁ ⇒ A₂ ⇒ … ⇒ A_k ⇒ A₁. $
  Jede andere Implikation ergibt sich, indem man dem Ring folgt.
]<ringschluss>

#skript[
  Vor dem Hauptergebnis dieses Abschnitts zeigen wir zwei Hilfsaussagen.
]

#notation[
  Für einen Graphen $G = (V,E)$ und eine mögliche Kante $e = {u,v}$ mit $u, v ∈ V$, $u ≠ v$ schreiben wir
  $ G - e := (V,E ∖ {e}) "und" G + e := (V,E ∪ {e}) $
  für die Graphen, die durch Löschen bzw. Hinzufügen dieser Kante entstehen.
]

#lemma[
  #set enum(numbering: "(1)")
  Sei $G = (V,E)$ ein Graph und sei $e = {u,w} ∈ E$. Dann sind äquivalent:
  + Die Kante $e$ liegt auf einem Kreis von $G$.
  + In $G - e$ gibt es einen Pfad von $u$ nach $w$.
]<kreiskriterium>

#beweis[
  Wir zeigen die Äquivalenz, indem wir beide Richtungen zeigen. Das kann man als Ringschluss mit zwei Aussagen sehen.
  / $(1) ⇒ (2)$.: Den Kreis, auf dem $e$ liegt, können wir so zyklisch verschieben und gegebenenfalls umkehren, dass die Kante $e$ als Letztes von $w$ nach $u$ durchlaufen wird. Also gibt es in $G$ einen Kreis der Form $u v₁ … v_k w u$. Durch Weglassen des letzten Folgenglieds ergibt sich der Pfad $u v₁ … v_k w$. Dieser Pfad verwendet $e$ nicht, liegt also in $G - e$.
  // alt: Sei $v₁,v₂,…,v_k$ ein Kreis, auf dem $e$ liegt. Durch zyklisches Verschieben dürfen wir $u = v₁$ und $w = v₂$ annehmen. Dann ist $v₂,v₃,…,v_k$ eine Folge benachbarter Knoten von $w$ nach $u = v_k$, in der kein Knoten doppelt vorkommt, also ein Pfad. Er benutzt die Kante $e$ nicht: Seine Kanten sind ${v_i,v_(i+1)}$ für $i ∈ {2,…,k-1}$, und wegen $k ≥ 4$ ist $v_(k-1) ≠ v₂$. Rückwärts gelesen ist das ein Pfad von $u$ nach $w$ in $G - e$.
  / $(2) ⇒ (1)$.: Sei $u v₁ … v_k w$ ein Pfad von $u$ nach $w$ in $G-e$. Da ${u,w}$ selbst keine Kante in $G-e$ ist, gibt es mindestens einen Zwischenknoten (d.h. $k ≥ 1$).
    Durch Anhängen des Folgeglieds $u$ ergibt sich eine Folge $u v₁ … v_k w u$ in $G$ mit mindestens $4$ Gliedern. Diese ist ein Kreis.#qedhere
]

#lemma[
  Sei $G = (V,E)$ zusammenhängend. Liegt die Kante $e ∈ E$ auf einem Kreis, so ist auch $G - e$ zusammenhängend.
]<kreiskante>

#beweis[
  Sei $e = {u,w}$. Nach @kreiskriterium gibt es in $G - e$ einen Pfad von $u$ nach $w$; wir nennen ihn den _Umweg_.\
  Wir wollen zeigen, dass $G-e$ zusammenhängend ist, also
  $ "z.Z." ∀x,y ∈ V: ∃ "Pfad" x…y "in" G-e $
  Seien dazu $x,y ∈ V$ beliebig. Weil $G$ zusammenhängend ist, gibt es einen Pfad von $x$ nach $y$ in $G$. Ersetzen wir darin die Kante $e$, falls sie vorkommt, durch den Umweg, so erhalten wir einen Weg von $x$ nach $y$ in $G - e$. Nach @wegPfad gibt es dann auch einen Pfad von $x$ nach $y$ in $G - e$.
]

#uebung[
  Sei $G = (V,E)$ ein Graph und $v ∈ V$. Zeigen Sie: Sind $P$ und $Q$ zwei verschiedene Pfade, die beide in $v$ beginnen, dann gibt es eine Kante $e ∈ E$, die auf nur einem der beiden Pfade vorkommt.
]<verschiedenePfadeverschiedeneKanten>

#skript[
  Die Aufgabe ist Teil von Übungsblatt 2 (in leicht anderer Formulierung), daher keine Lösung hier.
]

#satz[Charakterisierung von Bäumen][
  #set enum(numbering: "(1)")
  Sei $G = (V,E)$ ein Graph. Dann sind die folgenden vier Aussagen äquivalent.
  + $G$ ist ein Baum.
  + Zwischen je zwei Knoten von $G$ gibt es _genau_ einen Pfad.
  + $G$ ist *minimal zusammenhängend*: $G$ ist zusammenhängend, aber für jede Kante $e ∈ E$ ist $G - e$ nicht zusammenhängend.
  + $G$ ist *maximal azyklisch*: $G$ ist azyklisch, aber für je zwei nicht benachbarte Knoten $u ≠ w$ enthält $G + {u,w}$ einen Kreis.
]<baumkennzeichnung>

#beweis[
  Wir zeigen folgende Implikationen:
  $ (1) ⇒ (2) quad (2) ⇒ (3) quad (3) ⇒ (1) quad (2) ⇒ (4) quad (4) ⇒ (1). $
  Dabei ergeben sich gleich zwei Ringe, nämlich
  $ (1) ⇒ (2) ⇒ (3) ⇒ (1) quad "und" quad (1) ⇒ (2) ⇒ (4) ⇒ (1). $
  Der erste Ring zeigt, dass (1), (2) und (3) äquivalent sind, der zweite, dass (1), (2) und (4) äquivalent sind. Damit sind alle vier Aussagen äquivalent.

  / $(1) ⇒ (2)$.: Weil $G$ ein Baum ist, ist $G$ zusammenhängend, also gibt es zwischen je zwei Knoten _mindestens_ einen Pfad.
    Angenommen, von $x$ nach $y$ gäbe es zwei verschiedene Pfade $P$ und $Q$. Dann gibt es nach @verschiedenePfadeverschiedeneKanten eine Kante $e = {u,w}$, die nur auf einem der Pfade liegt.
    
    Wir dürfen _ohne Beschränkung der Allgemeinheit_ (o.B.d.A.)#footnote[Siehe folgende Bemerkung.] annehmen, dass sie auf $P$ liegt und in Richtung $u w$ durchlaufen wird.
    In $G - e$ gibt es dann einen Weg von $u$ nach $w$: erst auf $P$ rückwärts bis $x$, dann auf $Q$ bis $y$, dann auf $P$ rückwärts bis $w$. Keines der drei Stücke benutzt $e$. Nach @wegPfad gibt es in $G - e$ also auch einen Pfad von $u$ nach $w$, und nach @kreiskriterium liegt $e$ damit auf einem Kreis von $G$ — im Widerspruch zur Azyklizität.

  / $(2) ⇒ (3)$.: Weil es zwischen je zwei Knoten einen Pfad gibt, ist $G$ zusammenhängend. Sei $e = {u,w} ∈ E$ beliebig. Wir müssen zeigen, dass $G-e$ nicht zusammenhängend ist. Gäbe es in $G - e$ einen Pfad von $u$ nach $w$, so wären dieser und die Folge $u w$ zwei verschiedene Pfade von $u$ nach $w$ in $G$, im Widerspruch zu (2). Also gibt es keinen Pfad von $u$ nach $w$ in $G-e$, also ist $G - e$ nicht zusammenhängend.

  / $(3) ⇒ (1)$.: Zusammenhängend ist $G$ nach Voraussetzung. Angenommen $G$ enthält einen Kreis. Sei $e$ eine Kante auf dem Kreis. Dann ist $G-e$ nach @kreiskante zusammenhängend, im Widerspruch zur Minimalität. Also ist $G$ azyklisch und damit ein Baum.

  / $(2) ⇒ (4)$.: _Azyklisch:_ Läge eine Kante ${u,w}$ auf einem Kreis, so gäbe es nach @kreiskriterium in $G - {u,w}$ einen Pfad von $u$ nach $w$; dieser und die Folge $u w$ wären zwei verschiedene Pfade, im Widerspruch zu (2).\
    _Maximal:_ Seien $u,w$ nicht benachbart. Nach (2) gibt es in $G$ einen Pfad von $u$ nach $w$, und dieser ist auch ein Pfad in $(G + {u,w}) - {u,w}$. Nach @kreiskriterium liegt ${u,w}$ also auf einem Kreis von $G + {u,w}$.

  / $(4) ⇒ (1)$.: Azyklisch ist $G$ nach Voraussetzung. Für den Zusammenhang seien $u,w$ Knoten. Sind sie gleich oder benachbart, so gibt es einen Pfad von $u$ nach $w$. Andernfalls enthält $G' := G + {u,w}$ einen Kreis, weil $G$ maximal azyklisch ist. Dieser benutzt die Kante ${u,w}$, denn sonst wäre er schon ein Kreis in $G$. Nach @kreiskriterium gibt es also in $G = G' - {u,w}$ einen Pfad von $u$ nach $w$.#qedhere
]

#bemerkung(slides: "titel")[„o.B.d.A.“][
  Die Floskel „ohne Beschränkung der Allgemeinheit“ bedeutet, dass wir eine Annahme treffen, die die allgemeine Gültigkeit des Beweises nicht beeinträchtigt. Im vorliegenden Fall wollen wir, dass $P$ den Pfad bezeichnet, auf dem $e$ vorkommt. Wäre $Q$ dieser Pfad, könnten wir den Beweis dennoch durchführen, bloß mit vertauschten Rollen von $P$ und $Q$. Wichtig ist hier, dass $P$ und $Q$ zuvor noch austauschbar waren. Analog waren $u$ und $w$ zunächst austauschbar, und wir haben uns erst anschließend dazu entschieden, die Bezeichnung $u$ für denjenigen Knoten zu verwenden, der zuerst auf $P$ liegt.
]

#bemerkung(slides: "titel")[Zwölf zum Preis von fünf][
  Die vierfache Äquivalenz in @baumkennzeichnung ergibt $4 ⋅ 3 = 12$ Implikationen. Explizit beweisen mussten wir nur fünf davon. Ein einziger Ring über alle vier Aussagen hätte noch eine Implikation gespart (dafür wäre eine der Implikationen komplizierter gewesen).
]

#korollar[
  Sei $G$ ein Graph mit $n$ Knoten und $m$ Kanten.
  + Ist $G$ zusammenhängend, so gilt $m ≥ n-1$.
  + Ist $G$ azyklisch, so gilt $m ≤ n-1$.
]<kantenschranken>

#beweis[
  *Zu (1).* Wir entfernen Kanten, solange der Graph zusammenhängend bleibt. Weil die Kantenzahl in jedem Schritt sinkt, endet das Verfahren. Am Ende bleibt ein _minimal_ zusammenhängender Graph. Nach @baumkennzeichnung ist er ein Baum und hat nach @baumKanten genau $n-1$ Kanten. Da nur Kanten entfernt wurden, gilt $m ≥ n-1$.

  *Zu (2).* Wir fügen Kanten hinzu, solange das möglich ist, ohne einen Kreis zu erzeugen. Weil die Kantenzahl in jedem Schritt wächst und die Anzahl möglicher Kanten beschränkt ist, endet das Verfahren. Am Ende steht ein _maximal_ azyklischer Graph. Nach @baumkennzeichnung ist er ein Baum und hat nach @baumKanten genau $n-1$ Kanten. Da nur Kanten hinzugefügt wurden, gilt $m ≤ n-1$.
]

#bemerkung(slides: 1)[
  Eine andere Sicht auf die Tatsache, dass Bäume exakt $n-1$ Kanten haben (@baumKanten), ist also diese:
  - Jeder Graph mit _weniger_ Kanten ist nicht zusammenhängend.
  - Jeder Graph mit _mehr_ Kanten ist nicht azyklisch.
]
]

#if zeige(5, teil: 1) [
#kapitelstart(5)
#slidebreak()
= Relationen und Funktionen

== Aus Mengen größere Mengen bauen

#skript[
  Es folgen weitere grundlegende Definitionen und Schreibweisen.
]

=== Potenzmenge

#definition[Potenzmenge][
  Sei $A$ eine Menge. Die *Potenzmenge* $2^A$ von $A$ ist die Menge aller Teilmengen von $A$:#footnote[Manche Autoren schreiben stattdessen $cal(P)(A)$.]
  $ 2^A := {Y | Y ⊆ A}. $
]

#satz[
  Für eine endliche Menge $A$ gilt $|2^A| = 2^(|A|)$.
]<potenzmengengroesse>

#begründung[
  Bilden wir eine Teilmenge $Y$ von $A$, so müssen wir für jedes Element von $A$ entscheiden, ob es in $Y$ enthalten sein soll oder nicht. Insofern ist eine Folge von $|A|$ unabhängigen Ja/Nein-Entscheidungen zu treffen, und jede Folge von Entscheidungen liefert eine andere Teilmenge. Dafür gibt es $2^(|A|)$ Möglichkeiten.#footnote[Um diese Aussage zu „beweisen“, müsste man das Konzept von Kardinalität genauer fassen, als wir es bislang getan haben. Siehe @sec:cardinality. Das gilt auch für zwei weitere Aussagen dieses Abschnitts.]
]

#beispiel[
  Die Potenzmenge von ${1,2,3}$ ist
  $ 2^({1,2,3}) = {∅, {1}, {2}, {3}, {1,2}, {1,3}, {2,3}, {1,2,3}}. $
  Man beachte, dass $∅$ und ${1,2,3}$ dazugehören. Es gilt $|2^({1,2,3})| = 8 = 2³$.
]

=== Kartesische Produkte

#definition[Paar, kartesisches Produkt][
  Für zwei Objekte $a$ und $b$ ist $(a,b)$ das (geordnete) *Paar* mit *erster Komponente* $a$ und *zweiter Komponente* $b$. Zwei Paare $(a,b)$ und $(a',b')$ sind genau dann gleich, wenn $a = a'$ und $b = b'$ gilt. Insbesondere sind für $a ≠ b$ die Paare $(a,b)$ und $(b,a)$ verschieden. Für Mengen $A$ und $B$ heißt
  $ A × B := {(a,b) | a ∈ A, b ∈ B} $
  das *kartesische Produkt* von $A$ und $B$.
]

#beispiel[Spielkarten][
  Ein Skatblatt entspricht dem kartesischen Produkt
  $ {♥, ♦, ♠, ♣} × {7, 8, 9, 10, "B", "D", "K", "A"} $
  aus vier Farben und acht Werten. Die Herz-Dame ist das Paar $(♥, "D")$. Das Blatt hat $4 ⋅ 8 = 32$ Karten.
]

#satz[
  Für endliche Mengen $A$ und $B$ gilt $|A × B| = |A| ⋅ |B|$.
]<produktgroesse>

#begründung[
  Für jede der $|A|$ Möglichkeiten für die erste Komponente gibt es $|B|$ Möglichkeiten für die zweite, und verschiedene Wahlen liefern verschiedene Paare.
]

#definition[Tupel][
  Sei $n ∈ ℕ$. Für $n$ Objekte $a₁,…,a_n$ nennen wir die Folge $(a₁,…,a_n)$ ein *$n$-Tupel*.#footnote[Paare sind also $2$-Tupel.] Wir schreiben
  $ A_1 × … × A_n := {(a_1,…,a_n) | a_1 ∈ A_1, …, a_n ∈ A_n} $
  für das *kartesische Produkt* von $A₁,…,A_n$.
  Gilt $A_1 = … = A_n = A$, so schreiben wir kurz $A^n$.
]

#satz[
  Für jede endliche Menge $A$ und $n ∈ ℕ$ gilt $|A^n| = |A|^n$.
]<tupelanzahl>

#begründung[
  Für jede der $n$ Komponenten gibt es unabhängig von den anderen $|A|$ Möglichkeiten, und verschiedene Wahlen liefern verschiedene Tupel. Für $n = 0$ gibt es genau ein Tupel, nämlich das leere Tupel $()$. Es gilt also $A^0 = {()}$ und damit $|A^0| = 1 = |A|^0$. Das gilt auch für $A = ∅$, denn $0^0 = 1$ ist ein leeres Produkt (@leeresProdukt).
]

#bemerkung[
  Die Begriffe _Tupel_ und _Folge_ sind oft austauschbar, aber nicht immer. Spricht man von Tupeln, so betont man die endliche Länge $n$. Folgen können auch unendlich sein.
]

#bemerkung[
  Die drei Mengen $(A × B) × C$, $A × B × C$ und $A × (B × C)$ sind streng genommen verschieden. Ihre Elemente haben die Formen
  $ ((a,b),c), quad (a,b,c) quad "und" quad (a,(b,c)). $
  Die Unterscheidung ist meist nebensächlich und wird nicht immer sauber getroffen.
]

=== Einschub: Gerichtete Graphen

#definition[Gerichteter Graph][
  Ein *gerichteter Graph* ist ein Paar $G = (V,E)$ aus einer endlichen, nichtleeren Menge $V$ von Knoten und einer Menge $E ⊆ V × V$ von *gerichteten Kanten*. Für $(u,v) ∈ E$ sagen wir, die Kante führt *von* $u$ *nach* $v$.
]<gerichteterGraph>

#bemerkung(slides: "titel")[Schlingen][
  Eine gerichtete Kante der Form $(u,u)$ heißt *Schlinge*. Manche Autoren verbieten solche Kanten. Bei ungerichteten Graphen sind sie nach unserer Definition ausgeschlossen, weil Kanten dort zweielementige Mengen sind.
]

#definition("Gerichtete Wege, Pfade, Zyklen, Kreise")[
  Sei $G = (V,E)$ ein gerichteter Graph. Eine Folge $v₀ … v_ℓ$ von Knoten heißt *gerichteter Weg* / *Pfad* / *Zyklus* / *Kreis* unter denselben Bedingungen wie in @wegpfadkreis, mit zwei Änderungen:
  - Statt ${v_i, v_(i+1)} ∈ E$ wird $(v_i, v_(i+1)) ∈ E$ gefordert. Jede Kante muss also in ihrer Richtung durchlaufen werden.
  - Beim Kreis genügt $ℓ ≥ 1$, d.h. Kreise der Form $u v u$ und $u u$ sind erlaubt, wenn die entsprechenden Kanten $(u,v)$ und $(v,u)$ bzw. die Schlinge $(u,u)$ existieren.
]<gerichteteWege>

#let dKnoten = ("1": (0, 1), "2": (1.5, 1), "3": (0.75, 0), "4": (-1.4, 0.35))
#let dKanten = (("1", "2"), ("2", "2"), ("2", "3"), ("3", "1"), ("1", "4"), ("4", "1"))

#beispiel[
  Der gerichtete Graph $G = (V,E)$ mit
  $ V = {1,2,3,4} quad "und" quad E = {(1,2), (2,2), (2,3), (3,1), (1,4), (4,1)} $
  ist in @bspdigraph dargestellt. In ihm sind unter anderem enthalten:
  - der Pfad $1 2 3$ der Länge 2,
  - der Kreis $1 2 3 1$ der Länge 3,
  - der Kreis $1 4 1$ der Länge 2,
  - der Kreis $2 2$ der Länge 1,
  - der Zyklus $1 2 2 3 1 4 1$ der Länge 6.
  Dagegen ist $4 1 3$ _kein_ Weg. Es gilt zwar $(3,1) ∈ E$, aber $(1,3) ∉ E$.
]

#abbildung(slides: 0, caption: [
  Ein gerichteter Graph. Zwischen $1$ und $4$ verlaufen zwei Kanten in entgegengesetzter Richtung, und $(2,2)$ ist eine Schlinge.
])[#graphbild(dKnoten, dKanten, gerichtet: true, radius: 0.22)]<bspdigraph>

=== Vereinigung und Schnitt über eine Indexmenge

#notation[Indizierte Vereinigung und Schnitt][
  Sei $I$ eine Menge und sei für jedes $i ∈ I$ eine Menge $A_i$ gegeben. Dann schreiben wir
  $ union.big_(i ∈ I) A_i := {x | ∃i ∈ I: x ∈ A_i} $
  für die Vereinigung aller dieser Mengen und
  $ inter.big_(i ∈ I) A_i := {x | ∀i ∈ I: x ∈ A_i} $
  für den Schnitt dieser Mengen.
  Die Menge $I$ heißt *Indexmenge*. Sie darf unendlich sein. Bei der Vereinigung ist auch $I = ∅$ erlaubt (das Ergebnis ist dann $∅$), beim Schnitt nicht#footnote[Jedes $x$ würde die Bedingung der Definition erfüllen. Eine „Menge aller Objekte“ gibt es aber nicht, siehe auch @mengeAllerMengen.].
]

#uebung[
  Interpretieren Sie die folgenden Mengendefinitionen.
  + $A^* := union.big_(n ∈ ℕ) A^n$ für $A = {"a","b","c",…,"z"}$
  + $V^+ := union.big_(n ∈ ℕ⁺) V^n$ für eine Menge $V$
  + $W := {(v₀, … ,v_ℓ) ∈ V^+ | ∀i ∈ {0,…,ℓ-1}: (v_i,v_(i+1)) ∈ E}$ für einen gerichteten Graphen $G = (V,E)$.
]<wortmenge>

#loesung[
  + $A^*$ enthält alle Folgen von Kleinbuchstaben beliebiger (endlicher) Länge, zum Beispiel $("a","b","b","a")$, $("w","u","r","s","t")$ und die leere Folge $()$. Die unendliche Folge $("a","a",…)$ ist _nicht_ in $A^*$, denn sie kommt in keiner der Mengen $A⁰$, $A¹$, … vor.
    Man nennt $A^*$ auch die Menge der *Wörter* über dem *Alphabet* $A$ und lässt dann Klammern und Kommas weg, z.B. $"abba" ∈ A^*$.
  + $V^+$ ist die Menge _nicht-leerer_ Folgen mit Komponenten aus $V$.
  + $W$ enthält nicht-leere Folgen von Knoten von $G$. Die Zusatzbedingung drückt aus, dass für je zwei aufeinanderfolgende Knoten die entsprechende Kante in $G$ existiert. Damit ist $W$ die Menge der gerichteten Wege in $G$. Wir lassen die Klammern und Kommas normalerweise weg.
]

#bemerkung(slides: "titel")[Disjunkte Vereinigung][
  Mengen können Elemente nicht doppelt enthalten. Manchmal will man aber, dass die Vereinigung $A ∪ B$ zwei Kopien eines Elements $x$ enthält, falls $x ∈ A$ und $x ∈ B$ gilt. Man kann sich dann mit der Definition
  $ A union.dot B := (A × {1}) ∪ (B × {2}) $
  behelfen. Zum Beispiel gilt:
  $ &{"w","u","r","s","t"} union.dot {"b","r","o","t"}\
  &= {("w",1),("u",1),("r",1),("s",1),("t",1),("b",2),("r",2),("o",2),("t",2)} $
  Ignoriert man für die Paare in $A union.dot B$ die zweite Komponente, so entsteht der gewünschte Effekt. 
]<disjunkteVereinigung>

== Relationen allgemein

#skript[
  Eine Relation hält fest, welche Objekte zueinander in einer bestimmten Beziehung stehen. Funktionen wie „$f(x) = x²$“ und Ordnungsrelationen wie „$≤$“ werden Spezialfälle sein.
]

#definition[Relation][
  Sei $k ∈ ℕ⁺$. Eine *$k$-stellige Relation* ist gegeben durch Mengen $A_1, …, A_k$ sowie eine Teilmenge
  $ R ⊆ A_1 × … × A_k. $
  Im Fall $k = 2$ sprechen wir von einer *binären Relation zwischen $A_1$ und $A_2$*. Siehe auch @relationAufA.
]

#beispiel(slides: 1)[Eine dreistellige Relation][
  Eine Datenbank könnte Prüfungsanmeldungen als eine Menge $R$ von Tripeln ablegen mit
  $ R ⊆ "Matrikelnummern" × "Modulnummern" × "Termine". $
  Damit ist $R$ eine $3$-stellige Relation (zwischen Matrikelnummern, Modulnummern und Terminen). Daher der Name _relationale Datenbank_.
]

#bemerkung[Graphische Darstellung einer binären Relation][
  Eine binäre Relation $R ⊆ X × Y$ kann man graphisch darstellen: Für jedes $x ∈ X$ gibt es einen Knoten links, für jedes $y ∈ Y$ einen Knoten rechts und für jedes Element $(x,y) ∈ R$ eine Kante zwischen den entsprechenden Knoten.#footnote[Man könnte fast sagen: Eine binäre Relation _ist_ ein gerichteter Graph $(X ∪ Y, R)$. Probleme dabei: $X ∪ Y$ muss endlich und nicht leer sein. Sind $X$ und $Y$ nicht disjunkt, fallen linke und rechte Knoten zusammen. Außerdem „vergisst“ der Graph für isolierte Knoten, ob sie nach links oder rechts gehören, was die Relation aber „weiß“. Im folgenden Beispiel könnte „rosa“ sinnvoll auf der linken, auf der rechten oder auf beiden Seiten auftauchen.]
]

#beispiel[Kinder und Farben][
  Gegeben seien die Mengen $"Kinder"$ und $"Farben"$ sowie die binäre Relation $"mag" ⊆ "Kinder" × "Farben"$ mit
  $ "Kinder" := {"anna", "ben", "carla"}, quad "Farben" := {"rot", "blau", "grün", "rosa"}. $
  $ "mag" := {("anna","rot"), ("anna","blau"), ("ben","blau"), ("carla","grün")}. $
  Eine graphische Darstellung zeigt @magbild.
]
#abbildung(slides: 0, caption: [
  Beispielrelation „mag“ zwischen Kindern und Farben.
])[#relationsbild(
  ("anna", "ben", "carla"),
  ("rot", "blau", "grün", "rosa"),
  (("anna", "rot"), ("anna", "blau"), ("ben", "blau"), ("carla", "grün")),
)]<magbild>


#definition("Eigenschaften binärer Relationen")[
  Sei $R ⊆ X × Y$ eine binäre Relation. Dann heißt $R$
  #table(
    columns: 2,
    align: (right,left),
    column-gutter: 0.8em,
    [*linkstotal*], [$∀x ∈ X: ∃y ∈ Y: (x,y) ∈ R$,],
    [*rechtstotal*], [$∀y ∈ Y: ∃x ∈ X: (x,y) ∈ R$,],
    [*rechtseindeutig*], [$∀x ∈ X: ∀y,y' ∈ Y:$\ $quad quad ((x,y) ∈ R ∧ (x,y') ∈ R) → y = y'$,],
    [*linkseindeutig*], [$∀y ∈ Y: ∀x,x' ∈ X:$\ $quad quad ((x,y) ∈ R ∧ (x',y) ∈ R) → x = x'$.],
  )
]<relationseigenschaften>

#bemerkung[
  Intuitiv gesprochen und auf die Graphik bezogen bedeuten die Begriffe:
  #table(
    columns: 2,
    align: (right,left),
    column-gutter: 0.8em,
    [*linkstotal*], [links je _mindestens_ eine Kante],
    [*rechtstotal*], [rechts je _mindestens_ eine Kante],
    [*rechtseindeutig*], [links je _höchstens_ eine Kante#footnote[Die Vorstellung ist, dass für jeden linken Knoten gilt: Wenn es überhaupt eine Kante _nach rechts_ gibt, so ist diese Kante eindeutig.]],
    [*linkseindeutig*], [rechts je _höchstens_ eine Kante],
  )
  In @magbild kann man direkt ablesen: „mag“ ist linkstotal, erfüllt aber keine der anderen Eigenschaften.
]

== Funktionen

#definition[Funktion][
  Eine binäre Relation $f ⊆ X × Y$ zwischen zwei Mengen $X$ und $Y$ heißt *Funktion* (auch *Abbildung*), wenn sie linkstotal und rechtseindeutig ist.

  In diesem Fall schreiben wir $f : X → Y$. Wir nennen $X$ den *Definitionsbereich* und $Y$ die *Zielmenge*. Etwas unsauber nennen wir auch $f$ allein eine Funktion, falls $X$ und $Y$ aus dem Kontext hervorgehen.#footnote[Siehe @einschränkung-auf-bild.]
]

=== Notationen und Begriffe

#satz[
  Sei $f : X → Y$ eine Funktion. Dann gibt es zu jedem $x ∈ X$ genau ein $y ∈ Y$ mit $(x,y) ∈ f$.
]<eindeutigerFunktionswert>
#beweis[
  Sei $x ∈ X$. Die Linkstotalität liefert ein $y ∈ Y$ mit $(x,y) ∈ f$. Für jedes $y' ∈ Y$ mit $(x,y') ∈ f$ gilt nach Rechtseindeutigkeit, dass $y = y'$ ist. Das zeigt die Eindeutigkeit.
]

#definition(slides: "titel")[Argument $x$ und Funktionswert $f(x)$][
  Für eine Funktion $f : X → Y$ und $x ∈ X$ schreiben wir $f(x)$ für das nach @eindeutigerFunktionswert eindeutige $y ∈ Y$ mit $(x,y) ∈ f$. Wir sagen, $y$ ist der *Funktionswert* zum *Argument* $x$.
]

#notation(slides: "titel")[$x ↦ f(x)$][
  Häufig gibt man eine Funktion durch eine Rechenvorschrift an, etwa
  $ f: ℤ → ℕ, quad x ↦ x². $
  Gemeint ist hier $f ⊆ ℤ × ℕ$ mit $f = {(x,x²) | x ∈ ℤ}$.
]

#definition("Bild und Urbild", kurz: [$f(A)$, $f^(-1)(B)$])[
  Sei $f: X → Y$ eine Funktion. Für $A ⊆ X$ heißt
  $ f(A) := {f(a) | a ∈ A} ⊆ Y $
  das *Bild* von $A$ unter $f$. Für $B ⊆ Y$ heißt
  $ f^(-1)(B) := {x ∈ X | f(x) ∈ B} ⊆ X $
  das *Urbild* von $B$ unter $f$. Die Menge $f(X)$ heißt kurz das *Bild von $f$*.
]

#beispiel[
  Für $f: ℤ → ℕ$, $x ↦ x²$ gilt
  $ f({1,2,3}) = {1,4,9}, quad f^(-1)({4}) = {-2,2}, quad f^(-1)({3}) = ∅. $
  Das Bild von $f$ ist die Menge der Quadratzahlen.
]

#notation("Menge aller Funktionen", kurz: [$Y^X$])[
  Für Mengen $X$ und $Y$ schreiben wir $Y^X$ oder $(X → Y)$ für die Menge aller Funktionen von $X$ nach $Y$.
]

#satz[
  Für endliche Mengen $X$ und $Y$ gilt $|Y^X| = |Y|^(|X|)$.
]<funktionenanzahl>

#begründung[
  Eine Funktion $f: X → Y$ ist durch die Wahl des Funktionswerts jedes einzelnen $x ∈ X$ festgelegt. Für jedes gibt es unabhängig von den anderen $|Y|$ Möglichkeiten, also $|Y|^(|X|)$ Möglichkeiten insgesamt.
]

#definition("Verkettung", kurz: [$g ∘ f$])[
  Seien $f: X → Y$ und $g: Y → Z$ Funktionen. Die *Verkettung* oder *Komposition* $g ∘ f$, gesprochen „$g$ nach $f$“, ist die Funktion
  $ g ∘ f : X → Z, quad x ↦ g(f(x)). $
]

#bemerkung(slides: "titel")[Folgen als Funktionen][
  Eine Folge $(a₁,…,a_n)$ mit $n ∈ ℕ$ Folgengliedern aus einer Menge $A$ kann man auch auffassen als#footnote[Tatsächlich sind Folgen auf genau diese Weise mengentheoretisch definiert. Paare muss man anders fundieren, weil man diese für die Konstruktion von Funktionen braucht. Das Paar $(a,b)$ wird definiert als die Menge ${{a},{a,b}}$.] eine Funktion
  $ f : {1,…,n} → A, quad i ↦ a_i. $
  Für $n = 0$ ergibt sich die leere Folge $()$. Eine unendliche Folge $(a₁,a₂,…)$ mit Folgengliedern aus $A$ ist eine Funktion
  $ f : ℕ⁺ → A, quad i ↦ a_i. $
]<folgenAlsFunktionen>

=== Injektiv, surjektiv, bijektiv

#definition[injektiv, surjektiv, bijektiv][
  Eine Funktion heißt
  / injektiv: wenn sie linkseindeutig ist,
  / surjektiv: wenn sie rechtstotal ist,
  / bijektiv: wenn sie sowohl injektiv als auch surjektiv ist.

  Nützlichere Formulierungen liefern wir in @injdef und @surjkompakt.
]<def-inj-surj-bij>

#let kinder = ("anna", "ben", "cem")
#let fktbild(farben, paare) = relationsbild(kinder, farben, paare, abstand: 0.52, breite: 1.5)
#let fallbild(bild, titel) = align(center)[
  #box(height: 1.9cm, align(horizon, bild))
  #v(0.2em, weak: true)
  #text(size: 0.85em, titel)
]

#abbildung(slides: 1, caption: [
  Vier Möglichkeiten bzgl. @def-inj-surj-bij.
])[#grid(
  columns: 2,
  gutter: 8pt,
  row-gutter: 10pt,
  align: center + top,
  fallbild(
    fktbild(("rot", "blau", "grün"), (("anna","rot"), ("ben","rot"), ("cem","blau"))),
    [#strike[injektiv], #strike[surjektiv]],
  ),
  fallbild(
    fktbild(("rot", "blau", "grün", "braun"), (("anna","rot"), ("ben","blau"), ("cem","grün"))),
    [injektiv, #strike[surjektiv]],
  ),
  fallbild(
    fktbild(("rot", "blau"), (("anna","rot"), ("ben","rot"), ("cem","blau"))),
    [#strike[injektiv], surjektiv],
  ),
  fallbild(
    fktbild(("rot", "blau", "grün"), (("anna","rot"), ("ben","blau"), ("cem","grün"))),
    [injektiv, surjektiv],
  ),
)]<injsurjbild>

#bemerkung(slides: "titel")[Surjektivität ist nicht an $f$ erkennbar][
  Für jede Funktion $f : X → Y$ ist die Funktion $f : X → f(X)$ surjektiv. Die zweite Funktion verwendet dieselbe Menge $f$ von Paaren, schränkt aber die Zielmenge auf das Bild $f(X)$ ein, also auf die Werte, die tatsächlich angenommen werden. Ob eine Funktion surjektiv ist, kann man daher an der Menge $f$ allein nicht ablesen. Die Zielmenge gehört deshalb zur Angabe einer Funktion dazu.
]<einschränkung-auf-bild>

#satz[Injektivität in Funktionsschreibweise][
  Eine Funktion $f : X → Y$ ist genau dann injektiv, wenn gilt
  $ ∀x,x' ∈ X: f(x) = f(x') → x = x'. $
]<injdef>
#beweis[
  Nach Definition ist $f : X → Y$ genau dann injektiv, wenn sie linkseindeutig ist, also:
  $ ∀y ∈ Y: ∀x,x' ∈ X: ((x,y) ∈ f ∧ (x',y) ∈ f) → x = x'. $
  Wir formen die Bedingung äquivalent um. Mit Funktionsschreibweise lautet sie:
  $ ∀y ∈ Y: ∀x,x' ∈ X: (f(x) = y ∧ f(x') = y) → x = x'. $
  Für Tripel $(y,x,x')$ mit $f(x) ≠ y$ ist die linke Seite der Implikation falsch und damit die Implikation insgesamt wahr. Damit ist die Formel genau dann wahr, wenn sie für alle Tripel mit $y = f(x)$ wahr ist. Die Formel ist damit äquivalent zu
  $ ∀x,x' ∈ X: (f(x) = f(x) ∧ f(x') = f(x)) → x = x'. $
  Entfernt man die triviale Bedingung $f(x) = f(x)$, so ergibt sich die einfachere Bedingung des Satzes.
]

#satz[Surjektivität in Funktionsschreibweise][
  #set enum(numbering: "(1)")
  Sei $f : X → Y$ eine Funktion. Dann sind äquivalent:
  + $f$ ist surjektiv,
  + $∀y ∈ Y: ∃x ∈ X: f(x) = y$,
  + $Y ⊆ f(X)$,
  + $Y = f(X)$.
]<surjkompakt>
#beweis[
  Wir formen die Bedingung der Rechtstotalität äquivalent um.
  $
       &∀y ∈ Y: ∃x ∈ X: (x,y) ∈ f\
    ⇔ &∀y ∈ Y: ∃x ∈ X: y = f(x)\
    ⇔ &∀y ∈ Y: y ∈ {f(x) | x ∈ X}\
    ⇔ &∀y ∈ Y: y ∈ f(X)\
    ⇔ &Y ⊆ f(X)\
    ⇔ &Y ⊆ f(X) ∧ f(X) ⊆ Y \
    ⇔ &Y = f(X)
  $
  Die Bedingung $f(X) ⊆ Y$ durften wir deshalb dazuerfinden, weil sie für jedes $f : X → Y$ gilt.
]

#satz[
  #set enum(numbering: "(1)")
  Seien $f: X → Y$ und $g: Y → Z$ Funktionen.
  + Sind $f$ und $g$ injektiv, so ist auch $g ∘ f$ injektiv.
  + Sind $f$ und $g$ surjektiv, so ist auch $g ∘ f$ surjektiv.
]<verkettungInjSurj>

#beweis[
  #set enum(numbering: "(1)")
  + Wir rechnen die Bedingung aus @injdef für $g ∘ f$ nach. Seien $x,x' ∈ X$ mit $(g ∘ f)(x) = (g ∘ f)(x')$, also $g(f(x)) = g(f(x'))$. Weil $g$ injektiv ist, folgt $f(x) = f(x')$, und weil $f$ injektiv ist, folgt $x = x'$.
  + Wir arbeiten mit der Formulierung von Surjektivität aus @surjkompakt (2). Sei $z ∈ Z$. Wir müssen ein $x ∈ X$ finden mit $(g ∘ f)(x) = z$. Weil $g$ surjektiv ist, gibt es ein $y ∈ Y$ mit $g(y) = z$. Weil $f$ surjektiv ist, gibt es ein $x ∈ X$ mit $f(x) = y$. Damit gilt $(g ∘ f)(x) = g(f(x)) = g(y) = z$.#qedhere
]

#korollar[
  Seien $f : X → Y$ und $g : Y → Z$ bijektiv. Dann ist auch $g ∘ f$ bijektiv.
]<verkettungBij>

#bemerkung(slides: "titel")[Die Umkehrungen gelten nicht][
  Seien $f : {1} → {1,2}$ mit $f(1) = 1$ und $g : {1,2} → {1}$ mit $g(1) = g(2) = 1$. Dann ist $g ∘ f : {1} → {1}$ bijektiv, obwohl $f$ nicht surjektiv und $g$ nicht injektiv ist.
]

#uebung[„Halbe Umkehrungen“ gelten][
  #set enum(numbering: "(1)")
  Seien $f: X → Y$ und $g: Y → Z$ Funktionen. Zeigen Sie:
  + Ist $g ∘ f$ injektiv, so ist $f$ injektiv.
  + Ist $g ∘ f$ surjektiv, so ist $g$ surjektiv.
]<halbeUmkehrungen>

#loesung[
  #set enum(numbering: "(1)")
  + Seien $x,x' ∈ X$ mit $f(x) = f(x')$. Dann gilt $(g ∘ f)(x) = g(f(x)) = g(f(x')) = (g ∘ f)(x')$. Weil $g ∘ f$ injektiv ist, folgt $x = x'$.
  + Sei $z ∈ Z$. Weil $g ∘ f$ surjektiv ist, gibt es ein $x ∈ X$ mit $g(f(x)) = z$. Für $y := f(x)$ gilt also $g(y) = z$.
]

#satz[
  #set enum(numbering: "(1)")
  Sei $X$ eine endliche Menge und $f: X → X$ eine Funktion. Dann sind äquivalent:
  + $f$ ist injektiv,
  + $f$ ist surjektiv,
  + $f(X) = X$.
]<endlichInjSurj>

#beweis[
  Die Äquivalenz von (2) und (3) ist ein Spezialfall von @surjkompakt. Ferner gilt:
  $ f "ist injektiv" ⇔ |f(X)| = |X| ⇔ f(X) = X $
  Die erste Äquivalenz benutzt, dass die Elemente $f(x)$ für $x ∈ X$ genau dann paarweise verschieden sind, wenn sie eine Menge der Größe $|X|$ bilden. Die zweite Äquivalenz verwendet $f(X) ⊆ X$ und dass eine Teilmenge von $X$ mit $|X|$ Elementen bereits ganz $X$ sein muss.
]

#bemerkung(slides: "titel")[Für unendliche Mengen ist der Satz falsch][ Beispiele für eine injektive, aber nicht surjektive Funktion $f$ sowie eine surjektive, aber nicht injektive Funktion $g$ sind
  $ 
    f: ℕ → ℕ, " " n ↦ n+1 "und" g : ℕ → ℕ, " " n ↦ cases(0 &"falls" n = 0, n-1 &"falls" n > 0.)
  $
]

=== Die Umkehrfunktion

#definition[Umkehrrelation][
  Sei $R ⊆ X × Y$ eine binäre Relation. Die *Umkehrrelation* ist
  $ R^(-1) := {(y,x) | (x,y) ∈ R} ⊆ Y × X. $
]

#satz[
  Sei $f: X → Y$ eine Funktion. Dann ist $f^(-1)$ genau dann eine Funktion von $Y$ nach $X$, wenn $f$ bijektiv ist. In diesem Fall ist auch $f^(-1)$ bijektiv.
]<umkehrfunktion>

#beweis[
  $
       & f "ist bijektiv" && #weil[Def. bij]\
    ⇔ & f "ist surjektiv und injektiv"  && #weil[Def. inj & surj]\
    ⇔ & f "ist rechtstotal und linkseindeutig" && #weil[links und rechts tauschen]\
    ⇔ & f^(-1) "ist linkstotal und rechtseindeutig" && #weil[Def. Funktion]\
    ⇔ & f^(-1) "ist Funktion".
  $
  Ist $f$ bijektiv, so wenden wir diese Äquivalenz auf die Funktion $f^(-1)$ an: Ihre Umkehrrelation $(f^(-1))^(-1) = f$ ist eine Funktion, also ist $f^(-1)$ bijektiv.
]

#definition[Identitätsfunktion][
  Für eine Menge $X$ ist die *Identität* auf $X$ die Funktion
  $ id_X : X → X, quad x ↦ x. $
]

#notation[Umkehrfunktion][
  Ist $f: X → Y$ bijektiv, so heißt die Funktion $f^(-1): Y → X$ die *Umkehrfunktion* von $f$.
]
#satz[
  Ist $f : X → Y$ bijektiv, so gilt $ f^(-1) ∘ f = id_X quad "und" quad f ∘ f^(-1) = id_Y. $
]
#beweis[
  Wir zeigen nur $f^(-1) ∘ f = id_X$ (die andere Gleichung folgt analog). Sei dafür $x ∈ X$ beliebig. Sei $y := f(x)$. Dann folgt
  $ y = f(x) ⇒ (x,y) ∈ f ⇒ (y,x) ∈ f^(-1) ⇒ f^(-1)(y) = x. $
  Damit folgt $(f^(-1) ∘ f)(x) = f^(-1)(f(x)) = f^(-1)(y) = x = id_(X)(x)$. Weil $f^(-1) ∘ f$ und $id_X$ auf dem gesamten Definitionsbereich übereinstimmen, sind sie gleich.
]

#bemerkung(slides: "titel")[Notationskonflikt?][
  Wir haben nun zwei Notationen, in denen $f^(-1)$ vorkommt. Für $B ⊆ Y$ sind definiert:
  + $f^(-1)(B)$, das Urbild von $B$ unter $f$.
  + $f^(-1)(B)$, das Bild von $B$ unter der Umkehrfunktion $f^(-1)$.
  Falls $f$ bijektiv ist, so sind beide Interpretationen sinnvoll. Zum Glück führen in diesem Fall beide zum selben Ergebnis.
]

=== Funktionen höherer Ordnung

#skript[
  Es ist möglich, dass Funktionen andere Funktionen als Argument bekommen oder als Wert liefern. Solche Funktionen heißen *Funktionen höherer Ordnung*; in der Programmierung ist das nicht selten.
]

#beispiel(slides: 1)[Eine Funktion verdoppeln][
  Die Funktion
  $ "doppelt": (ℕ → ℕ) → (ℕ → ℕ), quad g ↦ (n ↦ 2 ⋅ g(n)) $
  nimmt eine Funktion entgegen und liefert eine Funktion. Ist etwa $g$ die Funktion $n ↦ n²$, so ist $"doppelt"(g)$ die Funktion $n ↦ 2 ⋅ n²$.

  In TypeScript:
  ```ts
  const doppelt =
    (g: (n: number) => number) =>
    ((n: number) => 2 * g(n));
  const quadrat = (n: number) => n * n;
  doppelt(quadrat)(7)   // 98
  ```
]

#beispiel(slides: 1)[Filtern][
  Die Funktion
  $ "filter": & (2^ℕ × (ℕ → {"wahr", "falsch"})) → 2^ℕ,\
              & (M,f) ↦ {x ∈ M | f(x) = "wahr" } $
  nimmt eine Menge $M$ und eine Funktion $f$ entgegen und liefert die Teilmenge derjenigen Elemente von $M$, die $f$ auf „wahr“ abbildet. In TypeScript (für Arrays statt Mengen) kann man etwas Ähnliches machen:
  ```ts
  [7, 3, 1, 5].filter(n => n > 3)   // [7, 5]
  ```
]

#bemerkung(slides: "titel")[Weiter schachteln][
  Man kann natürlich weiter schachteln und Funktionen betrachten, die Funktionen höherer Ordnung verarbeiten. Das wird nur schnell verwirrend.
]

== Relationen auf einer Menge
<relationenAufEinerMenge>

#definition[Relation auf _einer_ Menge][
  Ist $A$ eine Menge und $R ⊆ A × A$ eine binäre Relation, so nennen wir $R$ eine *Relation auf $A$*.
]<relationAufA>

#notation[Infixschreibweise][
  Ist $R$ eine Relation auf $A$, so schreiben wir statt $(a,b) ∈ R$ auch $a R b$, zum Beispiel $3 ≤ 5$ statt $(3,5) ∈ "≤"$.
]

#beispiel(slides: "titel")[Relationen auf einer Menge, die wir schon kennen][
  #table(
    columns: 4,
    column-gutter: 0.8em,
    align: (left, center, center, left),
    [Relation], [auf], [Symbol], [Beispiele],
    table.hline(),
    [Teilbarkeit], [$ℕ$], [$divides$], [$5 divides 15$, $3 divides.not 8$, $10 divides 0$],
    [kleiner], [$ℤ$], [$<$], [$5 < 7$, $-4 lt.not -4$],
    [kleiner-gleich], [$ℤ$], [$≤$], [$5 ≤ 7$, $-4 ≤ -4$],
    [Gleichheit], [$ℕ$], [$=$], [$7 = 7$, $8 ≠ 7$],
    [Teilmenge], [$2^({1,…,9})$], [$⊆$], [${4,5} ⊆ {3,4,5,7}$],
  )
  Genauer ist die Teilbarkeitsrelation wie folgt definiert. Für $a, b ∈ ℕ$ gilt
  $ a divides b defiff ∃k ∈ ℕ: a⋅k = b. $
]<bspRelationen>

#bemerkung(slides: "titel")[Ist „$=$“ eine Relation?][
  Für jede Menge $A$ ist die Gleichheit auf $A$ die Relation $id_A = {(a,a) | a ∈ A} ⊆ A × A$.

  Eine Gleichheit „an sich“ für beliebige Objekte ist keine Relation in unserem Sinne: Die Gesamtheit aller Paare $(a,a)$ für beliebige Objekte $a$ ist keine Menge. Siehe @mengeAllerMengen. Ähnliches gilt für „$∈$“ und „$⊆$“.
]

#bemerkung(slides: "titel")[Unendlicher Graph][
  Man kann auch dann von einem (gerichteten oder ungerichteten) Graphen sprechen, wenn die Knotenmenge unendlich ist. Die meisten Begriffe (Grad, Pfad, Kreis, zusammenhängend, azyklisch, Baum) behalten ihre Bedeutung. Beispiele:
  - Der ungerichtete Graph $(ℤ, {{z, z+1} | z ∈ ℤ})$:
    #align(center, cetz.canvas(length: 1em, {
      import cetz.draw: *
      let d = 2.5
      for z in range(-2, 2) { line((z * d, 0), ((z + 1) * d, 0), stroke: 0.7pt) }
      for s in (-1, 1) {
        line((s * 2 * d, 0), (s * 2.6 * d, 0), stroke: (thickness: 0.7pt, dash: "dotted"))
        content((s * 3 * d, 0), $⋯$)
      }
      for z in range(-2, 3) {
        circle((z * d, 0), radius: 0.15, fill: black, stroke: none)
        content((z * d, -0.8), $#z$)
      }
    }))
  - Der *unendliche (gerichtete) Binärbaum*
    $ ({0,1}^*, {(w, w b) | w ∈ {0,1}^*, b ∈ {0,1}}). $
    Ohne Knotenbeschriftungen gezeichnet:
    #align(center, binaerbaum(markiert: none, ast: (), gerichtet: true, beschriftet: false, s: 1.4, h: 1.7))
  Der erste Graph ist ein Baum im Sinne von azyklisch und zusammenhängend. Der zweite Graph ist ein Baum in dem Sinne, dass der zugehörige ungerichtete Graph (siehe @zusammenhangGerichtet) azyklisch und zusammenhängend ist.
  Manche Ergebnisse gelten für unendliche Bäume aber nicht mehr. Zum Beispiel haben beide Bäume keine Blätter, anders als es @blattlemma für endliche Bäume garantiert.
]<unendlicherGraph>

#beobachtung[Gerichtete Graphen sind Relationen][
  Ist $E$ eine Relation auf einer Menge $V ≠ ∅$, so ist $G = (V,E)$ ein gerichteter Graph (potentiell unendlich, potentiell mit Schlingen) und umgekehrt (in beiden Fällen ist nur $E ⊆ V × V$ gefordert). Man nennt die Kantenmenge daher auch die _Kantenrelation_ des gerichteten Graphen.
]

#definition[Eigenschaften von Relationen][
  Sei $A$ eine Menge und $R$ eine Relation auf $A$. Dann heißt $R$
  #table(
    columns: 2,
    align: (right, left),
    [*reflexiv*], [falls $∀a ∈ A: a R a$,],
    [*irreflexiv*], [falls $∀a ∈ A: ¬(a R a)$,],
    [*symmetrisch*], [falls $∀a,b ∈ A: a R b → b R a$,],
    [*antisymmetrisch*], [falls $∀a,b ∈ A: (a R b ∧ b R a) → a = b$,],
    [*transitiv*], [falls $∀a,b,c ∈ A: (a R b ∧ b R c) → a R c$,],
    [*total*], [falls $∀a,b ∈ A: a R b ∨ b R a$.],
  )<lang>
]<relationseigenschaftenA>

#uebung[Relationseigenschaften graphisch][
  Formulieren Sie die Eigenschaften reflexiv, irreflexiv, symmetrisch, antisymmetrisch, transitiv, total einer Relation $E$ auf $V$ als Eigenschaften des Graphen $G = (V,E)$.
]
#loesung[
  #table(
    columns: 2,
    align: (right, left),
    [*reflexiv*], [an jedem Knoten liegt eine Schlinge,],
    [*irreflexiv*], [es gibt keine Schlinge,],
    [*symmetrisch*], [zu jeder Kante $(u,v)$ gibt es die Gegenkante $(v,u)$,],
    [*antisymmetrisch*], [zu keiner Kante $(u,v)$ gibt es die Gegenkante $(v,u)$, außer wenn $u = v$,],
    [*transitiv*], [gibt es einen Weg $u v w$, so gibt es auch die direkte Kante $(u,w)$,],
    [*total*], [je zwei Knoten $u$ und $v$ sind durch $(u,v)$ oder $(v,u)$ verbunden; für $u = v$ heißt das, dass an jedem Knoten eine Schlinge liegt.],
  )<lang>
]

#uebung[
  Betrachten Sie die Relationen aus @bspRelationen und darüber hinaus die *Disjunktheitsrelation* $D$ auf $2^ℕ$, definiert durch $M₁ D M₂ defiff M₁ ∩ M₂ = ∅$.

  Stellen Sie tabellarisch dar, welche der Relationen welche Eigenschaften aus @relationseigenschaftenA haben.
]<uebEigenschaften>

#loesung[
  #align(center, text(size: 0.85em, table(
    columns: 7,
    align: (left, center, center, center, center, center, center),
    column-gutter: 0.5em,
    table.header([], [refl.], [irrefl.], [symm.], [antis.], [trans.], [total]),
    table.hline(),
    [$divides$ auf $ℕ$], [✓], [–], [–], [✓], [✓], [–],
    [$<$ auf $ℤ$], [–], [✓], [–], [✓], [✓], [–],
    [$≤$ auf $ℤ$], [✓], [–], [–], [✓], [✓], [✓],
    [$=$ auf $ℕ$], [✓], [–], [✓], [✓], [✓], [–],
    [$⊆$ auf $2^({1,…,9})$], [✓], [–], [–], [✓], [✓], [–],
    [$D$ auf $2^ℕ$], [–], [–], [✓], [–], [–], [–],
    [$∅$ auf $∅$], [✓], [✓], [✓], [✓], [✓], [✓],
  )))
  Die letzte Zeile dient als Beispiel für folgende Bemerkung.
]

#bemerkung(slides: "titel")[Vermeintliche Gegenteile][
  An @uebEigenschaften sieht man, dass die Eigenschaften _reflexiv_ und _irreflexiv_ nicht Gegenteile voneinander sind. Die Eigenschaften können gleichzeitig vorliegen oder gleichzeitig nicht vorliegen. Dasselbe gilt für _symmetrisch_ und _antisymmetrisch_.
]

/*
#uebung[
  Welche Relationen lassen sich durch einen _ungerichteten_ Graphen darstellen?
]

#loesung[
  Wir können ungerichtete Graphen als gerichtete Graphen auffassen, wobei eine Kante ${u,v}$ den gerichteten Kanten $(u,v)$ und $(v,u)$ entspricht. Die Kantenrelation ist also notwendig symmetrisch. Weil wir keine Schlingen zugelassen haben, ist sie außerdem irreflexiv. Ungerichtete Graphen mit Knotenmenge $V$ entsprechen also genau den irreflexiven, symmetrischen Relationen auf $V$.
]*/
]

#if zeige(5, teil: 2) [
#teilstart(5, 4)
== Ordnungsrelationen

#definition[Quasi-, Halb- und Totalordnung][
  Sei $A$ eine Menge und $≼$ eine Relation auf $A$. Wir nennen $≼$ eine
  #table(
    columns: 2,
    align: (right, left),
    [Begriff], [Anforderungen an $≼$],
    table.hline(),
    [*Quasiordnung*], [reflexiv, transitiv],
    [*Halbordnung*], [reflexiv, transitiv, antisymmetrisch],
    [*Totalordnung*], [reflexiv, transitiv, antisymmetrisch, total],
  )
  Zwei Elemente $a,b ∈ A$ heißen *vergleichbar*, falls $a ≼ b$ oder $b ≼ a$ oder $a = b$ gilt, andernfalls *unvergleichbar*.#footnote[Eine Halbordnung ist also genau dann eine Totalordnung, wenn je zwei Elemente vergleichbar sind.]
]<ordnungen>

#uebung[
  Um welche Art von Ordnung handelt es sich jeweils?
  + $≤$ auf $ℕ$,
  + $<$ auf $ℕ$,
  + $⊆$ auf $2^ℕ$,
  + $divides$ auf $ℕ$,
  + $P$ auf ${0,1}^*$ mit $w P w' defiff w "ist Präfix von" w'$,
  + $R$ auf $ℤ$ mit $x R y defiff |x| ≤ |y|$.
]<uebOrdnungen>

#loesung[
  Die Eigenschaften lassen sich leicht prüfen:
  #align(center, text(size: 0.85em, table(
    columns: 6,
    align: (left, center, center, center, center, left),
    column-gutter: 0.5em,
    [], [refl.], [trans.], [antis.], [total], [stärkster erfüllter Begriff],
    table.hline(),
    [$≤$ auf $ℕ$], [✓], [✓], [✓], [✓], [Totalordnung],
    [$<$ auf $ℕ$], [–], [✓], [✓], [–], [keine Ordnung#footnote[Man nennt $<$ eine *strikte Totalordnung*, mit den Anforderungen _irreflexiv_, _transitiv_ und $∀a,b ∈ A: a ≠ b → (a R b ∨ b R a)$. Es gibt auch den Begriff der *strikten Halbordnung*, mit den Anforderungen _irreflexiv_ und _transitiv_. Die Unterschiede zu den nicht-strikten Varianten sind mathematisch uninteressant.]],
    [$⊆$ auf $2^ℕ$], [✓], [✓], [✓], [–], [Halbordnung],
    [$divides$ auf $ℕ$], [✓], [✓], [✓], [–], [Halbordnung],
    [$P$ auf ${0,1}^*$], [✓], [✓], [✓], [–], [Halbordnung],
    [$R$ auf $ℤ$], [✓], [✓], [–], [✓], [Quasiordnung],
  )))
  /*
  Wir begründen nur die überraschenden Einträge:
  - „$<$“ ist antisymmetrisch, weil die Prämisse $a < b ∧ b < a$ der Implikation unerfüllbar ist.
  - „$⊆$“ ist nicht total, weil ${1}$ und ${2}$ unvergleichbar sind.
  - „$divides$“ ist nicht total, weil $2$ und $3$ unvergleichbar sind.
  - „$divides$“ ist auf $ℕ$ antisymmetrisch: Für $a,b ∈ ℕ⁺$ folgt aus $a divides b$ und $b divides a$ schon $a = b$. Zur Null: $0 divides b$ erzwingt $b = 0$.
  - $R$ ist nicht antisymmetrisch, denn ${1} R {2}$ und ${2} R {1}$, aber ${1} ≠ {2}$.*/
]

=== Erreichbarkeit in gerichteten Graphen

#definition[Erreichbarkeit in gerichteten Graphen][
  Sei $G = (V,E)$ ein gerichteter Graph und seien $u,v ∈ V$. Wir schreiben
  $ u ⇝_G v defiff "es gibt einen gerichteten Weg von" u "nach" v $
  und sagen dann, $v$ ist von $u$ aus *erreichbar*. Ist $G$ aus dem Zusammenhang klar, schreiben wir nur $u ⇝ v$.
]<erreichbarkeitgerichtet>

#satz[
  Für jeden gerichteten Graphen $G = (V,E)$ ist $⇝_G$ eine Quasiordnung auf $V$.
]<erreichbarkeitQuasi>

#beweis[
  / Reflexivität: Sei $v ∈ V$. Die einelementige Folge $v$ ist ein gerichteter Weg der Länge $ℓ = 0$ von $v$ nach $v$. Er bezeugt $v ⇝ v$.
  / Transitivität: Gelte $u ⇝ v$ und $v ⇝ w$. Das heißt, es gibt einen Weg von $u$ nach $v$ sowie einen Weg von $v$ nach $w$. Durch Aneinanderhängen ergibt sich ein Weg von $u$ nach $w$. Damit gilt $u ⇝ w$.#qedhere
]

#definition[Azyklisch, DAG][
  Ein gerichteter Graph ohne gerichtete Kreise heißt *azyklisch* oder *directed acyclic graph* (kurz *DAG*).
]<dag>

#lemma[
  Sei $G = (V,E)$ ein gerichteter Graph. Wenn $G$ einen gerichteten Zyklus positiver Länge enthält, dann enthält $G$ auch einen gerichteten Kreis.
]<zyklusGibtKreis>

#beweis[
  Der Beweis ist sehr ähnlich zu @wegPfad und verwendet das Extremalprinzip. Ein gerichteter Zyklus _kürzester_ positiver Länge ist ein gerichteter Kreis.
]

#satz[
  Wenn $G = (V,E)$ ein DAG ist, so ist $⇝_G$ eine Halbordnung auf $V$.
]<dagHalbordnung>

#beweis[
  Nach @erreichbarkeitQuasi ist $⇝_G$ eine Quasiordnung. Zu zeigen bleibt die Antisymmetrie. Wir zeigen die Kontraposition: Ist $⇝_G$ nicht antisymmetrisch, so hat $G$ einen gerichteten Kreis, ist also kein DAG.

  Sei also $⇝_G$ nicht antisymmetrisch. Dann gibt es $u,v ∈ V$ mit $u ≠ v$, $u ⇝ v$ sowie $v ⇝ u$. Es ergeben sich also gerichtete Wege von $u$ nach $v$ sowie von $v$ nach $u$. Hängen wir sie zusammen, ergibt sich ein gerichteter Zyklus der Länge mindestens $2$. Nach @zyklusGibtKreis enthält $G$ also einen gerichteten Kreis.
]

/*
#bemerkung[
  Zeigen Sie: Die Umkehrung von @dagHalbordnung gilt nicht (aus spitzfindigen Gründen).
]

#loesung[
  Nehmen wir einen beliebigen DAG (dessen Erreichbarkeitsrelation also eine Halbordnung ist) und fügen Schlingen hinzu, so ist der resultierende Graph kein DAG mehr. Die Erreichbarkeitsrelation ist aber immer noch die gleiche, also immer noch eine Halbordnung.
]*/

#beispiel(slides: "titel")[Abhängigkeiten][
  Ein DAG drückt häufig zeitliche oder logische Abhängigkeiten aus. Ein Beispiel ist @modulDag. Ein gerichteter Kreis wäre eine zirkuläre Abhängigkeit und damit problematisch.
]

#abbildung(slides: 1, caption: [
  Einige Informatikmodule. Eine Kante von $a$ nach $b$ bedeutet, dass $b$ auf den Inhalten von $a$ aufbaut.
])[#textgraphbild(
  (
    "PSE": (-2.0, 3.0), "LDS": (2.0, 3.0),
    "DSA": (-2.0, 1.5), "FSB": (2.0, 1.5),
    "PPR": (-2.0, 0.0), "KTA": (2.0, 0.0),
  ),
  (
    ("PSE", "DSA"), ("LDS", "DSA"), ("LDS", "FSB"),
    ("DSA", "PPR"), ("DSA", "KTA"), ("FSB", "KTA"),
    ("LDS", "PPR"),
  ),
  beschriftung: (
    "PSE": [Programmierung und\ Software-Entwicklung (PSE)],
    "LDS": [Logik & Diskrete\ Strukturen (LDS)],
    "DSA": [Datenstrukturen und\ Algorithmen (DSA)],
    "FSB": [Formale Sprachen &\ Berechenbarkeit (FSB)],
    "PPR": [Programmierprojekt (PPR)],
    "KTA": [Komplexitätstheorie\ & Algorithmik (KTA)],
  ),
  gerichtet: true,
)]<modulDag>

#bemerkung(slides: "titel")[Topologische Sortierung][
  Eine *topologische Sortierung* einer Halbordnung $≼$ auf einer endlichen Menge $A$ ist eine Totalordnung $⊑$ auf $A$ mit $"≼" ⊆ "⊑"$ (d.h. aus $a ≼ b$ folgt $a ⊑ b$). Ist $≼$ die Erreichbarkeitsrelation in @modulDag, so entspricht $⊑$ einer Reihenfolge, in der man die Module belegen kann, also z.B.
  $ "LDS" ⊑ "FSB" ⊑ "PSE" ⊑ "DSA" ⊑ "PPR" ⊑ "KTA". $
  Wie man eine solche Reihenfolge findet, ist Thema der Vorlesung Datenstrukturen und Algorithmen.
]

#bemerkung(slides: "titel")[Hasse-Diagramm][
  Eine sparsame visuelle Darstellung einer Halbordnung $≼$ auf einer endlichen Menge ist das *Hasse-Diagramm* — ein bestimmter gerichteter Graph. Eine Kante $(a,b)$ drückt $a ≼ b$ aus. Man lässt aber alle Kanten weg, die sich aus Reflexivität und Transitivität automatisch ergeben. Die Richtung der Kanten ist implizit von unten nach oben. Die Erreichbarkeitsrelation ist genau $≼$.
]

#abbildung(slides: 1, caption: [
  Hasse-Diagramm der Teilmengenrelation $⊆$ auf $2^({1,2,3})$.
])[#textgraphbild(
  (
    "e": (0, 0),
    "a": (-1.3, 1.1), "b": (0, 1.1), "c": (1.3, 1.1),
    "ab": (-1.3, 2.2), "ac": (0, 2.2), "bc": (1.3, 2.2),
    "abc": (0, 3.3),
  ),
  (
    ("e", "a"), ("e", "b"), ("e", "c"),
    ("a", "ab"), ("a", "ac"), ("b", "ab"), ("b", "bc"), ("c", "ac"), ("c", "bc"),
    ("ab", "abc"), ("ac", "abc"), ("bc", "abc"),
  ),
  beschriftung: (
    "e": $∅$,
    "a": ${1}$, "b": ${2}$, "c": ${3}$,
    "ab": ${1,2}$, "ac": ${1,3}$, "bc": ${2,3}$,
    "abc": ${1,2,3}$,
  ),
)]<hasseTeilmengen>

#abbildung(slides: 1, caption: [
  Hasse-Diagramm der Teilbarkeitsrelation $divides$ auf ${0,1,…,12}$. Wegen $a ⋅ 0 = 0$ gilt $a divides 0$ für jedes $a$; die $0$ ist also das größte Element.
])[#textgraphbild(
  (
    "1": (0, 0),
    "2": (-2.1, 1.3), "5": (-1.0, 1.3), "3": (0.5, 1.3), "7": (1.9, 1.3), "11": (2.8, 1.3),
    "4": (-2.5, 2.6), "10": (-1.3, 2.6), "6": (0.0, 2.6), "9": (1.0, 2.6),
    "8": (-2.5, 3.9), "12": (-1.2, 3.9),
    "0": (0.3, 5.3),
  ),
  (
    ("1", "2"), ("1", "3"), ("1", "5"), ("1", "7"), ("1", "11"),
    ("2", "4"), ("2", "6"), ("2", "10"),
    ("3", "6"), ("3", "9"),
    ("5", "10"),
    ("4", "8"), ("4", "12"), ("6", "12"),
    ("7", "0"), ("8", "0"), ("9", "0"), ("10", "0"), ("11", "0"), ("12", "0"),
  ),
)]<hasseTeiler>

== Äquivalenzrelationen

#skript[
  Oft wollen wir Objekte als gleich behandeln, obwohl sie es eigentlich nicht sind. Informell sprechen wir von Gleichheit _bis auf_ etwas#footnote[Jargonhaft spricht man manchmal von Gleichheit _modulo_ etwas.]. Äquivalenzrelationen fassen diese Idee präzise.
]

#beispiel(slides: "titel")[Gleichheit „bis auf“][
  Die Dreiecke in @abbGleichBisAuf sind kongruent, also gleich _bis auf_ Verschieben, Drehen und Spiegeln. Die beiden Graphen sind gleich _bis auf_ die Namen der Knoten (siehe @isomorphismus).
  Die Wörter `Apfel` und `aPFEl` sind gleich _bis auf_ Groß- und Kleinschreibung. Für eine Suchfunktion ist das relevant: Suchen Sie nach `Apfel`, so sollte die Suche auch `aPFEl` finden; beide Wörter sind _äquivalent_. Der _Repräsentant_ `Apfel` steht stellvertretend für eine Menge von Wörtern -- seine _Äquivalenzklasse_.
]<bspGleichBisAuf>

#abbildung(slides: 1, caption:[Drei Beispiele für „gleich bis auf …“.])[
  #set par(justify: false)
  #grid(
    columns: 3,
    column-gutter: 1em,
    row-gutter: 5pt,
    align: center,
    kongruenzbild(),
    stack(dir: ltr, spacing: 0.6em,
      graphbild(
        ("1": (0, 1.1), "2": (1.1, 1.1), "3": (1.1, 0), "4": (0, 0)),
        (("1", "2"), ("2", "3"), ("3", "4"), ("4", "1")),
      ),
      graphbild(
        ("A": (0, 1.1), "B": (1.1, 1.1), "C": (0, 0), "D": (1.1, 0)),
        (("A", "B"), ("B", "D"), ("D", "C"), ("C", "A")),
      ),
    ),
    [`Apfel` \ `aPFEl` \ `APFEL` \ `apfel`],
    [gleich bis auf Verschieben, Drehen und Spiegeln],
    [gleich bis auf Umbenennen der Knoten],
    [gleich bis auf Groß- und Kleinschreibung]
  )
]<abbGleichBisAuf>

#definition[Äquivalenzrelation][
  Sei $A$ eine Menge. Eine Relation $~$ auf $A$ heißt *Äquivalenzrelation*, wenn sie reflexiv, symmetrisch und transitiv ist (siehe @relationseigenschaftenA).
]<aequivalenzrelation>

#satz[
  Auf jeder Menge $A$ ist die Gleichheit eine Äquivalenzrelation.
]<gleichheitAequivalenz>
#beweis[
  Wir prüfen Reflexivität, Symmetrie und Transitivität der Gleichheit. Für alle $a,b,c ∈ A$ gilt:
  $ a = a, quad quad a = b ⇔ b = a, quad quad a = b ∧ b = c ⇒ a = c. qedhere $
]

#definition[Äquivalenzklasse, Repräsentant][
  Sei $~$ eine Äquivalenzrelation auf $A$ und $a ∈ A$. Die *Äquivalenzklasse* von $a$ ist
  $ [a]_~ := {b ∈ A | a ~ b}. $
  Die Elemente einer Äquivalenzklasse sind ihre *Repräsentanten*. Die Menge der Äquivalenzklassen
  $ quot(A, ~) := {[a]_~ | a ∈ A} $
  heißt *Quotientenmenge*, gesprochen „$A$ modulo $~$“. Wir schreiben $[a]$ statt $[a]_~$, wenn die Relation aus dem Kontext klar ist.
]<aequivalenzklasse>

#lemma[Eigenschaften von Äquivalenzklassen][
  #set enum(numbering: "(1)")
  Sei $~$ eine Äquivalenzrelation auf $A$ und seien $a, b ∈ A$. Dann gilt:
  + $a ∈ [a]$.
  + $a ~ b ⇔ [a] = [b]$.
  + Aus $[a] ∩ [b] ≠ ∅$ folgt $[a] = [b]$.
]<klassenEigenschaften>

#beweis[
  #set enum(numbering: "(1)")
  + Wegen der Reflexivität gilt $a ~ a$, also $a ∈ [a]$.
  + / $⇒$: Gelte $a ~ b$. Für jedes $c ∈ [b]$ gilt $b ~ c$ und mit der Transitivität $a ~ c$, also $c ∈ [a]$. Das zeigt $[b] ⊆ [a]$. Wegen der Symmetrie gilt auch $b ~ a$, und dasselbe Argument mit vertauschten Rollen liefert $[a] ⊆ [b]$. Also gilt $[a] = [b]$.
    / $⇐$: Nach (1) gilt $b ∈ [b] = [a]$, also $a ~ b$.
  + Sei $c ∈ [a] ∩ [b]$. Dann gilt $a ~ c$ und $b ~ c$, mit der Symmetrie also auch $c ~ b$ und mit der Transitivität $a ~ b$. Nach (2) folgt $[a] = [b]$. #qedhere
]

#bemerkung[Kanonische Projektion][
  Ist $~$ eine Äquivalenzrelation auf $A$, dann nennt man die Abbildung $π : A → quot(A, ~)$ mit $a ↦ [a]_~$ die _kanonische Projektion_. Nach @klassenEigenschaften (2) gilt dann
  $ a ~ b ⇔ π(a) = π(b). $
  Jede Äquivalenzrelation lässt sich also durch eine Funktion definieren. Folgender Satz zeigt, dass umgekehrt jede Funktion eine Äquivalenzrelation definiert.
]

#satz[Äquivalenzrelationen aus Funktionen][
  Sei $f : A → K$ eine Funktion und $~$ die Relation auf $A$ mit
  $ a ~ b defiff f(a) = f(b). $
  Dann ist $~$ eine Äquivalenzrelation. Ihre Äquivalenzklassen sind die Urbilder $f^(-1)({k})$ für $k ∈ f(A)$.
]<induziert>

#beweis[
  Dass $~$ eine Äquivalenzrelation ist, folgt daraus, dass die Gleichheit auf $K$ eine Äquivalenzrelation ist (@gleichheitAequivalenz). Exemplarisch für die Transitivität:
  $
    a ~ b ∧ b ~ c ⇒ f(a) = f(b) ∧ f(b) = f(c) ⇒ f(a) = f(c) ⇒ a ~ c.
  $
  Die Äquivalenzklassen sind:
  $
    quot(A, ~) &= {[a] | a ∈ A} = {{b ∈ A | a ~ b} | a ∈ A} && #weil[Def. $~$] \
               &= {{b ∈ A | f(a) = f(b)} | a ∈ A} && #weil[Def. Urbild] \
               &= {f^(-1)({f(a)}) | a ∈ A} \
               &= {f^(-1)({k}) | k ∈ f(A)}.
  $
  Im letzten Schritt durchläuft $f(a)$ genau die Menge $f(A)$, wenn $a$ die Menge $A$ durchläuft.
]

#bemerkung(slides: "titel")[$f$ vergisst das Unwesentliche][
  Die Funktion $f$ vergisst genau die Information, die $~$ für unwesentlich erklärt. Wählen wir als $f$ die Funktion, die einen String in Großbuchstaben verwandelt (z.B. $f(#[`ApFel`]) = #[`APFEL`]$), dann ergibt sich über @induziert die Äquivalenzrelation $~$, die Strings für äquivalent erklärt, wenn sie sich nur in Groß- und Kleinschreibung unterscheiden (z.B. $#[`apfel`] ~ #[`apFEL`]$).
]

#definition[Partition][
  Sei $A$ eine Menge. Eine Menge $𝒵 ⊆ 2^A$ heißt *Partition* (auch *Zerlegung*) von $A$, wenn gilt:
  #set enum(numbering: "(1)")
  + $∅ ∉ 𝒵$, und
  + jedes $a ∈ A$ liegt in genau einem $Z ∈ 𝒵$.
  Die Elemente von $𝒵$ heißen *Teile* der Partition.
]<partition>

#beispiel[
  Sei
  $ M := {"à","â","å","b","c","ç","d","e","è"}. $
  Sei $~$ die Äquivalenzrelation auf $M$, bei der zwei Buchstaben genau dann in Relation stehen, wenn sie artgleich sind. Als gerichteter Graph dargestellt ergibt sich:
  #align(center, graphbild(
    (
      "à": (0, 0), "â": (1.2, 0), "å": (0.6, -1.05),
      "b": (2.5, -0.5),
      "c": (3.8, -0.5), "ç": (4.8, -0.5),
      "d": (6.1, -0.5),
      "e": (7.4, -0.5), "è": (8.4, -0.5),
    ),
    (
      ("à", "à"), ("â", "â"), ("å", "å"),
      ("à", "â"), ("â", "à"), ("à", "å"), ("å", "à"), ("â", "å"), ("å", "â"),
      ("b", "b"),
      ("c", "c"), ("ç", "ç"), ("c", "ç"), ("ç", "c"),
      ("d", "d"),
      ("e", "e"), ("è", "è"), ("e", "è"), ("è", "e"),
    ),
    gerichtet: true,
    radius: 0.22,
    schlingen: ("à": 135deg, "â": 45deg, "å": 270deg),
  ))
  Die Menge der Äquivalenzklassen ist
  $ quot(M, ~) = {{"à","â","å"},{"b"},{"c","ç"},{"d"},{"e","è"}}. $
  Die Relation $~$ geht im Sinne von @induziert aus der Funktion $f : M → {"A", …, "E"}$ hervor, die jedem Buchstaben seinen Grundbuchstaben zuordnet; als binäre Relation dargestellt:
  #align(center, relationsbild(
    ("à", "â", "å", "b", "c", "ç", "d", "e", "è"),
    ("A", "B", "C", "D", "E"),
    (
      ("à", "A"), ("â", "A"), ("å", "A"),
      ("b", "B"),
      ("c", "C"), ("ç", "C"),
      ("d", "D"),
      ("e", "E"), ("è", "E"),
    ),
    abstand: 0.45, breite: 1.8, mittig: true,
  ))
  Für $x, y ∈ M$ gilt nämlich $x ~ y ⇔ f(x) = f(y)$.
  Die Menge $quot(M, ~)$ ist eine Partition von $M$ in artgleiche Buchstaben. Der folgende Satz zeigt, dass das kein Zufall ist: Partitionen und Äquivalenzrelationen sind zwei Sichtweisen auf dasselbe Konzept.
]

#satz[Äquivalenzrelationen und Partitionen][
  #set enum(numbering: "(1)")
  Sei $A$ eine Menge.
  + Ist $~$ eine Äquivalenzrelation auf $A$, so ist $quot(A, ~)$ eine Partition von $A$.
  + Ist $𝒵$ eine Partition von $A$, so ist
    $ a ≡_𝒵 b defiff ∃Z ∈ 𝒵: a ∈ Z ∧ b ∈ Z $
    eine Äquivalenzrelation auf $A$.
]<partitionAequivalenz>

#beweis[
  #set enum(numbering: "(1)")
  + Wir prüfen die beiden Bedingungen aus @partition. Zu Bedingung (1): Jede Klasse $[a] ∈ quot(A, ~)$ enthält $a$ und ist daher nicht leer. Zu Bedingung (2): Jedes $a ∈ A$ liegt in einer Klasse, nämlich in $[a]$. Liegt $a$ in zwei Klassen $[b]$ und $[c]$, so ist $[b] ∩ [c] ≠ ∅$, und nach @klassenEigenschaften (3) gilt $[b] = [c]$. Also liegt $a$ in genau einer Klasse.
  + Für $x ∈ A$ sei $Z_x$ der eindeutige Teil von $𝒵$, der $x$ enthält. Für $Z ∈ 𝒵$ ist dann die Aussage $x ∈ Z$ äquivalent zu $Z = Z_x$. Damit vereinfacht sich die Definition der Relation $≡_𝒵$:
    $ a ≡_𝒵 b &defiff ∃Z ∈ 𝒵: a ∈ Z ∧ b ∈ Z && #weil[$x ∈ Z ⇔ Z = Z_x$] \
              &⇔ ∃Z ∈ 𝒵: Z = Z_a ∧ Z = Z_b \
              &⇔ Z_a = Z_b. $
    Mit der Funktion $f : A → 𝒵$, $x ↦ Z_x$ gilt also
    $ a ≡_𝒵 b ⇔ f(a) = f(b). $
    Nach @induziert ist $≡_𝒵$ daher eine Äquivalenzrelation.#qedhere
]

#bemerkung(slides: "titel")[$quot(A, ≡_𝒵) = 𝒵$ und $nrm(≡_(quot(A, ~))) = nrm(~)$][
  Die beiden Konstruktionen in @partitionAequivalenz machen einander rückgängig. Formal stimmen die Partitionen $quot(A, ≡_𝒵)$ und $𝒵$ überein, und die Relationen $≡_(quot(A, ~))$ und $~$ stimmen überein.
  // Beweis rausgekürzt, siehe unten.
]

/* Beweis der Bemerkung:
+ Für die erste Gleichung verwenden wir die Notation aus (2):
    $ quot(A, ≡_𝒵) &= {[a]_(≡_𝒵) | a ∈ A} && #weil[Def. $[a]$] \
                   &= {{b ∈ A | a ≡_𝒵 b} | a ∈ A} && #weil[nach (2)] \
                   &= {{b ∈ A | Z_a = Z_b} | a ∈ A} && #weil[$Z_a = Z_b ⇔ b ∈ Z_a$] \
                   &= {Z_a | a ∈ A} = 𝒵. $
    Für die zweite Gleichung zeigen wir, dass beide Relationen dieselben Paare enthalten. Für $a, b ∈ A$ gilt
    $
      a ≡_(quot(A, ~)) b defiff& ∃Z ∈ quot(A, ~): a ∈ Z ∧ b ∈ Z && #weil[Def. $quot(A, ~)$] \
                         ⇔& ∃c ∈ A: a ∈ [c] ∧ b ∈ [c] && #weil[Def. $[c]$] \
                         ⇔& ∃c ∈ A: c ~ a ∧ c ~ b && #weil[Symmetrie] \
                         ⇔& ∃c ∈ A: a ~ c ∧ c ~ b \
                         ⇔& a ~ b.
    $
    Im letzten Schritt folgt „$⇒$“ aus der Transitivität, und für „$⇐$“ wählt man $c := b$ und benutzt $b ~ b$ (Reflexivität).
*/

#bemerkung(slides: "titel")[Modulorechnung][
  In @sec:modulo sehen wir die _Modulorechnung_. Dort liegt neben einer Äquivalenzrelation zusätzliche Struktur vor.
]

=== Zusammenhangskomponenten

#definition[Erreichbarkeit in ungerichteten Graphen][
  Sei $G = (V,E)$ ein ungerichteter Graph. Für $v,w ∈ V$ schreiben wir $v ↭_G w$, falls es einen Weg von $v$ nach $w$ gibt. Wenn klar ist, welcher Graph gemeint ist, lassen wir den Index weg.
]<erreichbarkeitungerichtet>

#satz[
  Für jeden ungerichteten Graphen $G = (V,E)$ ist $↭_G$ eine Äquivalenzrelation auf $V$.
]<erreichbarkeitAequivalenz>

#beweis[
  / Reflexivität: Die einelementige Folge $v$ ist ein Weg der Länge $0$ von $v$ nach $v$.
  / Symmetrie: Angenommen $v ↭ w$. Kanten sind ungerichtet, also können wir den Weg von $v$ nach $w$ umkehren, um einen Weg von $w$ nach $v$ zu erhalten.#footnote[Diese Symmetrie rechtfertigt das symmetrische Symbol $↭$.] Also gilt $w ↭ v$.
  / Transitivität: Angenommen $u ↭ v$ und $v ↭ w$. Den Weg von $u$ nach $v$ und den Weg von $v$ nach $w$ können wir zu einem Weg von $u$ nach $w$ zusammensetzen. Also gilt $u ↭ w$.#qedhere
]

#definition[Zusammenhangskomponente][
  Sei $G = (V,E)$ ein ungerichteter Graph. Die Elemente von $quot(V, ↭_G)$, also die Äquivalenzklassen, heißen *Zusammenhangskomponenten* von $G$.
]<zhk>

#abbildung(slides: 0, caption: [
  Ein Graph mit Zusammenhangskomponentenmenge $quot(V, ↭) = {{1,2,3,4}, {5,6,7}, {8}}$.
])[#graphbild(
  (
    "1": (0, 0.9), "2": (1.1, 0.9), "3": (0.55, 0), "4": (1.6, -0.3),
    "5": (2.8, 0.8), "6": (3.7, 0.3), "7": (2.9, -0.3),
    "8": (4.6, 0.6),
  ),
  (("1", "2"), ("1", "3"), ("2", "3"), ("3", "4"), ("5", "6"), ("6", "7")),
)]<zhkbild>

#lemma[
  Sei $A$ eine nichtleere Menge und $~$ eine Äquivalenzrelation auf $A$. Dann gilt:
  $ nrm(~) = A × A ⇔ |quot(A,~)| = 1. $
]<uebEineKlasse>

#beweis[
  $
      & nrm(~) = A × A && #weil[Def. $[a]$] \
    ⇔ & ∀a ∈ A: [a] = A && #weil[$A ≠ ∅$] \
    ⇔ & quot(A,~) = {A} \
    ⇔ & |quot(A,~)| = 1.
  $
  Die Rückrichtung im letzten Schritt folgt, weil $quot(A,~)$ nach @partitionAequivalenz (1) eine Partition von $A$ ist und ihr einziger Teil daher jedes $a ∈ A$ enthält.
]

#korollar[
  Ein ungerichteter Graph ist genau dann zusammenhängend, wenn er genau eine Zusammenhangskomponente hat.
]

#beweis[
  Sei $G = (V,E)$ ein ungerichteter Graph. Nach @wegPfad ist $G$ genau dann zusammenhängend, wenn $nrm(↭_G) = V × V$ gilt. Wegen $V ≠ ∅$ folgt die Behauptung mit @uebEineKlasse.
]



#uebung[
  Sei $R$ eine Quasiordnung auf einer Menge $A$. Zeigen Sie, dass $R ∩ R^(-1)$ eine Äquivalenzrelation auf $A$ ist.
]<uebQuasiAequivalenz>

#loesung[
  Sei $S := R ∩ R^(-1)$. Für beliebige $a,b ∈ A$ gilt
    $ a S b ⇔ a R b ∧ b R a. $
  / Reflexivität: Als Quasiordnung ist $R$ reflexiv. Aus $a R a$ folgt also $a S a$.
  / Symmetrie: Dies gilt sogar für jede Relation $R$:
  $ a S b ⇔ a R b ∧ b R a ⇔ b R a ∧ a R b ⇔ b S a. $
  / Transitivität: Es gilt:
  $   &a S b ∧ b S c &&#weil[Def. von $S$]\
    ⇔&a R b ∧ b R a ∧ b R c ∧ c R b &&#weil[Trans. von $R$]\
    ⇒&a R c ∧  c R a&&#weil[Def. von $S$]\
    ⇒&a S c. $
  Damit ist $S$ reflexiv, symmetrisch und transitiv, also eine Äquivalenzrelation.
]

#korollar[
  Sei $G = (V,E)$ ein _gerichteter_ Graph. Dann ist $nrm(↭_G) := nrm(⇝_G) ∩ nrm(⇝_G^(-1))$ eine Äquivalenzrelation auf $V$.#footnote[Für $u ↭_G v$ wird also ein gerichteter Weg von $u$ nach $v$ und ein gerichteter Weg von $v$ nach $u$ verlangt.]
]<starkAequivalenz>

#beweis[
  Nach @erreichbarkeitQuasi ist $⇝_G$ eine Quasiordnung. Die Behauptung folgt mit @uebQuasiAequivalenz.
]

#definition[Starke Zusammenhangskomponente][
  Sei $G$ ein gerichteter Graph. Die Äquivalenzklassen von $↭_G$ heißen *starke Zusammenhangskomponenten* von $G$.
]<starkeZhk>

#definition[Zusammenhang von gerichteten Graphen][
  Ein gerichteter Graph $G = (V,E)$ heißt *zusammenhängend*, wenn der zugehörige ungerichtete Graph $(V,{{u,w} | (u,w) ∈ E, u ≠ w})$ zusammenhängend ist. Er heißt *stark zusammenhängend*, wenn es genau eine starke Zusammenhangskomponente gibt.
]<zusammenhangGerichtet>

#beispiel[
  Folgender gerichteter Graph hat die starken Zusammenhangskomponenten ${1,2,3}$, ${4,5}$, ${6}$ und ${7}$.
  $ #graphbild(
    (
      "1": (0, 0), "2": (1.1, 0.7), "3": (1.1, -0.7),
      "4": (2.5, 0.7), "5": (2.5, -0.7),
      "7": (3.9, 0.7), "6": (3.9, -0.7),
    ),
    (
      ("1", "2"), ("2", "3"), ("3", "1"), ("2", "4"),
      ("4", "5"), ("5", "4"), ("4", "7"), ("7", "6"), ("5", "6"),
    ),
    gerichtet: true,
    radius: 0.22,
  ) $
  Er ist zusammenhängend, aber nicht stark zusammenhängend.
]

=== Graphisomorphie

#definition[Graphisomorphismus][
  Seien $G_1 = (V_1,E_1)$ und $G_2 = (V_2,E_2)$ Graphen. Ein *Isomorphismus* von $G_1$ nach $G_2$ ist eine bijektive Abbildung $φ: V_1 → V_2$ mit
  $ ∀v,w ∈ V_1: quad {v,w} ∈ E_1 ↔ {φ(v),φ(w)} ∈ E_2. $
  Wir schreiben $G_1 ≅ G_2$, falls ein solcher Isomorphismus existiert, und nennen $G_1$ und $G_2$ dann *isomorph*.
]<isomorphismus>

#beispiel[
  Die folgenden beiden Graphen sind isomorph.
  #align(center, grid(
    columns: 2,
    column-gutter: 3em,
    align: horizon,
    $G₁ = #graphbild(kreis-knoten(6), kreis-kanten(6) + (("1", "4"), ("2", "5"), ("3", "6")))$,
    $G₂ = #graphbild(
        ("a": (0, 1.2), "b": (0, 0.6), "c": (0, 0), "d": (1.5, 1.2), "e": (1.5, 0.6), "f": (1.5, 0)),
        (("a","d"),("a","e"),("a","f"),("b","d"),("b","e"),("b","f"),("c","d"),("c","e"),("c","f")),
    )$
  ))
  Ein passender Isomorphismus $φ : {1,…,6} → {a,…,f}$ von $G₁$ nach $G₂$ ist gegeben durch
  $ φ = {(1,a),(2,d),(3,b),(4,e),(5,c),(6,f)}. $
]

#bemerkung(slides: "titel")[Gleich bis auf Knotennamen][
  Isomorphe Graphen sind „derselbe Graph mit anderen Knotennamen“. Jede Eigenschaft, die sich ohne Rückgriff auf die Knotennamen formulieren lässt, hat ein Graph daher genau dann, wenn jeder zu ihm isomorphe Graph sie hat. Beispiele sind die Knoten- und Kantenzahl, das Vorkommen von Knoten bestimmten Grades, das Vorkommen von Wegen und Kreisen bestimmter Länge und der Zusammenhang.
]<invarianten>

#uebung[
  Begründen Sie, dass die folgenden beiden Graphen _nicht_ isomorph sind.
  #align(center, grid(
    columns: 2,
    column-gutter: 3em,
    graphbild(
      doppelfuenfeck-knoten(), prisma-kanten, beschriftung: false, radius: 0.1,
    ),
    graphbild(doppelfuenfeck-knoten(), petersen-kanten, beschriftung: false, radius: 0.1),
  ))
]

#loesung[
  Die naheliegenden Invarianten helfen nicht weiter: Beide Graphen haben $10$ Knoten und $15$ Kanten, und jeder Knoten hat Grad $3$. Aber das Fünfecksprisma (links) enthält Kreise der Länge vier. Ein Isomorphismus müsste solche Kreise erhalten. Der Petersen-Graph (rechts) enthält aber keine Kreise der Länge vier.#footnote[Ein formales Argument ist leicht möglich, aber hier nicht das Thema.]
]

#satz[
  Sei $𝒢 := {(V,E) | (V,E) "ist ein Graph mit" V ⊆ ℕ}$. Dann ist $≅$ eine Äquivalenzrelation auf $𝒢$.
]<isoAequivalenz>

#beweis[
  / Reflexivität: Die Identität $id_V$ ist ein Isomorphismus von $G = (V,E)$ nach $G$.
  / Symmetrie: Sei $φ$ ein Isomorphismus von $G_1$ nach $G_2$. Als Bijektion hat $φ$ eine Umkehrfunktion $φ^(-1): V_2 → V_1$ (siehe @umkehrfunktion), die ebenfalls bijektiv ist. Für $v', w' ∈ V_2$ seien $v := φ^(-1)(v')$ und $w := φ^(-1)(w')$. Dann gilt
    $ {v', w'} ∈ E_2 &⇔ {φ(v), φ(w)} ∈ E_2\ &⇔ {v, w} ∈ E_1 ⇔ {φ^(-1)(v'),φ^(-1)(w')} ∈ E_1. $
    Also ist $φ^(-1)$ ein Isomorphismus von $G_2$ nach $G_1$.
  / Transitivität: Ist $φ$ ein Isomorphismus von $G_1$ nach $G_2$ und $ψ$ einer von $G_2$ nach $G_3$, so ist $ψ ∘ φ$ bijektiv (siehe @verkettungBij), und für $v, w ∈ V_1$ gilt
    $ {v, w} ∈ E_1 &⇔ {φ(v), φ(w)} ∈ E_2\
     &⇔ {ψ(φ(v)), ψ(φ(w))} ∈ E_3. $
     Also ist $ψ ∘ φ$ ein Isomorphismus von $G_1$ nach $G_3$. #qedhere
]

#bemerkung[Die Menge aller Graphen?][
  Wir haben uns auf die Menge $𝒢$ eingeschränkt, weil die Gesamtheit aller Graphen keine Menge bildet, was für unseren Begriff von Relation aber nötig ist. Verloren geht dadurch nichts: Jeder Graph ist isomorph zu einem Graphen aus $𝒢$, man nummeriert einfach die Knoten durch.
]

#definition[Unbeschrifteter Graph][
  Ein *unbeschrifteter Graph* (englisch „unlabeled graph“) ist eine Äquivalenzklasse bezüglich Isomorphie, also ein Element von
  $quot(𝒢, ≅).$
]<unbeschriftet>

#bemerkung[„Der Pfad $P_5$“][
  In der Galerie in @galerie haben wir bereits Graphen ohne Beschriftungen gemalt. Tatsächlich ist z.B. mit $P_5$ am ehesten der entsprechende unbeschrifteter Graph gemeint, d.h. eine Äquivalenzklasse. Die Definition mit Knotenmenge ${1,2,3,4,5}$ in @graphengallerie-uebung liefert nur einen von vielen möglichen Repräsentanten.
]

#uebung[
  Bestimmen Sie alle unbeschrifteten Graphen mit $4$ Knoten und $3$ Kanten.
]<uebVierKnoten>

#loesung[
  Durch Ausprobieren findet man drei Klassen:
  #align(center, grid(
    columns: 3,
    column-gutter: 3em,
    row-gutter: 0.6em,
    align: center + horizon,
    graphbild(("a": (0, 0), "b": (0.9, 0), "c": (0.45, 0.75), "d": (1.6, 0.4)),
      (("a", "b"), ("b", "c"), ("c", "a")), beschriftung: false, radius: 0.1),
    graphbild(("a": (0, 0), "b": (0.6, 0.5), "c": (1.2, 0), "d": (1.8, 0.5)),
      (("a", "b"), ("b", "c"), ("c", "d")), beschriftung: false, radius: 0.1),
    graphbild(("m": (0.6, 0.35), "a": (0, 0), "b": (1.2, 0), "c": (0.6, 1.0)),
      (("m", "a"), ("m", "b"), ("m", "c")), beschriftung: false, radius: 0.1),
    [Dreieck und isolierter Knoten], [Pfad $P_4$], [Stern $S_3$],
  ))
  Dass es keine weiteren gibt, kann man durch Fallunterscheidung zeigen (Gibt es einen Knoten von Grad 0? Gibt es einen Knoten von Grad 3?).
]
]

#if zeige(6) [
#kapitelstart(6)
#slidebreak()
= Mächtigkeit und (Über-)Abzählbarkeit
<sec:cardinality>

#skript[
  Wir haben bereits die Schreibweise $|A| = n$ verwendet für „$A$ hat $n$ Elemente“. Wir haben aber nie definiert, was „$n$ Elemente haben“ bedeutet. Das holen wir jetzt nach: Wir definieren $|A|$ formal und prüfen, dass die Definition zu unserer bisherigen Vorstellung passt.
]

== Eine Vorbereitung

#satz[Cantor-Schröder-Bernstein][
  Seien $A$ und $B$ Mengen, $f : A → B$ injektiv sowie $g : B → A$ injektiv. Dann gibt es auch eine Bijektion $h : A → B$.
]<csb>


#beweis[
  Wir nehmen ohne Einschränkung an, dass $A$ und $B$ disjunkt sind#footnote[Andernfalls betrachten wir die disjunkten Mengen $A' = A × {1}$ sowie $B' = B × {2}$. Seien $ι_A : A → A × {1}$ mit $a ↦ (a,1)$ und $ι_B : B → B × {2}$ mit $b ↦ (b,2)$. Dann ist $ι_B ∘ f ∘ ι_A^(-1) : A' → B'$ injektiv und $ι_A ∘ g ∘ ι_B^(-1) : B' → A'$ injektiv. Das folgende Argument liefert die Bijektion $h': A' → B'$ und wir erhalten die gewünschte Bijektion $ι_B^(-1) ∘ h' ∘ ι_A : A → B$.].
  Wir betrachten den gerichteten Graphen $G = (V,E)$ mit den potentiell unendlichen Knoten- und Kantenmengen
  $ V = A ∪ B quad "und" quad E = {(a,f(a)) | a ∈ A } ∪ {(b,g(b)) | b ∈ B }. $
  Jeder Knoten $v ∈ V$ hat genau eine ausgehende Kante (weil $f$ und $g$ Funktionen sind) und höchstens eine eingehende Kante (weil $f$ und $g$ injektiv sind). Daraus folgt, dass es für die Zusammenhangskomponenten des Graphen#footnote[Genauer: Für die Zusammenhangskomponenten des zugehörigen ungerichteten Graphen.] nur folgende vier Möglichkeiten gibt (@csbTypen). Wir stellen $A$-Knoten rot und $B$-Knoten blau dar.
  #abbildung(slides: 1, caption: [
    Die vier möglichen Typen von Zusammenhangskomponenten. Jede Kante ist mit der Funktion beschriftet, zu der sie gehört.
  ])[#csbtypen(modus: "fg")]<csbTypen>
  + Ein „Strahl“, der an einem $A$-Knoten beginnt und sich unendlich nach rechts fortsetzt.
  + Ein „Strahl“, der an einem $B$-Knoten beginnt und sich unendlich nach rechts fortsetzt.
  + Ein „Doppelstrahl“, der in beide Richtungen unendlich ist.
  + Ein Kreis, der genauso viele $A$-Knoten wie $B$-Knoten enthält.
  Wir sagen, ein Knoten ist vom Typ 1, 2, 3 oder 4, wenn er in einer entsprechenden Komponente ist. Wir definieren nun die gewünschte Bijektion zwischen den roten und blauen Knoten:
  $ h : A → B, quad a ↦ cases(f(a) & "falls" a "vom Typ 1, 3 oder 4 ist,", "das" b ∈ B "mit" g(b) = a & "falls" a "vom Typ 2 ist.") $
  Das $b$ im zweiten Fall existiert, weil der Strahl an einem $B$-Knoten beginnt und $a$ daher eine eingehende Kante hat. Es ist eindeutig, weil $g$ injektiv ist.
  Intuitiv gesprochen machen wir für einen $A$-Knoten vom Typ 1, 3 oder 4 einen Schritt in Pfeilrichtung, für einen $A$-Knoten vom Typ 2 dagegen einen Schritt entgegen der Pfeilrichtung (@csbBijektion).
  #abbildung(slides: 1, caption: [
    Die Bijektion $h$ (fett) in den vier Typen von Komponenten. Bei Typ 2 geht $h$ entgegen der Pfeilrichtung, sonst in Pfeilrichtung.
  ])[#csbtypen(modus: "h")]<csbBijektion> Es ist leicht zu sehen, dass $h(a)$ in derselben Komponente wie $a$ ist und $h$ innerhalb jeder Komponente eine Bijektion ist. Damit ist $h$ auch insgesamt eine Bijektion.
]

== Mächtigkeit neu gedacht

#bemerkung[Zählen mit den #strike[Fingern] Stühlen][
  Ob in einem Hörsaal genauso viele Personen wie Stühle sind, lässt sich ohne Zählen feststellen: Man bittet alle, sich zu setzen. Wenn jeder sitzt und kein Stuhl frei ist, so gibt es gleich viele Personen wie Stühle. Das suggeriert, dass das Konzept „gleich viel“ grundlegender ist als Zählen.
]

#definition[Mächtigkeit][
  Seien $A$ und $B$ Mengen.

  #box(width: 110%, table(
    columns: 3,
    [schreibe], [sage],[Bedingung],
    table.hline(),
    [$|A| = |B|$], [$A$ und $B$ sind *gleichmächtig*],[$∃$ Bijektion $f: A → B$],
    [$|A| ≤ |B|$], [$A$ ist *höchstens so mächtig* wie $B$],[$∃$ Injektion $f: A → B$],
    [$|A| < |B|$], [$A$ ist *weniger mächtig* als $B$],[$|A| ≤ |B| ∧ |A| ≠ |B|$],

  ))
]<maechtigkeit>

#bemerkung(slides: "titel")[Lesart der Schreibweise][
  Die Schreibweise legt nahe, dass die Größen $|A|$ und $|B|$ gebildet und anschließend verglichen werden. So ist es _nicht_ gemeint: $|A| = |B|$, $|A| ≤ |B|$ und $|A| < |B|$ sind jeweils als Ganzes zu lesen. Sie dürfen sich vorstellen, dass $|⋅| = |⋅|$ eine Relation ist.
]

#uebung[
  Seien $A$ und $B$ beliebige Mengen mit $A ⊆ B$. Zeigen Sie: $|A| = |A|$ und $|A| ≤ |B|$.
]<uebInklusion>
#loesung[
  Auf $A$ ist die Identität $id_A$ eine Bijektion, also gilt $|A| = |A|$. Die *Inklusion* $ι : A → B$, $a ↦ a$ ist injektiv, also gilt $|A| ≤ |B|$.
]

#satz[
  #set enum(numbering: "(1)")
  Sei $ℳ$ eine Menge von Mengen#footnote[Die Einschränkung auf eine beliebige Menge $ℳ$ hat wieder nur den Grund, dass es die Menge _aller_ Mengen nicht gibt.].
  + Auf $ℳ$ ist „höchstens so mächtig wie“ eine Quasiordnung.
  + Für $A,B ∈ ℳ$ gilt $|A| = |B| ⇔ |A| ≤ |B| ∧ |B| ≤ |A|$.
  + Gleichmächtigkeit auf $ℳ$ ist eine Äquivalenzrelation.
]<maechtigkeitOrdnung>

#beweis[
  #set enum(numbering: "(1)")
  + Es sind Reflexivität und Transitivität zu zeigen.
    / Reflexivität: Für $A ∈ ℳ$ gilt $|A| ≤ |A|$ nach @uebInklusion (mit $B = A$).
    / Transitivität: Seien $A, B, C ∈ ℳ$ mit $|A| ≤ |B|$ und $|B| ≤ |C|$. Das heißt, es gibt injektive Funktionen $f : A → B$ und $g : B → C$. Damit ist auch $g ∘ f : A → C$ injektiv (siehe @verkettungInjSurj), also gilt $|A| ≤ |C|$.
  +
    / $⇒$: Ist $f : A → B$ bijektiv, so sind $f$ und die Umkehrfunktion $f^(-1) : B → A$ (siehe @umkehrfunktion) injektiv.
    / $⇐$: Das ist @csb in anderer Terminologie.
  + Sei $R$ die Relation „höchstens so mächtig wie“. Nach (2) ist die Gleichmächtigkeitsrelation genau $R ∩ R^(-1)$. Nach @uebQuasiAequivalenz ist das eine Äquivalenzrelation.#footnote[Das lässt sich auch ohne @csb direkt zeigen: Die Identität, die Umkehrfunktion einer Bijektion und die Verkettung zweier Bijektionen sind Bijektionen (siehe @umkehrfunktion und @verkettungBij).]#qedhere
]

#technik[Die Pointe von CSB][
  Wir wollen zeigen, dass zwei Mengen $A$ und $B$ gleichmächtig sind. Wir geben dazu Injektionen in beide Richtungen an. Dann folgt die Gleichmächtigkeit aus Cantor-Schröder-Bernstein.
]

#bemerkung(slides: "titel")[Rechnen mit Mächtigkeiten][
  @maechtigkeitOrdnung zeigt, dass sich die Relationen $=$, $≤$ und $<$ zwischen Mächtigkeiten (und $≥$, $>$ in umgekehrter Richtung gelesen) so miteinander vertragen, wie wir das von Zahlen gewohnt sind. Zum Beispiel folgt aus $|A| < |B| ≤ |C| = |D|$, dass $|A| < |D|$ gilt was widerum $|A| gt.eq.not |D|$ impliziert. Die Beweise solcher Regeln überlassen wir Ihnen.#footnote[Auch je zwei Mengen sind vergleichbar, d.h. es gilt $|A| ≤ |B|$ oder $|B| ≤ |A|$. Der Beweis benötigt allerdings das sogenannte Auswahlaxiom und geht über diese Vorlesung hinaus.]

  Vorsicht ist dagegen beim Übergang von $⊆$ zu $≤$ geboten: Aus $A ⊊ B$ folgt $|A| ≤ |B|$, aber nicht $|A| < |B|$ (siehe @abzaehlbarBeispiele).
]<rechnenMaechtigkeit>

== Endliche Mengen
<KardinalitätEndlich>

#skript[
  Wir können nun formal nachbauen, was wir zuvor nur mit Rückgriff auf die Intuition einer „Anzahl von Elementen“ definieren konnten, nämlich die Kardinalität endlicher Mengen.
]

#lemma[
  Sei $n ∈ ℕ$. Es gibt keine Bijektion von ${1,…,n+1}$ nach ${1,…,n}$.
]<verschiedenGross>

#beweisansatz[
  Man kann eine Induktion führen.
  / IA: Für $n = 0$ gibt es überhaupt keine Funktion $f: {1} → ∅$. ✓
  / IS: Sei $n ≥ 1$ beliebig, aber fest. Es gebe keine Bijektion von ${1,…,n}$ nach ${1,…,n-1}$ (IV). Eine hypothetische Bijektion $f : {1,…,n+1} → {1,…,n}$ kann man in eine Bijektion von ${1,…,n}$ nach ${1,…,n-1}$ umbauen. Diese widerspricht der IV.
]

#korollar[
  $|∅| < |{1}| < |{1,2}| < |{1,2,3}| < … < |ℕ|.$
]<endlichKette>

#beweis[
  Die Kette bedeutet: Für alle $n ∈ ℕ$ gilt
  $ |{1,…,n}| < |{1,…,n+1}| quad "und" quad |{1,…,n}| < |ℕ|. $
  Wegen ${1,…,n} ⊆ {1,…,n+1} ⊆ ℕ$ gilt nach @uebInklusion jeweils „$≤$“. Nach @verschiedenGross gilt außerdem $|{1,…,n}| ≠ |{1,…,n+1}|$. Dann folgt auch $|{1,…,n}| < |{1,…,n+1}| ≤ |ℕ|$ und damit $|{1,…,n}| < |ℕ|$.#footnote[Hier verwenden wir die Rechenregeln aus @rechnenMaechtigkeit. Können Sie sie beweisen?]
]

#korollar[Schubfachprinzip, formal][
  Seien $m, n ∈ ℕ$ mit $m < n$. Dann gibt es keine Injektion von ${1,…,n}$ nach ${1,…,m}$.
]<schubfachFormal>

#beweis[
  Nach @endlichKette gilt $|{1,…,m}| < |{1,…,n}|$. Daraus folgt $|{1,…,n}| lt.eq.not |{1,…,m}|$, also gibt es keine Injektion wie behauptet.
]

#definition[Endliche Mengen][
  Eine Menge $A$ heißt *endlich*, wenn es ein $n ∈ ℕ$ gibt, sodass $A$ gleichmächtig zu ${1,…,n}$ ist.#footnote[Für $n = 0$ ist ${1,…,n} = ∅$.] Wir nennen $n$ dann die *Kardinalität* oder *Mächtigkeit* von $A$ und schreiben $|A| = n$. Andernfalls heißt $A$ *unendlich*.
]<endlicheMenge>

#bemerkung(slides: "titel")[Wohldefiniertheit][
  Die Zahl $n$ in @endlicheMenge ist eindeutig bestimmt. Denn wäre $A$ gleichmächtig zu ${1,…,n}$ und gleichmächtig zu ${1,…,m}$ mit $m < n$, dann wären ${1,…,m}$ und ${1,…,n}$ gleichmächtig, im Widerspruch zu @endlichKette.
]<wohldefiniertEndlich>

#satz[Die Schreibweisen passen zusammen][
  #set enum(numbering: "(1)")
  Seien $A$ und $B$ endliche Mengen mit $n := |A|$ und $m := |B|$. Die Schreibweise $|A| ≤ |B|$ hat nun zwei Bedeutungen:
  + Nach @maechtigkeit: Es existiert eine Injektion $f: A → B$.
  + Nach @endlicheMenge: Es gilt $n ≤ m$.
  Das ist kein Problem, denn beide Aussagen sind äquivalent. Dasselbe gilt für $|A| < |B|$ und $|A| = |B|$.
]<schreibweisenPassen>

#beweis[
  Seien $α : A → {1,…,n}$ und $β : B → {1,…,m}$ Bijektionen.
  #abbildung(slides: 1, caption: [
    Die Bijektionen $α$ und $β$ übersetzen zwischen $f$ und $g$.
  ])[#schreibweisenbild()]
  Eine Injektion $g: {1,…,n} → {1,…,m}$ existiert genau dann, wenn $n ≤ m$ gilt („⇐“ per Inklusion, „⇒“ nach @schubfachFormal). In diesem Fall erhält man eine Injektion $β^(-1) ∘ g ∘ α : A → B$ durch Verkettung. Umgekehrt liefert eine Injektion $f : A → B$ auch eine Injektion $β ∘ f ∘ α^(-1) : {1,…,n} → {1,…,m}$.

  Die Argumente für $|A| < |B|$ und $|A| = |B|$ lassen wir weg.
]

#bemerkung[
  Folgende Aussagen sind ziemlich offensichtlich. Man könnte meinen, dass sie zu grundlegend sind, um eine Rechtfertigung zuzulassen. Aber das stimmt nicht: Mit den Techniken dieses Kapitels könnten wir sie formal beweisen. Dass das geht, ist interessant. An den Beweisen selbst lernt man aber nicht viel Neues, also belassen wir es bei dem Versprechen, dass es _ginge_. Auch später werden wir offensichtliche Kardinalitätsaussagen einfach verwenden.
]

#satz[
  Teilmengen endlicher Mengen sind endlich.
]<teilmengeEndlich>

#satz[
  #set enum(numbering: "(1)")
  Seien $A$ und $B$ endliche Mengen. Dann gilt:
  + Sind $A$ und $B$ disjunkt, so ist $A ∪ B$ endlich mit $|A ∪ B| = |A| + |B|$.
  + Ist $B ⊆ A$, so ist $A ∖ B$ endlich mit $|A ∖ B| = |A| - |B|$.
  + $A ∪ B$ ist endlich mit $|A ∪ B| = |A| + |B| - |A ∩ B|$.
]<kardinalitaeten>

== Abzählbare Mengen

#definition[Abzählbarkeit][
  Eine Menge $A$ heißt *abzählbar*, wenn $|A| ≤ |ℕ|$ gilt, andernfalls *überabzählbar*. Gilt $|A| = |ℕ|$, so heißt $A$ *abzählbar unendlich*.#footnote[Manche Autoren zählen die endlichen Mengen nicht zu den abzählbaren Mengen, machen also die Unterscheidung zwischen endlich ($|A| < |ℕ|$), abzählbar ($|A| = |ℕ|$) und überabzählbar ($|A| > |ℕ|$).]
]<abzaehlbar>

#bemerkung(slides: "titel")[$ℕ$ ist die kleinste unendliche Menge][
  Es gibt unendlich viele Primzahlen, aber "gefühlt" gibt es viel mehr natürliche Zahlen als Primzahlen. Man könnte daher vermuten, dass es unendliche Mengen gibt, die weniger mächtig sind als $ℕ$. Das ist falsch, wie folgender Satz zeigt.
]

#satz[
  Eine Menge $A$ ist genau dann abzählbar, wenn sie endlich oder abzählbar unendlich ist. Als Formel:
  $ |A| ≤ |ℕ| ⇔ (∃n ∈ ℕ: |A| = n) ∨ |A| = |ℕ|. $
]<abzaehlbarFaelle>

#beweis[
  / $⇐$: Gilt $|A| = |ℕ|$, so folgt $|A| ≤ |ℕ|$ direkt. Andernfalls gilt $|A| = n$ für ein $n ∈ ℕ$, also $|A| = |{1,…,n}|$. Wegen ${1,…,n} ⊆ ℕ$ folgt $|A| ≤ |ℕ|$ mit @uebInklusion.
  / $⇒$: Wir wählen nacheinander verschiedene Elemente $a₁, a₂, …$, mit anderen Worten $a_(i+1)$ wird beliebig aus $A ∖ {a₁,…,a_i}$ gewählt.
    / Fall 1\: Der Prozess endet.: Für ein $n ∈ ℕ$ gilt $A ∖ {a₁,…,a_n} = ∅$, also $A = {a₁,…,a_n}$. Dann ist $i ↦ a_i$ eine Bijektion von ${1,…,n}$ nach $A$, also gilt $|A| = n$.
    / Fall 2\: Der Prozess endet nicht.: Wir erhalten eine unendliche Folge verschiedener Elemente $a₁, a₂, …$. Dann ist $ℕ → A$, $n ↦ a_(n+1)$ eine Injektion, also gilt $|ℕ| ≤ |A|$. Mit $|A| ≤ |ℕ|$ und @csb folgt $|A| = |ℕ|$.#qedhere
]

#uebung[Abzählbar unendliche Mengen][
  #set enum(numbering: "(1)")
  Argumentieren Sie, dass die folgenden Mengen abzählbar unendlich sind.#footnote[Die Lösung wird Beweisideen angeben, aber nicht haarklein ausformulieren.]
  + $ℕ ∪ {-1}$,
  + $ℤ$,
  + $ℕ × ℕ$,
  + $ℕ^* := union.big_(k ∈ ℕ) ℕ^k$. (Wie in @wortmenge ist $ℕ^*$ die Menge der _endlichen_ Folgen natürlicher Zahlen.)
]<abzaehlbarBeispiele>

#loesung[
  Alle Fälle verlangen nach einer Bijektion zwischen der jeweiligen Menge und $ℕ$.
  / Bijektion $ℕ ∪ {-1} → ℕ$.: 
  $ f : ℕ ∪ {-1} → ℕ, quad x ↦ x + 1. $
  / Bijektion $ℤ → ℕ$.: Wir bilden die nichtnegativen Zahlen auf die geraden und die negativen Zahlen auf die ungeraden Zahlen ab:
    $ f : ℤ → ℕ, quad z ↦ cases(2z & "falls" z ≥ 0, -2z-1 & "falls" z < 0.) $
    Als Wertetabelle sieht das so aus:
    $
      #table(
        columns: (auto,) + (2.2em,) * 11,
        align: (center,) + (right,)*11,
        [$z$], [$…$], [$-4$], [$-3$], [$-2$], [$-1$], [$0$], [$1$], [$2$], [$3$], [$4$], [$…$],
        table.hline(),
        [$f(z)$], [$…$], [$7$], [$5$], [$3$], [$1$], [$0$], [$2$], [$4$], [$6$], [$8$], [$…$],
        table.vline(x: 1),
      )
    $
  / Bijektion $ℕ × ℕ → ℕ$.: Wir fassen die Paare $(a,b) ∈ ℕ × ℕ$ als Gitterpunkte in der Ebene auf und nummerieren sie entlang der Diagonalen durch:
    $ #box(scale(75%,reflow : true)[#paarungsbild()]) $
    Dabei ergibt sich folgende Bijektion, die sich *Cantorsche Paarungsfunktion* nennt:
    $ π : ℕ × ℕ → ℕ, quad (a,b) ↦ ((a+b)(a+b+1))/2 + a. $
  / Bijektion $ℕ^* → ℕ$.:
    Nach @csb genügt es, Injektionen in beide Richtungen anzugeben. In der Rückrichtung bilden wir jede Zahl auf eine Folge der Länge $1$ ab:
    $ g : ℕ → ℕ^*, quad n ↦ (n). $
    Schwieriger ist die Hinrichtung. Eine Möglichkeit verwendet den *Fundamentalsatz der Arithmetik*, das heißt, dass jede positive natürliche Zahl eine _eindeutige_ Primfaktorzerlegung hat. Seien dafür $p_1 < p_2 < p_3 < …$ die Primzahlen. Wir setzen
    $ f : ℕ^* → ℕ, quad (n_1,…,n_k) ↦ p_1^(n_1+1) ⋅ … ⋅ p_k^(n_k+1). $
    Zum Beispiel ist $f((0,2)) = 2^1 ⋅ 3^3 = 54$ und $f((0,2,0)) = 2^1 ⋅ 3^3 ⋅ 5^1 = 270$. Die leere Folge wird auf das leere Produkt $1$ abgebildet. Der Fundamentalsatz der Arithmetik garantiert, dass man aus der Zahl $p_1^(n_1+1) ⋅ … ⋅ p_k^(n_k+1)$ die Folge $(n_1+1,…,n_k+1)$ rekonstruieren kann, also ist $f$ injektiv. Das "$+1$" in jeder Komponente ist nötig, sonst hätten die verschiedenen Folgen $(0,2)$ und $(0,2,0)$ denselben Funktionswert $2^0 ⋅ 3^2 = 2^0 ⋅ 3^2 ⋅ 5^0$.
]

#bemerkung(slides: "titel")[Hilberts Hotel][
  Varianten der letzten Übung sind Gegenstand eines von David Hilbert erdachten Gedankenexperiments. In einem Hotel mit abzählbar unendlich vielen Zimmern, die allesamt belegt sind, kann man dadurch, dass man die Gäste anders auf die Zimmer verteilt, Platz für neue Gäste schaffen. Für Hotels mit endlich vielen Zimmern wäre das absurd. Siehe z.B. #link("https://de.wikipedia.org/wiki/Hilberts_Hotel", "Wikipedia").
]

== Cantors Diagonalargument

#skript[
  Alle unendlichen Mengen, die wir bisher untersucht haben, waren abzählbar. Der folgende Satz impliziert, dass es auch überabzählbare Mengen gibt, weil es zu _jeder_ Menge eine mächtigere gibt.
]

#satz[Cantor][
  Für jede Menge $M$ gilt $|M| < |2^M|$.
]<cantor>

#beweis[
  Die Funktion $M → 2^M$, $x ↦ {x}$ ist injektiv, also gilt $|M| ≤ |2^M|$. Es bleibt $|M| ≠ |2^M|$ zu zeigen, d.h. dass es keine Bijektion $f : M → 2^M$ gibt.

  Sei also $f : M → 2^M$ eine beliebige Funktion. Jedem $x ∈ M$ ist eine Teilmenge $f(x) ⊆ M$ zugeordnet. Wir betrachten
  $ D := {x ∈ M | x ∉ f(x)} ∈ 2^M. $
  Wäre $f$ surjektiv, gäbe es $y ∈ M$ mit $f(y) = D$. Dann gilt:
  $ y ∈ D ⇔^("Def" D) y ∉ f(y) ⇔^(f(y) = D) y ∉ D. $
  Das ist ein Widerspruch. Also ist $f$ nicht surjektiv, insbesondere also nicht bijektiv.
]

#bemerkung(slides: "titel")[Der Name „Diagonalargument“][
  Wendet man den Beweis auf $M = ℕ$ an, so lässt sich eine Funktion $f : ℕ → 2^ℕ$ tabellarisch darstellen, siehe @diagonalbild.

  Die Menge $D = {n ∈ ℕ | n ∉ f(n)}$ ist das Komplement der Diagonalen. Somit unterscheidet sich $D$ von jeder Zeile an der Stelle $n$. Also kann $D$ nicht im Bild von $f$ liegen, und $f$ ist nicht surjektiv.
]

#abbildung(slides: 1, caption: [Die Menge $D$ für eine Funktion $f : ℕ → 2^ℕ$.])[#diagonalbild()]<diagonalbild>

#bemerkung(slides: "titel")[Verwandtschaft mit Russells Antinomie][
  Die Menge $D$ ist nach demselben Muster gebaut wie die Menge $R = {m ∈ ℳ | m ∉ m}$ aus @mengeAllerMengen. Tatsächlich ist Russell auf seine Antinomie gestoßen, als er den Beweis von @cantor auf die Menge aller Mengen anwandte.
  Die direkte Verbindung sieht man folgendermaßen. Angenommen, $ℳ$ wäre die Menge aller Mengen. Die Identität $id_ℳ : ℳ → ℳ$ nimmt die Rolle von $f$ im Beweis von @cantor ein. Die Diagonalmenge ist dann $D = {x ∈ ℳ | x ∉ x} = R$. Statt der Surjektivität benutzen wir, dass $D$ eine Menge ist und damit selbst in $ℳ$ liegt. Für $y := D$ gilt also $id_ℳ (y) = D$, und wie im Beweis folgt der Widerspruch $D ∈ D ⇔ D ∉ D$.
]

#beobachtung[Teilmengen und Binärfolgen][
  #set enum(numbering: "(1)")
  + Für jede Menge $A$ entspricht $2^A$ den Funktionen von $A$ nach ${0,1}$:
    $ |2^A| = |{0,1}^A|. $
  + Die Menge $2^ℕ$ entspricht den unendlichen Binärfolgen: $ |2^ℕ| = |{0,1}^ℕ|. $
]<teilmengenFunktionen>

#beweis[
  #set enum(numbering: "(1)")
  + Um eine Teilmenge $Y$ von $A$ festzulegen, muss man für jedes $a ∈ A$ festlegen, ob es in $Y$ liegt oder nicht. Genau das leistet die *charakteristische Funktion* $χ_Y$ von $Y$:
    $ χ_Y : A → {0,1}, quad a ↦ cases(1 & "falls" a ∈ Y, 0 & "falls" a ∉ Y.) $
    Man sieht leicht, dass $Y ↦ χ_Y$ eine Bijektion von $2^A$ nach ${0,1}^A$ ist.
  + Das ist der Spezialfall $A = ℕ$ von (1). Eine Funktion $g : ℕ → {0,1}$ fassen wir dabei als unendliche Folge $(g(0), g(1), g(2), …)$ auf (siehe @folgenAlsFunktionen). Zum Beispiel entspricht ${1,3,7}$ der Folge $(0,1,0,1,0,0,0,1,0,0,…)$.#qedhere
]

#korollar[
  Die Menge ${0,1}^*$ der endlichen Binärfolgen ist abzählbar, die Menge ${0,1}^ℕ$ der unendlichen Binärfolgen ist überabzählbar.
]<binaerfolgen>

#beweis[
  Weil ${0,1}^*$ unendlich ist und ${0,1}^* ⊆ ℕ^*$ gilt, folgt:
  $ |ℕ| ≤ |{0,1}^*| ≤ |ℕ^*| = |ℕ| quad "also" quad |{0,1}^*| = |ℕ|. $
  Nach @cantor und @teilmengenFunktionen gilt $ |ℕ| < |2^ℕ| = |{0,1}^ℕ|. qedhere $
]

#bemerkung(slides: "titel")[Knoten und Äste im unendlichen Binärbaum][
  Im unendlichen Binärbaum aus @unendlicherGraph sind die Knoten die endlichen Binärfolgen. Ein _Ast_ ist ein unendlicher Weg, der an der Wurzel beginnt. Er entspricht einer unendlichen Binärfolge. Nach @binaerfolgen hat der Baum also abzählbar viele Knoten, aber überabzählbar viele Äste.

]
#abbildung(slides: 1, caption: [
  Die ersten Ebenen des unendlichen Binärbaums. Eine Kante nach links steht für $0$, eine nach rechts für $1$. Der rote Knoten entspricht der Folge $(1,0)$, die Wurzel der leeren Folge $()$. Fett ist der Anfang des Astes zur Folge $(0,1,1,0,…)$.
])[#binaerbaum(gerichtet: true, beschriftet: false, s: 1.4, h: 1.7)]<baumBild>

#bemerkung(slides: "titel")[Es gibt überabzählbar viele reelle Zahlen][
  Wir ordnen jeder unendlichen Binärfolge $(b_0, b_1, b_2, …)$ die Dezimalzahl $0","b_0 b_1 b_2 … ∈ [0,1]$ zu, die nur die Ziffern $0$ und $1$ verwendet. Diese Abbildung ist injektiv: Verschiedene Folgen führen zu verschiedenen Zahlen.#footnote[Mit Ziffernfolgen aus ${0,…,9}$ wäre das falsch, denn die Ziffernfolgen 0,09999… und 0,10000… sind verschieden, bedeuten aber dieselbe Zahl.] Also gilt $|{0,1}^ℕ| ≤ |[0,1]|$, und wegen $[0,1] ⊆ ℝ$ auch $|{0,1}^ℕ| ≤ |ℝ|$. Da ${0,1}^ℕ$ nach @binaerfolgen überabzählbar ist, ist es auch $ℝ$. Tatsächlich gilt $|2^ℕ| = |ℝ|$.
]

#bemerkung(slides: "titel")[Ausblick: Mehr Probleme als Programme][
  Ein Programm ist eine endliche Folge von Bits, in diesem Sinne also ein Element von ${0,1}^*$. Nach @binaerfolgen gibt es daher nur abzählbar viele Programme. Dummerweise gibt es überabzählbar viele _Probleme_ (in einem Sinne, den wir hier nicht formalisieren). Das zeigt bereits, dass es nicht für jedes Problem ein Programm gibt, dass es löst. Ein berühmtes solches Problem ist das _Halteproblem_, das Sie in einer späteren Vorlesung kennenlernen. Auch dort ist ein Diagonalargument der Kern des Beweises.
]
]

#if zeige(7) [
#kapitelstart(7)
#slidebreak()
= Zählen
<sec:zaehlen>

#skript[
  In diesem Kapitel, das auch *Kombinatorik* heißen könnte, bestimmen wir die Größe endlicher Mengen, zum Beispiel die Anzahl wohlgeformter Klammerausdrücke einer gegebenen Länge. Wir werden nicht mehr übermäßig formal vorgehen wie in @KardinalitätEndlich, insbesondere schalten wir den gesunden Menschenverstand wieder an. Wir beginnen mit ein paar grundlegenden Ergebnissen. Dafür brauchen wir eine Schreibweise für Produkte absteigender Zahlen.
]

#notation[Fakultät und fallende Faktorielle][
  Für $n, k ∈ ℕ$ sei
  $ n^(underline(k)) := product_(i=0)^(k-1) (n-i) = n ⋅ (n-1) ⋅ … ⋅ (n-k+1), $
  gelesen „$n$ hoch $k$ fallend“. Der wichtigste Spezialfall ist die *Fakultät*
   $n! := n^(underline(n)) = n ⋅ (n-1) ⋅ … ⋅ 1$.
]

#uebung[
  Bestimmen Sie
  $5^(underline(2))$,
  $5!$,
  $2^(underline(5))$,
  $5^(underline(0))$
   sowie
  $0!$
]

#loesung[
  Die „normalen“ Fälle sind
  $ 5^(underline(2)) = 5⋅4 = 20
    "und" 5! = 5⋅4⋅3⋅2⋅1 = 120 $
  Gilt $k > n$ so kommt der Faktor 0 im Produkt vor:
  $ 2^(underline(5)) = 2⋅1⋅0⋅(-1)⋅(-2) = 0. $
  Ist $k = 0$ so entsteht ein leeres Produkt, daher gilt
  $ 5^(underline(0)) = 1 "und" 0! = 0^(underline(0)) = 1. $
]

#definition[Permutation][
  Sei $A$ eine Menge. Eine Bijektion $f : A → A$ heißt auch *Permutation* von $A$.
]

#satz[Was wir schon zählen können][
  #set enum(numbering: "(1)")
  Seien $A$ und $B$ endliche Mengen und $n ∈ ℕ$. Dann gilt:
  #table(
    columns: 3,
    [*(1)*],[Kartes. Produkt:], [$|A × B| = |A| ⋅ |B|$ und $|A^n| = |A|^n$],
    [*(2)*],[Potenzmenge:],[$|2^A| = 2^(|A|)$],
    [*(3)*],[Vereinigung:],[$|A ∪ B| = |A| + |B| - |A ∩ B|$],
    [*(4)*],[Funktionen:],[$|B^A| = |B|^(|A|)$],
    [*(5)*],[Injektionen:],[$|{f ∈ B^A | f "injektiv"}| = |B|^(underline(|A|))$],
    [*(6)*],[Permutationen:],[$|{f ∈ A^A | f "bijektiv"}| = |A|!$]
  )

]<zaehlenBisher>

#beweis[
  / (1)–(4): Siehe @produktgroesse, @tupelanzahl, @potenzmengengroesse, @kardinalitaeten und @funktionenanzahl.
  / (5): Sei $A = {x_1,…,x_(|A|)}$. Wir legen eine Injektion $f : A → B$ fest, indem wir nacheinander verschiedene Funktionswerte wählen. Wir wählen also $f(x_1) ∈ B$, dann $f(x₂) ∈ B ∖ {x₁}$, dann $f(x₃) ∈ B ∖ {x₁,x₂}$, usw. Allgemein gibt es für $f(x_i)$ genau $|B| - i + 1$ Möglichkeiten. Insgesamt ergibt das
        $ |B| ⋅ (|B|-1) ⋅ … ⋅ (|B|-|A|+1) = |B|^(underline(|A|)) "Möglichkeiten." $ 
        Obiges Argument funktioniert nur für $|A| ≤ |B| + 1$, weil sich sonst eine negative Anzahl von Möglichkeiten ergeben kann. Die Formel stimmt für $|A| > |B|$ trotzdem: Dann liefert sie $0$ und das ist nach dem Schubfachprinzip richtig.
  / (6): Nach (5) gibt es $|A|^(underline(|A|)) = |A|!$ Injektionen von $A$ nach $A$. Nach @endlichInjSurj sind diese automatisch bijektiv.#qedhere 
]

#satz[Bijektion durch Angabe der Umkehrung][
  Seien $f: X → Y$ und $g: Y → X$ Funktionen mit $g ∘ f = id_X "und" f ∘ g = id_Y$.
  Dann ist $f$ bijektiv mit $f^(-1) = g$.
]<bijektion-durch-umkehrung>
#beweis[
  Die Identitäten $id_X$ und $id_Y$ sind bijektiv.
  $ id_X &= g ∘ f quad ⇒^(#[@halbeUmkehrungen] (1)) quad f "ist injektiv" \ 
    id_Y &= f ∘ g quad ⇒^(#[@halbeUmkehrungen] (2)) quad f "ist surjektiv" $
  Also ist $f$ bijektiv. Nach @umkehrfunktion gibt es die Umkehrfunktion $f^(-1) : Y → X$ und es gilt
  $ g = g ∘ id_Y = g ∘ (f ∘ f^(-1)) = (g ∘ f) ∘ f^(-1) = id_X ∘ f^(-1) = f^(-1). qedhere $
]

#notation[Einschränkung einer Funktion][
  Ist $f : U → V$ eine Funktion und $X ⊆ U$, dann nennen wir
  $ f|_X := {(u,v) ∈ f | u ∈ X } $
  die *Einschränkung* von $f$ auf $X$. Es ergibt sich eine Funktion $f|_X : X → V$ mit $f|_(X)(x) = f(x)$ für alle $x ∈ X$.
]

#technik[Bijektiver Beweis][
  / (a): Gegeben zwei Anzahlen $a,b ∈ ℕ$. Wir wollen $a = b$ zeigen. Wir definieren dazu zwei Mengen $X$ und $Y$, für die $|X| = a$ und $|Y| = b$ gilt. Dies nennt man kombinatorische Interpretation. Wir zeigen dann $|X| = |Y|$.
  / (b): Wir wollen $|X| = |Y|$ zeigen. Wir konstruieren dazu eine Bijektion $f : X → Y$.#footnote[In @sec:cardinality ist das ja sogar die Definition von Gleichmächtigkeit.]
  / (c): Wir wollen eine Bijektion zwischen $X$ und $Y$ finden. Wir geben dazu zwei Funktionen $f : U → V$ und $g : V → U$ zwischen Mengen $U ⊇ X$ und $V ⊇ Y$ an und prüfen:
        + für alle $x ∈ X$ gilt $f(x) ∈ Y$ und $g(f(x)) = x$ und
        + für alle $y ∈ Y$ gilt $g(y) ∈ X$ und $f(g(y)) = y$.
        Dann ist $f|_X : X → Y$ eine Bijektion.
]<bijektiverBeweis>

#beweis[
  Nur *(c)* braucht eine Begründung. Wegen $f(x) ∈ Y$ für alle $x ∈ X$ ist die Einschränkung eine Funktion $f|_X : X → Y$. Analog ist $g|_Y : Y → X$ eine Funktion. Die übrigen Bedingungen liefern $g|_Y ∘ f|_X = id_X$ und $f|_X ∘ g|_Y = id_Y$ und @bijektion-durch-umkehrung zeigt, dass $f|_X$ bijektiv ist.
]

#beispiel(slides: "titel")[Jacken und Gäste][
  Um zu zeigen, dass die Anzahl $a$ an Jacken und die Anzahl $b$ an Gästen in einem Restaurant gleich sind, genügt es, eine Bijektion zwischen der Menge $X$ an Jacken und der Menge $Y$ an Gästen anzugeben.
]

#beispiel(slides: "titel")[Namen und Personen][
  Gegeben eine Menge $X$ an Namen auf einer Liste und eine Menge $Y$ von Personen im Raum. Um eine Bijektion herzustellen, kleben wir neben jeden Namen $x$ ein Bild $f(x)$ und wir versehen jede Person $y$ mit einem Namensschild $g(y)$. Jetzt ist zu prüfen:
  + Für jeden Namen $x ∈ X$ ist die auf $f(x)$ abgebildete Person im Raum ($f(x) ∈ Y$) und trägt ein Namensschild mit Beschriftung $x$ (also $g(f(x)) = x$).
  + Für jede Person $y ∈ Y$ ist der Name $g(y)$ auf der Liste verzeichnet ($g(y) ∈ X$) und mit einem Bild von $y$ versehen ($f(g(y)) = y$).
  Beide Schritte sind notwendig. Prüfen wir nur Schritt 1, so könnten Personen im Raum sein, die nicht auf der Liste sind. Prüfen wir nur Schritt 2, so könnte die Liste Personen verzeichnen, die gar nicht anwesend sind.
]

== Binomialkoeffizienten

#skript[
  Sie kennen Binomialkoeffizienten $binom(n,k)$ mit $n,k ∈ ℕ$ und $k ≤ n$ bereits aus der Schule. Wir beginnen mit einer nützlichen Variante, bei der oben eine Menge steht.
]

#notation[Mengenwertiger Binomialkoeffizient][
  Sei $A$ eine Menge und $k ∈ ℤ$. Wir schreiben
  $ binom(A, k) := {B ⊆ A | |B| = k} $
  für die Menge der $k$-elementigen Teilmengen von $A$.
]<kTeilmengen>

#uebung[
  Sei $A = {1,2,3,4}$. Bestimmen Sie:
  + $binom(A,1)$, $binom(A,2)$ und $binom(A,3)$.
  + Die Randfälle $binom(A,0)$ und $binom(A,4)$.
  + Die Sonderfälle $binom(A,23)$ und $binom(A,-1)$.
]
#loesung[
  + Es gilt
      $ binom(A, 1) &= {{1},{2},{3},{4}},\
        binom(A, 2) &= {{1,2},{1,3},{1,4},{2,3},{2,4},{3,4}} "und"\
        binom(A, 3) &= {{1,2,3},{1,2,4},{1,3,4},{2,3,4}}. $
  + Die Randfälle haben je ein Element: $binom(A, 0) = {∅}$ und $binom(A,4) = {A}$.
  + Die Sonderfälle ergeben leere Mengen: $binom(A, 23) = binom(A, -1) = ∅$.
]

#beispiel(slides: "titel")[Kompakte Graphdefinition][
  Ein Graph ist ein Paar $G = (V,E)$ aus einer endlichen nichtleeren Menge $V$ und $E ⊆ binom(V,2)$. Mit dem folgenden @anzahlTeilmengen ergibt sich daraus die Schranke
  $ |E| ≤ abs(binom(V, 2)) = (|V|(|V|-1))/2. $
]



#satz[
  Sei $A$ eine endliche Menge und $k ∈ ℕ$. Dann gilt
  $ abs(binom(A, k)) = (|A|^(underline(k)))/(k!). $
]<anzahlTeilmengen>

#beweis[
  Wir zählen die Anzahl der Folgen $(a₁,a₂,…,a_k)$ von $k$ verschiedenen Elementen aus $A$ auf zwei Weisen ab (@doppeltesAbzählen).
  + Einerseits sind dies genau die Injektionen von ${1,…,k}$ nach $A$, wovon es nach @zaehlenBisher (5) genau $|A|^(underline(k))$ gibt.
  + Andererseits können wir zunächst die Menge $B ∈ binom(A,k)$ der Elemente festlegen, die in der Folge vorkommen sollen, und sie anschließend in eine Reihenfolge bringen, also eine Bijektion von ${1,…,k}$ nach $B$ wählen. Davon gibt es $k!$, mit derselben Begründung wie in @zaehlenBisher (6). Es ergeben sich $abs(binom(A,k))⋅k!$ Möglichkeiten.
  Umstellen von $|A|^(underline(k)) = abs(binom(A,k))⋅k!$ ergibt die Behauptung.
]

#notation[Numerischer Binomialkoeffizient][
  Für $n ∈ ℕ$ und $k ∈ ℤ$ ist der *Binomialkoeffizient* „$n$ über $k$“ (englisch „$n$ choose $k$“)
  $ binom(n, k) := cases(
    (n^(underline(k)))/(k!) = (n!)/(k! ⋅ (n-k)!) & "falls" 0 ≤ k ≤ n,
    0 & "sonst".
  ) $
]

#korollar[
  Sei $A$ eine endliche Menge und $k ∈ ℤ$. Dann gilt $abs(binom(A, k)) = binom(|A|, k)$.
]<binomZaehlt>

#bemerkung(slides: "titel")[Lotto][
  Die Zahl $binom(n, k)$ ist also die Anzahl der Möglichkeiten, aus $n$ Elementen $k$ auszuwählen, wenn die Reihenfolge egal ist. Beispielsweise gibt es beim Lotto „6 aus 49“
  $ binom(49, 6) = (49 ⋅ 48 ⋅ 47 ⋅ 46 ⋅ 45 ⋅ 44)/(6 ⋅ 5 ⋅ 4 ⋅ 3 ⋅ 2 ⋅ 1) = 13.983.816 $
  mögliche Tipps.
]

=== Rechenregeln

#satz[Symmetrie][
  Für alle $n ∈ ℕ$ und $k ∈ ℤ$ gilt
  $ binom(n, k) = binom(n, n-k). $
]<binomSymmetrie>

#beweis[
  Man kann das leicht durch Rechnen prüfen, aber wir nutzen die Gelegenheit, um einen bijektiven Beweis zu führen.
  Sei dazu $A := {1,…,n}$. Mit
  $ X := binom(A,k) "und" Y := binom(A,n-k) "folgt" |X| = binom(n,k) "und" |Y| = binom(n,n-k). $
  Es genügt also, eine Bijektion zwischen $X$ und $Y$ anzugeben. Wir führen einen bijektiven Beweis (@bijektiverBeweis). Sei $f: 2^A → 2^A$ mit $x ↦ x^C$ die Komplementbildung bzgl. $A$ und $g = f$. Folgendes ist zu prüfen:
  $ "für alle" x ∈ X: &quad x^C ∈ Y "sowie" (x^C)^C = x, \
    "für alle" y ∈ Y: &quad y^C ∈ X "sowie" (y^C)^C = y. $
  Die linken Aussagen gelten, weil Komplemente von $k$-elementigen Teilmengen die übrigen $n-k$ Elemente enthalten und umgekehrt. Die rechten Aussagen gelten, weil ein doppeltes Komplement die Ausgangsmenge ergibt. Also folgt, dass $f|_X : X → Y$ eine Bijektion ist.
]

#satz[Additionssatz][
  Für alle $n ∈ ℕ⁺$ und $k ∈ ℤ$ gilt
  $ binom(n, k) = binom(n-1, k) + binom(n-1, k-1). $
]<additionssatz>

#beweis[
  Ein rechnerischer Beweis ist wieder möglich, aber langweilig. Wir verwenden eine kombinatorische Interpretation (KI). Sei dafür $A$ eine Menge mit $n$ Elementen und $a₀ ∈ A$ beliebig.
  $ &binom(n,k) =^("KI") abs(binom(A,k)) = abs({B mid(|) B ∈ binom(A,k)}) #weil[disjunkte Zerlegung]\
  &= abs({B mid(|) B ∈ binom(A,k) ∧ a₀ ∈ B}) + abs({B mid(|) B ∈ binom(A,k) ∧ a₀ ∉ B})\
  &= abs({B' ∪ {a₀} mid(|) B' ∈ binom(A ∖ {a₀}, k-1)}) + abs(binom(A ∖ {a₀}, k))#weil[$B' ↦ B' ∪ {a₀}$\ ist injektiv]\
  &= abs(binom(A ∖ {a₀}, k-1)) + abs(binom(A ∖ {a₀}, k)) =^("KI") binom(n-1,k-1) + binom(n-1,k). qedhere
  $
]

#bemerkung(slides: "titel")[Pascalsches Dreieck][
  Das Pascalsche Dreieck ist eine geometrische Anordnung der Binomialkoeffizienten. In Zeile $n$ stehen die Zahlen $binom(n, 0), …, binom(n, n)$ wie folgt.
  #skript[Nach @additionssatz ist jeder Eintrag im Inneren die Summe der beiden schräg darüberstehenden Einträge.]
]

#abbildung(
  slides: 1,
  caption: [Pascalsches Dreieck.],
  align(center, grid(
    columns: (1.2em,) * 13,
    row-gutter: 0.6em,
    align: center,
    ..for n in range(7) {
      for j in range(13) {
        let i = j - (6 - n)
        if i >= 0 and calc.rem(i, 2) == 0 and calc.quo(i, 2) <= n {
          ([$#calc.binom(n, calc.quo(i, 2))$],)
        } else {
          ([],)
        }
      }
    }
  ))
)

=== Der Binomialsatz

#beispiel[Ausmultiplizieren][
  Beim Ausmultiplizieren von $(x+y)^3$ erhält man:
  $ (x+y)^3 &= (x+y) ⋅ (x+y) ⋅ (x+y)\
    &= x x x + x x y + x y x + x y y + y x x + y x y + y y x + y y y \
    &= x^3 + 3 x^2 y + 3 x y^2 + y^3. $
  Man sieht: Weil man aus jeder der drei Klammern entweder $x$ oder $y$ wählen kann, ergeben sich zunächst $8$ Summanden, alle von der Form $x^k y^(k')$ mit $k+k' = 3$. Die letzte Zeile ergibt sich durch Zusammenfassen gleicher Terme. Der Koeffizient $3$ vor $x^2 y$ zählt die Wahlen, bei denen in genau zwei der drei Faktoren $x$ gewählt wird. Das sind $binom(3, 2) = 3$ viele. Durch Verallgemeinerung dieses Beispiels erhält man folgenden Satz, dessen formalen Beweis wir weglassen.
]

#satz[Binomialsatz][
  Für alle $x, y ∈ ℝ$ und $n ∈ ℕ$ gilt
  $ (x+y)^n = sum_(k=0)^n binom(n, k) x^k y^(n-k). $
]<binomialsatz>

#korollar[Summe der Binomialkoeffizienten][
  Für alle $n ∈ ℕ$ gilt
  $ sum_(k=0)^n binom(n, k) = 2^n. $
]<binomSumme>

#beweis[
  Man nutze den Binomialsatz mit $x = y = 1$.
]
#beweis[alternativ][
  Erhellender ist es, eine kombinatorische Interpretation zu verwenden. Sei dazu $A$ eine Menge der Größe $n$. Dann gilt:
  $ 2^n = 2^(|A|) = |2^A| = abs(union.big_(k = 0)^n binom(A,k)) = sum_(k=0)^n abs(binom(A,k)) = sum_(k=0)^n binom(n,k). qedhere $
]

=== Stars and Bars

#beispiel[Bonbons verteilen][
  Wie viele Möglichkeiten gibt es, $n = 7$ gleiche Bonbons an $k = 3$ Kinder zu verteilen? Eine Verteilung ist ein Tupel $(a_1, a_2, a_3) ∈ ℕ^3$ mit $a_1 + a_2 + a_3 = 7$, wobei $a_i$ die Anzahl der Bonbons von Kind $i$ ist. Gemäß folgendem Satz ist die Antwort $binom(7+3-1,3-1) = binom(9,2) = 36$.
]

#satz[Stars and Bars][
  Seien $n ∈ ℕ$ und $k ∈ ℕ⁺$. Dann gilt
  $ abs({(a_1, …, a_k) ∈ ℕ^k mid(|) a_1 + … + a_k = n}) = binom(n + k - 1, k - 1). $
]<sterneStriche>

#beweis[
  Sei $W = {❘,⋆}^*$ die Menge der Wörter, die aus Sternen und Strichen bestehen. Wir definieren eine Funktion $f : ℕ^* → W$ mit 
  $ (a₁,…,a_k) ↦ underbrace(⋆…⋆,a₁)❘ underbrace(⋆…⋆,a₂)❘ … ❘ underbrace(⋆…⋆,a_k). $
  In Worten: Der Funktionswert der Folge $(a₁,…,a_k)$ entsteht, indem wir für jedes $a_i$ entsprechend viele Sterne notieren und zwischen je zwei Folgengliedern einen Strich. Am Beispiel:
  $ (2, 0, 5, 1, 0) ↦ ⋆ ⋆ ❘ ❘ ⋆ ⋆ ⋆ ⋆ ⋆ ❘ ⋆ ❘. $
  Sei zudem $g : W → ℕ^*$ die Funktion die diese Kodierung rückgängig macht. Sie nimmt ein Wort $w ∈ W$ her, trennt es anhand der Striche in Teilwörter und zählt die Anzahl der Sterne in jedem Teilwort. Die Anzahlen ergeben die Folge. Am Beispiel:
  $ ⋆ ⋆ ❘ ❘ ⋆ ⋆ ⋆ ⋆ ⋆ ❘ ⋆ ❘ ↦ (2, 0, 5, 1, 0). $
  Wir definieren
  $ X &:= {(a₁,…,a_k) ∈ ℕ^k | a₁ + … + a_k = n},\
    Y &:= {w ∈ W | w "enthält" n "Sterne und" k-1 "Striche"  }. $
  Man sieht den Definitionen an:
  - für $x ∈ X$ gilt $f(x) ∈ Y$ und $(g ∘ f)(x) = x$.
  - für $y ∈ Y$ gilt $g(y) ∈ X$ und $(f ∘ g)(y) = y$.
  Somit gilt $|X| = |Y|$ nach @bijektiverBeweis. Die Größe von $Y$ ist $binom(n+k-1,k-1)$, da jedes $w ∈ Y$ ein Wort der Länge $n+k-1$ ist und durch die Menge der Positionen der $k-1$ Striche eindeutig bestimmt ist.
]

== Catalanzahlen und Binärbäume

#let knoten = math.op("knoten")
// ↑ und ↓ sind hier Buchstaben, keine Relationszeichen
#show math.equation: it => {
  show "↑": math.class("normal", "↑")
  show "↓": math.class("normal", "↓")
  it
}

#skript[
  In diesem Abschnitt lernen wir Catalanzahlen kennen. Sie zählen wohlgeformte Klammerausdrücke, Binärbäume und gewisse Gitterwege, jeweils von einer gewissen Länge oder Größe.
]

=== Binärbäume

#definition[Binärbaum][
  Die Menge der *Binärbäume* ist rekursiv definiert:
  + Der *leere Baum* $∅$ ist ein Binärbaum.
  + Sind $L$ und $R$ Binärbäume, so ist auch $(L,R)$ ein Binärbaum. Man nennt $L$ den *linken* und $R$ den *rechten Teilbaum*.
]<binaerbaumDef>

#notation(slides: 0)[Darstellung von Binärbäumen][
  Wir zeichnen $∅$ als kleines Quadrat. Einen Binärbaum $(L,R)$ zeichnen wir als Kreis, von dem eine Linie nach links unten zur Zeichnung von $L$ und eine Linie nach rechts unten zur Zeichnung von $R$ führt. Die Kreise heißen *(innere) Knoten*, die Quadrate *äußere Knoten*. Anders als bei Graphen hat die relative Position der Knoten in der Zeichnung eine Bedeutung.
]

#abbildung(caption: [Verschiedene Binärbäume, jeweils gezeichnet und als geschachteltes Tupel.])[
  #grid(
    columns: 5,
    column-gutter: 1.5em,
    row-gutter: 0.8em,
    align: (center + top),
    binbaumbild(none),
    binbaumbild((none, none)),
    binbaumbild(((none, none), none)),
    binbaumbild((none, (none, none))),
    binbaumbild(((none, none), ((none, none), none))),
    $∅$, $(∅,∅)$, $((∅,∅),∅)$, $(∅,(∅,∅))$, $((∅,∅),((∅,∅),∅))$,
  )
]<binaerbaumBild>

#bemerkung(slides: "titel")[Binärbäume in der Programmierung][
  Die rekursive Definition entspricht einem rekursiven Datentyp. In Programmen speichert man in den inneren Knoten in der Regel zusätzlich Daten und der leere Baum wird durch einen Nullzeiger dargestellt.
]

#beobachtung[Knotenzahl][
  Die Anzahl innerer Knoten eines Binärbaums $B$ ist
  $ knoten(B) := cases(0 & "falls" B = ∅, 1 + knoten(L) + knoten(R) & "falls" B = (L,R).) $
]

#notation[
  Für $n ∈ ℕ$ sei $T_n$ die Anzahl der Binärbäume $B$ mit $knoten(B) = n$.
]

#uebung[
  Bestimmen Sie $T_0$, $T_1$, $T_2$ und $T_3$, indem Sie alle Binärbäume mit höchstens drei Knoten angeben.
]
#loesung[
    #let mb(t) = box(baseline: 45%, binbaumbild(t, sx: 0.45, sy: 0.75))
    $ T_0 &= abs({thin #mb(none) thin }) = 1, \
      T_1 &= abs({thin #mb((none, none)) thin }) = 1, \
      T_2 &= abs({thin #mb(((none, none), none)) thin, quad #mb((none, (none, none))) thin }) = 2, \
      T_3 &= abs({thin #mb((none, (none, (none, none)))) thin, quad #mb((none, ((none, none), none))) thin, quad #mb(((none, none), (none, none))) thin, quad #mb(((none, (none, none)), none)) thin, quad #mb((((none, none), none), none)) thin }) = 5. $
]

#definition[Catalanzahlen][
  Die *Catalanzahlen* $C_0, C_1, C_2, …$ sind rekursiv definiert durch $C_0 := 1$ und
  $ C_(n+1) := sum_(i=0)^n C_i ⋅ C_(n-i) quad "für alle" n ∈ ℕ. $
]<catalanDef>

#beispiel[
  Es gilt:
    $ C_1 &= C_0 C_0 = 1, \
      C_2 &= C_0 C_1 + C_1 C_0 = 2, \
      C_3 &= C_0 C_2 + C_1 C_1 + C_2 C_0 = 2 + 1 + 2 = 5,\
      C_4 &= C_0 C_3 + C_1 C_2 + C_2 C_1 + C_3 C_0 = 5 + 2 + 2 + 5 = 14. $

]

#satz[Binärbäume][
  Für alle $n ∈ ℕ$ gilt $T_n = C_n$.
]<binaerbaeumeCatalan>

#beweis[
  Sei $n ∈ ℕ$ beliebig und $B$ ein Binärbaum mit $n+1$ Knoten. Dann ist $B = (L,R)$ mit $knoten(L) + knoten(R) = n$. Wir können $B$ in drei Schritten festlegen und zählen, wie viele Möglichkeiten wir haben:
  + Wir legen die Anzahl $i ∈ {0,…,n}$ der Knoten im linken Teilbaum fest.
  + Wir wählen einen Binärbaum $L$ mit $knoten(L) = i$. Dafür gibt es $T_i$ Möglichkeiten.
  + Wir wählen einen Binärbaum $R$ mit $knoten(R) = n-i$. Dafür gibt es $T_(n-i)$ Möglichkeiten.
  Jede Wahl liefert einen anderen Baum, und jeder Baum mit $n+1$ Knoten entsteht so. Die Schritte 2 und 3 sind unabhängig voneinander, ihre Anzahlen werden multipliziert. Weil diese Anzahlen von $i$ abhängen, summieren wir über die Wahl in Schritt 1 und erhalten
  $ T_(n+1) = sum_(i=0)^n T_i ⋅ T_(n-i). $
  Das ist dieselbe Rekursion wie für die Catalanzahlen. Weil auch der Startwert $T₀ = C₀ = 1$ gleich ist, folgt $T_n = C_n$ für alle $n ∈ ℕ$. Formal zeigt man das mit starker Induktion (@starkeInduktion), wir lassen sie hier weg.
]

=== Dyck-Pfade
#definition[Gitterpfad][
  Ein *Gitterpfad* in der Ebene startet bei Position $(0,0)$ und springt in jedem Schritt nach oben rechts oder unten rechts#footnote[Auf die genaue Wahl kommt es hier nicht an, solange die Richtungen verschieden sind.], also um $↑ := (1,1)$ oder um $↓ := (1,-1)$. Wir schreiben ihn als Wort $w ∈ {↑,↓}^*$.
]

#definition[Dyck-Pfad][
    Ein *Dyck-Pfad* oder *Dyck-Wort* #skript[(nach Walther von Dyck, Aussprache „Di:k“)] ist ein Gitterpfad, der nie unter die $x$-Achse fällt und auf der $x$-Achse endet.
]

#abbildung(caption: [Die Gitterpfade $↑↓↓↓↑↓↑↑↓↓$ und $↑↑↓↑↑↓↓↓↑↓$ der Länge $10$. Der linke Pfad ist kein Dyck-Pfad, der rechte schon.])[
  #grid(
    columns: 2,
    column-gutter: 3em,
    dyckbild("↑↓↓↓↑↓↑↑↓↓", von: -2, bis: 3),
    dyckbild("↑↑↓↑↑↓↓↓↑↓", von: -2, bis: 3),
  )
]

#beobachtung[
  Ein Dyck-Pfad hat stets gerade Länge. Ist er nicht leer, so beginnt er mit $↑$ und endet mit $↓$.
]
#beweis[
  Der Pfad wechselt mit jedem Schritt zwischen geraden und ungeraden $y$-Koordinaten und die Start- und Zielhöhe ist $0$, also muss die Länge gerade sein. Ein Start mit $↓$ oder Ende mit $↑$ würde unter die $x$-Achse führen.
]

#notation[
  Für $n ∈ ℕ$ sei $D_n$ die Anzahl der Dyck-Pfade der Länge $2n$.
]

#satz[Dyck-Pfade][
  Für alle $n ∈ ℕ$ gilt $D_n = C_n$.
]<dyckCatalan>

#beweisansatz[
  Nehmen wir an, dass $P$ ein Dyck-Pfad ist, der an einem Zwischenschritt auf die $x$-Achse zurückkehrt. Wenn wir $P$ dort in zwei Teile $P_1$ und $P_2$ schneiden, dann sind beide Teile selbst kürzere Dyck-Pfade. Wir wollen nun über alle möglichen Zwischenstellen summieren und für die Anzahl der Teilpfade auf Rekursion vertrauen.

  Ein Problem ist hierbei, dass ein Dyck-Pfad _mehrfach_ (oder gar nicht) auf die $x$-Achse zurückkehren kann, entsprechend mehrere (oder keine) Zerlegungen hat und nicht genau einmal gezählt werden würde. Ein wichtiges Detail im folgenden Beweis ist daher, dass wir den _letzten_ Zwischenstopp auf der $x$-Achse betrachten.
]

#beweis[
  Sei $n ∈ ℕ$. Wir wollen $D_(n+1)$ bestimmen. Sei dazu $P$ ein Dyck-Pfad der Länge $2(n+1) > 0$.
  Wir zerlegen $P = P_1 P_2$, und zwar an der _vorletzten_ Stelle, an der $P$ die $x$-Achse berührt. Diese Stelle gibt es, weil $P$ auf der $x$-Achse startet und endet (liegt sie bei $0$ so ist $P_1$ leer). Die Stelle muss gerade sein, wir nennen Sie $2i$.
  #align(center, dyckbild("↑↑↓↓↑↓↑↑↓↑↑↓↓↓",
    gepunktet: ((0, 6), (7, 13)),
    farben: ((0, 6, catalanRot), (7, 13, catalanBlau)),
    verboten: (7, 13),
    achse: ((0, $0$), (6, $2i$), (14, $2(n+1)$)),
    s: 0.8,
    texte: ((2, 3.1, text(catalanRot, $P_1$)), (11, 4.1, text(catalanBlau, $P'_2$))),
  ))
  Wir legen $P$ fest, indem wir nacheinander wählen:
  - Die Trennstelle gegeben durch $i ∈ {0,1,…,n}$.
  - $P_1$. In Frage kommt jeder Dyck-Pfad der Länge $2i$. Das ergibt $D_i$ Möglichkeiten.
  - $P_2$. Nach Wahl von $i$ macht $P_2$ keinen Zwischenstopp auf der $x$-Achse, der grau markierte Bereich im Bild ist also verboten. Das heißt, dass $P_2 = ↑P'_2↓$ gilt, wobei $P'_2$ ein Dyck-Pfad ist. Für $P'_2$ ist jeder Dyck-Pfad der Länge $2(n+1) - 2i - 2 = 2(n-i)$ möglich. Das ergibt $D_(n-i)$ Möglichkeiten.
  Wir summieren über alle Wahlen von $i$ und multiplizieren jeweils die Anzahlen der Möglichkeiten für $P_1$ und $P'_2$:
  $ D_(n+1) = sum_(i=0)^n D_i ⋅ D_(n-i). $
  Das ist dieselbe Rekursion wie für die Catalanzahlen. Weil auch der Startwert $D_0 = 1$ gleich ist (der leere Pfad ist ein Dyck-Pfad), folgt die Behauptung wie im Beweis von @binaerbaeumeCatalan.
]

=== Klammerausdrücke (im WS26/27 nicht behandelt)

#notation[
  Für $n ∈ ℕ$ sei $K_n$ die Anzahl der wohlgeformten Klammerausdrücke mit $n$ Klammerpaaren, also Länge $2n$.
]

#satz[Klammerausdrücke][
  Für alle $n ∈ ℕ$ gilt $K_n = C_n$.
]<klammerCatalan>

#beweisansatz[
  Man erhält eine Bijektion zwischen wohlgeformten Klammerausdrücken und Dyck-Pfaden, wenn man „$↑$“ mit öffnenden und „$↓$“ mit schließenden Klammern identifiziert.
]
/*
#beweis[
  Mit @dyckCatalan genügt es zu zeigen, dass Klammerausdrücke genau Dyck-Pfaden entsprechen. Um nicht vom Kern des Beweises abzulenken, tun wir so, als wäre $↑$ eine öffnende Klammer und $↓$ eine schließende Klammer. Klammerausdrücke sind dann Wörter in ${↑,↓}^*$, und die rekursive @klammerDef lautet:
  + Das leere Wort ist wohlgeformt.
  + Sind $u$ und $v$ wohlgeformt, so auch $u v$.
  + Ist $u$ wohlgeformt, so auch $"↑"u"↓"$.
  Wir zeigen: Ein Wort $w ∈ {↑,↓}^*$ ist genau dann Dyck-Pfad, wenn es wohlgeformt ist.

  „$⇐$“: Strukturelle Induktion (@strukturelleInduktion) über den Aufbau von $w$.
  / IA (Regel 1): Das leere Wort ist ein Dyck-Pfad. ✓
  / IS (Regel 2): Sei $w = u v$, wobei $u$ und $v$ wohlgeformt sind. Wir dürfen annehmen, dass $u$ und $v$ Dyck-Pfade sind (IV). Als Konkatenation zweier Dyck-Pfade ist $w$ selbst ein Dyck-Pfad.
  / IS (Regel 3): Sei $w = ↑ u ↓$, wobei $u$ wohlgeformt ist. Wir dürfen annehmen, dass $u$ ein Dyck-Pfad ist (IV). Es ist leicht zu sehen, dass $d ↦ ↑d↓$ jeden Dyck-Pfad auf einen Dyck-Pfad abbildet. Also ist $w$ ein Dyck-Pfad.

  „$⇒$“: Starke Induktion über die Länge $n$ von $w$.
  / IA: Für $n = 0$ ist $w$ das leere Wort, nach Regel 1 wohlgeformt. ✓
  / IS: Sei $n ≥ 1$ beliebig, aber fest. Jeder Dyck-Pfad von Länge $m$ mit $m < n$ sei wohlgeformt (IV). Sei $w$ ein Dyck-Pfad der Länge $n$. Wir zerlegen $w = P_1 ↑ P'_2 ↓$ wie im Beweis von @dyckCatalan. $P_1$ und $P'_2$ sind Dyck-Pfade, die kürzer als $w$ sind, nach IV also wohlgeformt. Nach Regel 3 ist $↑ P'_2 ↓$ wohlgeformt und nach Regel 2 dann auch $w = P_1  ↑ P'_2 ↓$. #qedhere
]*/

#bemerkung[Wie passen Binärbäume dazu?][
  Man kann auch eine schöne Bijektion zwischen Binärbäumen und Dyck-Pfaden finden. @catalanBild deutet sie an.
]

#abbildung(caption: [Einander entsprechende Binärbäume, Klammerausdrücke und Dyck-Pfade.])[
  #grid(
    columns: 5,
    column-gutter: 1.6em,
    row-gutter: 1em,
    align: center + horizon,
    binbaumbild((none, (none, (none, none)))),
    binbaumbild((none, ((none, none), none))),
    binbaumbild(((none, none), (none, none))),
    binbaumbild(((none, (none, none)), none)),
    binbaumbild((((none, none), none), none)),
    $((()))$, $(()())$, $()(())$, $(())()$, $()()()$,
    dyckbild("((()))"), dyckbild("(()())"), dyckbild("()(())"), dyckbild("(())()"), dyckbild("()()()"),
  )
]<catalanBild>

=== Eine geschlossene Formel (im WS26/27 nicht behandelt)

#satz[Geschlossene Formel][
  Für alle $n ∈ ℕ$ gilt
  $ C_n = 1/(n+1) binom(2n, n). $
]<catalanFormel>

#beweis[
  Wir zählen gewisse Gitterpfade.
  $ G &:= {↑,↓}^(2n), \
    G^- &:= {P ∈ G mid(|) P "fällt irgendwann unter die" x"-Achse"}, \
    G_k &:= {P ∈ G mid(|) P "endet bei" (2n, k)} quad "für" k ∈ ℤ, \
    G_k^- &:= G_k ∩ G^-  quad "für" k ∈ ℤ. $

  Wir definieren nun eine Funktion $f : G^- → G^-$. Für $P ∈ G^-$ sei $j$ die erste Stelle, an der $P$ unter die $x$-Achse fällt, also die Gerade $y = -1$ erreicht. Sei $f(P)$ der Pfad, der aus $P$ entsteht, wenn man nach der Stelle $j$ die Zeichen $↑$ und $↓$ vertauscht. Bildlich spiegeln wir $P$ ab der Stelle $j$ an der Geraden $y = -1$.
  $ #dyckbild("↑↓↓↓↑↑↑↓↑↓", gespiegelt: 3, linie: -1) $
  Die ersten $j$ Zeichen bleiben dabei unverändert. Also fällt auch $f(P)$ an der Stelle $j$ zum ersten Mal unter die $x$-Achse. Insbesondere gilt $f(P) ∈ G^-$ und $f ∘ f = id_(G^-)$.

  Man sieht nun leicht:
  - Für $P ∈ G_0^-$ gilt $f(P) ∈ G_(-2)^-$ und $f(f(P)) = P$.
  - Für $P ∈ G_(-2)^-$ gilt $f(P) ∈ G_0^-$ und $f(f(P)) = P$.
  Mit @bijektiverBeweis (für $f$ und $g := f$) folgt $|G_0^-| = |G_(-2)^-|$.

  Wir brauchen noch eine Hilfsrechnung. Die Umformungen gelten nur für $n > 0$, das Ergebnis gilt auch für $n = 0$.
  $ binom(2n, n-1) = ((2n)!)/((n-1)! ⋅ (n+1)!) = n/(n+1) ⋅ ((2n)!)/(n! ⋅ n!) = n/(n+1) binom(2n, n). $
  Zusammen erhalten wir, unter Verwendung, dass Dyck-Pfade Gitterpfade sind, die bei $0$ endet und nie unter die $x$-Achse fallen:
  $ C_n = D_n &= |G_0| - |G_0^-| #weil[bijektiver Beweis] \
    &= |G_0| - |G_(-2)^-| #weil[$P ∈ G_(-2)$ fällt zwangsläufig unter die $x$-Achse] \
    &= |G_0| - |G_(-2)| #weil[$P$ hat Endhöhe $k$ g.d.w. $P$ enthält $n+k/2$ mal „$↑$“] \
    &= binom(2n, n) - binom(2n, n-1) #weil[Hilfsrechnung] \
    &= binom(2n, n) - n/(n+1) binom(2n, n) = 1/(n+1) binom(2n, n). qedhere $
]

]

#if zeige(8) [
#kapitelstart(8)
#slidebreak()

= O-Notation

#skript[
  Wir arbeiten auf eine wichtige Schreibweise für ungefähre Größenangaben hin: die O-Notation. Die Hilfsschreibweisen $≺, ≼, ≍, ≽, ≻$, mit denen wir aus didaktischen Gründen starten, sind _nicht_ gängig.
]

#bemerkung[Grundidee][
  Viele Größen hängen von einem Parameter $n$ ab, sind also eine Funktion $f : ℕ → ℝ$. Die genaue Funktion ist oft unbekannt oder unübersichtlich. Zum Beispiel könnte gelten $ f(n) = 21n² - 7 sqrt(n) + 2500. $ Am wichtigsten für das _langfristige Wachstumsverhalten_ von $f$ ist der quadratische Anteil. Konstante Faktoren wie $21$ und langsamer wachsende Terme wie $-7 sqrt(n) + 2500$ wollen wir ausblenden. Wir schreiben
  $ f ≍ n² quad "bzw." quad f ∈ Θ(n²) quad #[(gesprochen: „$f$ ist Theta von $n²$“)] $
  Im Folgenden präzisieren wir, was mit der Notation gemeint ist.
]

#abbildung(slides: 1, caption: [Schreibweisen für ungefähre Größenangaben. Wir werden nur die letzten beiden verwenden.])[
  #table(
    columns: 6,
    align: (left, center,center,center,center,left),
    [Notation],[gängig],[intuitiv],[nützlich],[sauber],[siehe],
    table.hline(),
    [$f = Θ(g)$],[✓],[✗],[✓],[(✓)],[@böse-O-Notation],
    [$f ∈ Θ(g)$],[✓#footnote[Vor allem in der Lehre, besonders in deutschsprachigen Vorlesungen.]],[✗],[(✓)],[✓],[@def-o-notation],
    [$f ≍ g$],[✗],[✓],[(✓)],[✓],[@asymptVergleich],
  )
]

== Vergleich „schließlich“ und „bis auf Konstanten“
<alternative-O-notation>

#notation(kurz: [Mit „$n²$“ meinen wir oft $n ↦ n².$])[Terme als Funktionen][
  In diesem Abschnitt schreiben wir häufig einen Term wie $n²$ und meinen damit die Funktion $n ↦ n²$ (mit unausgesprochenem Definitionsbereich $ℕ$ und Wertebereich $ℝ$). Umgekehrt schreiben wir manchmal ein Funktionssymbol $f$ und meinen den Term $f(n)$.
]

#notation(kurz: [$ℝ⁺$,$ℝ_(≥0)$])[Eingeschränkte Zahlbereiche][
  Seien $ℝ⁺$ die positiven reellen Zahlen und $ℝ_(≥0)$ die nichtnegativen reellen Zahlen.
]

#definition[Schließlich][
  Für jedes $n ∈ ℕ$ sei $A(n)$ eine Aussage und $n₀ ∈ ℕ$. Wir schreiben#footnote[Die Schreibweisen verhalten sich ähnlich wie Quantoren, denn „ab $n₀$ gilt“ und „schließlich gilt“ _binden_ die Variable $n$ ähnlich wie „es existiert ein $n$ für das gilt“ dies tut. Überformal könnte man $#[schließlich]_n$ schreiben, um zu verdeutlichen welche Variable gebunden wird.]
  $ 
    #[*ab* $n₀$ gilt] A(n) defiff &∀n ∈ {n₀,n₀+1,…}: A(n),\
    #[*schließlich* gilt] A(n) defiff &∃n₀ ∈ ℕ: ∀n ∈ {n₀,n₀+1,…}: A(n)\
    ⇔ &∃n₀ ∈ ℕ: "ab" n₀ "gilt" A(n).
  $
]<schliesslich>

#uebung[
  Sei $k ∈ ℕ$. Was gilt schließlich?
  + $n² ≥ 100n$
  + $1+1 = 2$
  + $n$ ist gerade
  + $n > k$
]

#loesung[
  + Die Aussage gilt ab $n₀ = 100$, also gilt sie schließlich.
  + Die Aussage gilt für alle $n$, also gilt sie schließlich (ab $n₀ = 0$).
  + Für jedes $n₀$ gibt es eine größere ungerade Zahl, also gilt „$n$ ist gerade“ nicht schließlich.
  + Die Aussage gilt ab $n₀ = k+1$, also gilt sie schließlich. Wichtig ist hier die Reihenfolge der Quantisierung: Für jedes $k$ gilt schließlich $n > k$. Aber es ist nicht der Fall, dass schließlich „$∀k ∈ ℕ: n > k$“ gilt.
]

#definition[Die Menge $ℱ$][
  $ ℱ := {f : D → ℝ | D ⊆ ℕ "und schließlich gilt" n ∈ D ∧ f(n) ≥ 0}. $
]<mengeF>

#beispiel[
  Jede Funktion $f : ℕ → ℝ_(≥0)$ liegt in $ℱ$. Auch $n ↦ n^2/(n-3)$ liegt in $ℱ$: Zwar ist sie bei $n = 3$ nicht definiert, aber ab $n₀ = 4$ ist sie definiert und positiv.
]

#definition[Relative Stärke von Funktionen][
  Seien $f, g ∈ ℱ$.
  $ f ≼ g & defiff ∃c ∈ ℝ⁺: "schließlich gilt" f(n) ≤ c ⋅ g(n), \
    f ≺ g & defiff ∀c ∈ ℝ⁺: "schließlich gilt" f(n) < c ⋅ g(n), \
    f ≍ g & defiff f ≼ g ∧ g ≼ f. $
  Außerdem sei $g ≽ f defiff f ≼ g$ und $g ≻ f defiff f ≺ g$.\
  #skript[Als Sprechweisen verwenden wir:
  #table(columns: 2,
    [_schreibe_], [_sprich_],
    table.hline(),
    [$f ≺ g$], [#[$f$ wächst (schließlich) schwächer als $g$]],
    [$f ≼ g$], [#[$f$ wächst (schließlich$#[]^*$) höchstens so stark wie $g$]],
    [$f ≍ g$], [#[$f$ wächst (schließlich$#[]^*$) gleich stark wie $g$]],
    [$f ≽ g$], [#[$f$ wächst (schließlich$#[]^*$) mindestens so stark wie $g$]],
    [$f ≻ g$], [#[$f$ wächst (schließlich) stärker als $g$]],
  )
  $#[]^*$ und bis auf konstante Faktoren]
]<asymptVergleich>


#beobachtung[
  Seien $f, g ∈ ℱ$.
  + Gilt schließlich $f(n) ≤ g(n)$, so folgt $f ≼ g$.
  + Aus $f ≺ g$ folgt $f ≼ g$.
]<vergleichEinfach>

#beweis[
  Für 1 wählen wir $c = 1$ in der Definition von $f ≼ g$. Für 2 nutzen wir: Aus einer $∀$-Aussage folgt die zugehörige $∃$-Aussage (bei nichtleerer Grundmenge) und aus $<$ folgt $≤$.
]

#uebung[
  Zeigen Sie:
  + Es gilt $n ≍ 99n$.
  + Es gilt $n ≺ n²$.
  + Es gilt _nicht_ $n ≺ 99n$.
]

#loesung[
  + Für $n ≍ 99n$ sind beide Richtungen zu zeigen:
    - $n ≼ 99n$: Folgt schon mit @vergleichEinfach.
    - $99n ≼ n$: Mit $c = 99$ gilt $99n ≤ c ⋅ n$ sogar für alle $n ∈ ℕ$.
  + $n ≺ n²$: Sei $c > 0$ beliebig. Zu zeigen ist, dass schließlich $n < c⋅n²$ gilt. Weil $c < 1$ möglich ist, ist das nicht selbstverständlich. Aber ab $n₀ := ⌈1/c⌉+1$ gilt $n > 1/c$ und damit gilt schließlich $n < n ⋅ c n = c n²$. Wichtig ist hier: $n₀$ darf (und muss) von $c$ abhängen.
  + $n ⊀ 99n$: Wir prüfen, dass $c = 1/100$ ein Gegenbeispiel für die Allaussage ist. Für jedes $n ≥ 1$ gilt nämlich $n > 99/100 ⋅ n = c ⋅ 99n$, also gilt $n < c⋅99n$ nicht schließlich.
]

#satz[
  #set enum(numbering: "(a)")
  + $≼$ ist eine Quasiordnung auf $ℱ$,
  + $≍$ ist eine Äquivalenzrelation auf $ℱ$.
]<vergleichQuasi>

#beweis[
  #set enum(numbering: "(a)")
  + / Reflexivität: Für $f ∈ ℱ$ gilt $f ≼ f$ nach @vergleichEinfach.
    / Transitivität: Seien $f ≼ g$ und $g ≼ h$. Das heißt
        $ ∃c₁ ∈ ℝ⁺: ∃n₁ ∈ ℕ: "ab" n₁ "gilt": f(n) ≤ c₁ ⋅ g(n) $
        $ ∃c₂ ∈ ℝ⁺: ∃n₂ ∈ ℕ: "ab" n₂ "gilt": g(n) ≤ c₂ ⋅ h(n) $
        Seien $c₁,c₂,n₁,n₂$ solche Zahlen. Wir definieren $c := c₁⋅c₂$ und $n₀ := max(n₁, n₂)$. Ab $n₀$ gilt dann
        $ f(n) ≤ c₁⋅g(n) ≤ c₁⋅c₂⋅h(n) = c⋅h(n). $
        Also gilt $f(n) ≤ c⋅h(n)$ schließlich. Also gilt $f ≼ h$.
  + Wegen $"≍" = "≼" ∩ "≼"^(-1)$ ist $≍$ nach @uebQuasiAequivalenz eine Äquivalenzrelation.#qedhere
]

#skript[
  Ähnlich kann man beweisen:
]

#satz[Gemischte Transitivität][
  Seien $f, g, h ∈ ℱ$.
  $ f ≼ g ∧ g ≺ h ⇒ f ≺ h quad "sowie" quad f ≺ g ∧ g ≼ h ⇒ f ≺ h. $
]<gemischteTransitivitaet>

== Die wichtigsten Abschätzungsregeln

#skript[
  Mit den folgenden Regeln muss man die Definitionen nur noch selten direkt nachrechnen.
]

#notation(kurz: $ log n = log_2(n), quad log^3 n^b + c = (log_2(n^b))^3 + c $)[Logarithmen][
  Logarithmen schreibt man oft ohne Klammern. Lässt man die Basis weg, so ist sie implizit $2$. Addition bindet schwächer als log und das wiederum schwächer als Multiplikation und Exponentiation. Ein Exponent am Logarithmus bezieht sich auf das Ergebnis. Zum Beispiel gilt:
  $ log n = log_2(n) quad "und" quad log^3 n^b + c = (log_2(n^b))^3 + c. $
  Ein Produkt, in dem ein Logarithmus vorne steht, braucht daher Klammern: $(log n) ⋅ m$ ist etwas anderes als $log n ⋅ m = log(n m)$. Steht der Logarithmus hinten, wie in $n log n$, sind keine Klammern nötig.
]<logKonvention>

#satzOhneFarbe[Wachstumshierarchie][
  Für $c₁, c₂, c₃, c₄ ∈ ℝ⁺$ gilt
    $ 1 ≺ log^(c₄) log n ≺ log^(c₃) n ≺ n^(c₂) ≺ 2^(c₁ n). $
  #merkregel("Hierarchie")[*exp schlägt poly schlägt log schlägt log log schlägt 1*]<regelHierarchie>
]<hierarchie>

#begründung[
  Wir liefern eine Intuition für die Teilaussage:
  $ log n ≺ n^(10) ≺ 2^(n) $
  Wir untersuchen, was mit den Funktionswerten geschieht, wenn wir die Argumente verdoppeln.
  #table(
    columns: 4,
    align: center,
    [$f(n)$],[$log n$],[$n^(10)$],[$2^(n)$],
    table.hline(),
    [$f(2n)$],[$f(n)+1$],[$f(n)⋅2^(10)$],[$f(n)²$],
  )
  Der alte Funktionswert wird also um 1 erhöht, mit $2^10 ≈ 1000$ multipliziert oder quadriert. Wir fragen uns, welcher Effekt langfristig stärker ist.
  Wiederholtes Quadrieren ist am stärksten: Mit jedem Schritt verdoppelt sich die Anzahl der _Stellen_ der Zahl in etwa. Wiederholtes Multiplizieren ist schwächer: Mit jedem Schritt erhöht sich die Anzahl der Stellen um eine Konstante, hier um $+3$. Am schwächsten ist wiederholtes Addieren von $1$.
]

#satzOhneFarbe[
  Sei $f ∈ ℱ$ mit $f ≻ 1$ und seien $a,b ∈ ℝ$ mit $a < b$. Dann gilt $ f(n)^a ≺ f(n)^b. $
  #merkregel("Potenzvergleich")[*die höhere Potenz schlägt die niedrigere*]<regelPotenzvergleich>
]<potenzregel>

#begründung[
  Zu zeigen ist, dass für alle $c ∈ ℝ⁺$ schließlich gilt:
  $ f(n)^a < c⋅f(n)^b ⇔ f(n)^(b-a) > 1/c. $
  Weil $f$ über jede Grenze wächst und $b-a > 0$ ist, wächst auch $f(n)^(b-a)$ schließlich über $1/c$.
]

#uebung[
  Begründen Sie mit Merkregeln und Rechnen:
  + $n² ≺ n⁵$
  + $sqrt(n) ≺ n²$
  + $1/(n²) ≺ 1/n$
  + $2^(5 log n) ≺ n^6$
  + $(log n)^2 ≺ n$
  + $n^100 ≺ "1,01"^n$
  + $2^n ≺ 3^n$
]

#loesung[
  + $n² ≺ n⁵$ nach @regelPotenzvergleich mit $f(n) = n$.
  + $sqrt(n) = n^(1/2) ≺ n²$ nach @regelPotenzvergleich.
  + $1/(n²) = n^(-2) ≺ n^(-1) = 1/n$ nach @regelPotenzvergleich. Die Exponenten dürfen negativ sein.
  + Es gilt $2^(5 log n) = (2^(log n))⁵ = n⁵ ≺ n⁶$.
  + $log^2 n ≺ n$ nach @regelHierarchie.
  + Es gilt $"1,01"^n = 2^(n log "1,01")$ mit $log "1,01" > 0$, also $n^100 ≺ "1,01"^n$ nach @regelHierarchie.
  + Weil $log_2 3 ≈ 1.58 > 1$ ist, folgt mit @regelPotenzvergleich:
    $ 2^n = (2^n)^1 ≺ (2^n)^(log 3) = 2^(n log 3) = 3^n. $
]

#satzOhneFarbe[Vereinfachungsregeln][
  Seien $f, f', g ∈ ℱ$ und $c ∈ ℝ⁺$.
  #merkregel("Konstanten weglassen")[*konstante Faktoren kann man weglassen*]<regelKonstanten>
  Formal: Es gilt $c f ≍ f$.
  #merkregel("Größter Term")[*in Summen genügt der größte Term*]<regelGroessterTerm>
  Formal:
    - Aus $g ≼ f$ folgt $f + g ≍ f$.
    - Aus $g ≺ f$ folgt $f - g ≍ f$.
  #merkregel("Teile vereinfachen")[*um Summen, Produkte und Quotienten zu vereinfachen,\
  vereinfacht man ihre Teile*]<regelTeile>
  Formal: Seien alle Funktionen schließlich positiv.
  #set math.frac(style: "horizontal")
  $
    f ≍ f' &"impliziert" &f + g ≍ f' + g, quad & f⋅g ≍ f'⋅g &"und" g/f ≍ g/f'\
    f ≼ f' &"impliziert" &f + g ≼ f' + g, quad & f⋅g ≼ f'⋅g &"und" g/f ≽ g/f'\
    f ≺ f' &"impliziert" & & f⋅g ≺ f'⋅g &"und" g/f ≻ g/f'\
  $
]<rechenregeln>

#uebung[
  Finden Sie für die folgenden Funktionen $f$ jeweils eine möglichst einfache Funktion $g$, sodass $f ≍ g$ gilt.
  + $17n²$
  + $3n⁵ + n⁴ + 15n² - n$
  + $2n(n³ + 2n + 1) - 2n⁴$
  + $binom(n,3)$
  + $binom(n,3)^10$
  + $log^2_3 4n⁵$
  + $n² + n log^2 n$
  + $3^(2n²+n+log_3 n + 1)$
]

#loesung[
  + $17n² ≍ n²$ (@regelKonstanten).
  + $3n⁵ + n⁴ + 15n² - n ≍ n⁵$: Es gilt $n, n², n⁴ ≺ n⁵$ (@regelPotenzvergleich) sowie $15n² ≍ n²$ und $3n⁵ ≍ n⁵$ (@regelKonstanten). Also sind die Terme $n⁴$, $15n²$ und $n$ alle $≺ 3n⁵$ (@gemischteTransitivitaet). Nach @regelGroessterTerm bleibt nur $3n⁵$ übrig, und $3n⁵ ≍ n⁵$.
  + $2n(n³ + 2n + 1) - 2n⁴ = 4n² + 2n ≍ 4n² ≍ n²$. Hier muss man zunächst exakt rechnen um die $n⁴$-Terme loszuwerden. Die @regelGroessterTerm kann das nicht leisten, weil die Konstanten hierbei eine Rolle spielen.
  + $binom(n, 3) = (n(n-1)(n-2))/6 ≍ n ⋅ n ⋅ n = n³$ durch Weglassen von $1/6$ (@regelKonstanten) und getrennte Vereinfachung der Faktoren $n - 1 ≍ n$ und $n - 2 ≍ n$ (@regelTeile).
  + $binom(n, 3)^10 ≍ (n³)^10 = n^30$, denn die zehnte Potenz ist ein Produkt aus zehn Faktoren, die man einzeln durch $n³$ ersetzen darf (@regelTeile).
  + Es gilt $log_3^2 4n⁵ = (log_3(4n⁵))²$ und
    $ log_3(4n⁵) = (log(4n⁵))/(log 3) = (2 + 5 log n)/(log 3) ≍ log n. $
    Also ist $log_3^2 4n⁵ ≍ log^2 n$ nach @regelTeile.
  + $n² + n log^2 n ≍ n²$: Aus $log^2 n ≺ n$ (@regelHierarchie) folgt durch Multiplikation mit $n$, dass $n log^2 n ≺ n²$ (@regelTeile). Nach @regelGroessterTerm bleibt in der Summe nur $n²$.
  + Nur die $+1$ im Exponenten entspricht einem konstanten Faktor. Es wird daher kaum einfacher:
    $ 3^(2n² + n + log_3 n + 1) &= 3^(2n²)⋅3^n⋅3^(log_3 n) ⋅ 3\
     &= 3^(2n²)⋅3^n⋅n⋅3 ≍ 3^(2n²)⋅3^n⋅n. $
]

#satzOhneFarbe[Vergleich durch Division][
  Seien $f, g ∈ ℱ$, wobei $g$ schließlich positiv ist, und sei $R ∈ {≺, ≼, ≍, ≽, ≻}$. Dann gilt
  $ f class("relation", R) g ⇔ (frac(f,g, style: "horizontal")) class("relation", R) 1. $
  #merkregel("Quotiententest")[*statt $f$ mit $g$ zu vergleichen kann man $f/g$ mit $1$ vergleichen*]<regelQuotiententest>
]<division>

#satzOhneFarbe[Grenzwertkriterium][
  Seien $f, g ∈ ℱ$, wobei $g$ schließlich positiv ist. Existiert der Grenzwert $L := lim_(n→∞) f(n)/g(n) ∈ ℝ ∪ {∞}$, so gilt
  $
    &L = 0 &&⇔ f ≺ g \
    &L ∈ ℝ⁺ &&⇔ f ≍ g \
    &L = ∞ &&⇔ f ≻ g.
  $
]<grenzwertkriterium>

#uebung[
  Vergleichen Sie durch Division:
  + $f(n) = n⁵$ und $g(n) = n²$
  + $f(n) = n log^2 n$ und $g(n) = n^(3/2) log n$
]

#loesung[
  + Es gilt $(n⁵)/(n^2) = n³ ≻ 1$ (@regelHierarchie), also $n⁵ ≻ n²$ nach @regelQuotiententest.
  + Es gilt $(n log^2 n)/(n^(3/2) log n) = (log n)/sqrt(n)$. Wegen $log n ≺ sqrt(n)$ (@regelHierarchie) gilt $(log n)/sqrt(n) ≺ 1$ (@regelQuotiententest). Also ist $(n log^2 n)/(n^(3/2) log n) ≺ 1$ und damit $n log^2 n ≺ n^(3/2) log n$ (wieder @regelQuotiententest).
]

== Die O-Notation
<echte-o-notation>

#skript[In der Informatik verwendet man statt der Relationen $≼, ≺, ≍, ≽, ≻$ die $O$-Notation.]

#definition[$O$-Notation][ Für $g ∈ ℱ$ definieren wir
  $
    o(g) &:= { f ∈ ℱ mid(|) f ≺ g },\
    O(g) &:= { f ∈ ℱ mid(|) f ≼ g },\
    Θ(g) &:= { f ∈ ℱ mid(|) f ≍ g },\
    Ω(g) &:= { f ∈ ℱ mid(|) f ≽ g },\
    ω(g) &:= { f ∈ ℱ mid(|) f ≻ g }.
  $
]<def-o-notation>
#bemerkung(slides: 1)[Übersetzungstabelle][
  Seien $f,g ∈ ℱ$.
  #align(center, table(
    columns: 3,
    inset: (x: 4pt, y: 5pt),
    align: (center, left, left, left),
    stroke: none,
    table.header([$O$-Notation], [sprich], [@alternative-O-notation],),
    table.hline(stroke: 0.5pt),
    $f ∈ o(g)$, [„$f$ ist klein o von $g$“], $f ≺ g$,
    $f ∈ O(g)$, [„$f$ ist O von $g$“], $f ≼ g$,
    $f ∈ Θ(g)$, [„$f$ ist Theta von $g$“], $f ≍ g$,
    $f ∈ Ω(g)$, [„$f$ ist Omega von $g$“], $f ≽ g$,
    $f ∈ ω(g)$, [„$f$ ist klein omega von $g$“], $f ≻ g$,
  ))
  Man schreibt also $3n² - 5n ∈ Θ(n²)$ statt $3n² - 5n ≍ n²$.
]<oNotation>

#stand[nach Mittwoch 9.12.2026]

#uebung[
  Wie verhalten sich die folgenden Funktionen zueinander? Verwenden Sie jeweils $o$, $Θ$ oder $ω$.
  + $log^3 n$ und $n^(1/3)$
  + $n² + n sqrt(n)$ und $(n - log n)²$
  + $n²$ und $(log n)^(log n)$
]

#loesung[
  + $log^3 n ≺ n^(1/3)$. Also ist $log^3 n ∈ o(root(3, n))$ bzw. $root(3,n) ∈ ω(log^3 n)$.
  + Es gilt $n sqrt(n) = n^(3/2) ≺ n²$ also $n² + n sqrt(n) ≍ n²$ (@regelGroessterTerm). Wegen $log n ≺ n$ gilt $n - log n ≍ n$ (ebenfalls @regelGroessterTerm) und damit $(n - log n)² ≍ n²$ (@regelTeile). Also ist $n² + n sqrt(n) ∈ Θ((n - log n)²)$.
  + Erst umformen: $(log n)^(log n) = (2^(log log n))^(log n) = (2^(log n))^(log log n) = n^(log log n)$. Wir dividieren:
    $ (n²)/(n^(log log n)) = n^(2 - log log n) ≤ n^(-1) quad "für" n ≥ 2^8, $
    denn dann ist $log log n ≥ 3$. Wegen $n^(-1) ≺ 1$ folgt $(n²)/((log n)^(log n)) ≺ 1$. Also folgt $n² ≺ (log n)^(log n)$ (@regelQuotiententest), und daher $n² ∈ o((log n)^(log n))$.
]

#bemerkung(slides: "titel")[Gleichungen mit O-Notation][
  In der Praxis wird O-Notation oft in einer eigentümlichen Weise verwendet. Wir wollen sie erwähnen, aber im Folgenden vermeiden.
  Man schreibt manchmal Gleichungen wie
  $ binom(n, 2) = n^2/2 - O(n). $
  Hier steht $O(n)$ stellvertretend für eines seiner Elemente. Noch wilder sind schrittweise Abschätzungen wie
  $ 2^n binom(n, 2) = 2^n Θ(n²) = 2^(n + o(n)). $
  Die rechte Gleichung bedeutet: Egal, welchen Vertreter aus $Θ(n²)$ man einsetzt, es gibt einen Vertreter aus $o(n)$, den man einsetzen kann, sodass die Gleichung gilt. Besonders befremdlich ist, dass solche Gleichungen mit $O$-Notation eine Richtung haben: Vertauscht man linke und rechte Seite, so wird die Aussage falsch.
]<böse-O-Notation>

== Fallstricke

#skript[
  Die Relationen $≼$, $≺$ und $≍$ auf $ℱ$ verhalten sich in vieler Hinsicht wie $≤$, $<$ und $=$ auf $ℝ$. Es gibt aber wichtige Unterschiede.
]

#uebung[
  Warum folgt aus $f ≺ f'$ nicht $f + g ≺ f' + g$?
]

#loesung[
  Es gilt zwar $1 ≺ n$ aber $1+n² ≍ n + n²$. Eine große Funktion $g$ kann also den Unterschied zwischen $f$ und $f'$ überdecken.
]

#uebung[
  Geben Sie jeweils Funktionen an, sodass gilt:
  + $f(n) ≺ f'(n)$ aber $log(f(n)) ≍ log(f'(n))$
  + $f(n) ≍ f'(n)$ aber $2^(f(n)) ≺ 2^(f'(n))$
  + $f(n) ≍ f'(n)$ aber der Grenzwert $limits(lim)_(n → ∞) f(n)/(f'(n))$ existiert nicht
]
#loesung[
  Im ersten Fall eignet sich $f(n) = n$ und $f'(n) = n²$. Denn:
  $ log f(n) = log n ≍ 2⋅log n = log n² = log f'(n). $
  Im zweiten Fall eignet sich $f(n) = n$ und $f'(n) = 2n$. Denn:
  $ 2^(f(n)) = 2^n ≺ (2^n)^2 = 2^(2n) = 2^(f'(n)). $
  Im dritten Fall eignet sich $f(n) = 2+sin(n)$ und $f'(n) = 1$.
]

#satz[
  Es gibt $f,g,h ∈ ℱ$, sodass
  + weder $f ≼ g$ noch $g ≼ f$ gilt (d.h. $≼$ ist nicht total).
  + es gilt $f ≼ h$, aber weder $f ≺ h$ noch $f ≍ h$ gilt.
]<fallstricke>

#beweis[
  Folgende Funktionen sind Beispiele für beides:
  $ f(n) := cases(n & "falls" n "gerade", 0 & "sonst",) quad g(n) := cases(0 & "falls" n "gerade", n & "sonst",) quad h(n) := n. $
]

== Jenseits von exponentiellem Wachstum

#satz[Abschätzungen der Fakultät][
  Sei $k ∈ ℝ⁺$ beliebig. Dann gilt $2^(k n) ≺ (n/2)^(n/2) ≤ n! ≤ n^n$.
]<fakultaet>

#beweis[
  Die „$≤$“-Beziehungen sind leicht zu sehen. Für $n = 1$ prüft man sie direkt. Für $n ≥ 2$ gilt:
  $ n^n ≥ n⋅(n-1)⋅…⋅2⋅1 = n! ≥ product_(i = 0)^(⌊n/2⌋) (n-i) ≥ product_(i = 0)^(⌊n/2⌋)n/2 ≥ (n/2)^(n/2). $
  Im letzten Schritt verwenden wir $n/2 ≥ 1$.
  Für die „$≺$“-Beziehung sei $k ∈ ℝ⁺$ beliebig. Dann gilt ab $n₀ := 2⋅4^(k+1)$:
  $ (n/2)^(n/2) ≥ ((2⋅4^(k+1))/2)^(n/2) = 4^((k+1)⋅n/2) = 2^((k+1)n). $
  Wegen $2^((k+1)n) = (2^n)^(k+1) ≻ (2^n)^k = 2^(k n)$ (@regelPotenzvergleich) folgt mit @vergleichEinfach und @gemischteTransitivitaet, dass $2^(k n) ≺ (n/2)^(n/2)$.
]

#korollar[Logarithmus der Fakultät][
  Es gilt $log(n!) ≍ n log n$.
]<logFakultaet>

#beweis[
  Der Logarithmus ist monoton wachsend, das heißt aus $x ≤ y$ folgt $log x ≤ log y$. Wir erhalten
  $
    n log n &= log(n^n) ≥ log(n!) ≥ log((n/2)^(n/2))\
            &= n/2 log(n/2) = n/2 (log n -1) ≍ n log n.
  $
  Insofern ist $log(n!)$ von beiden Seiten durch $n log n$ eingesperrt, es gilt also $log(n!) ≼ n log n$ und $log(n!) ≽ n log n$, also $log(n!) ≍ n log n$.
]

#bemerkung(slides: 1)[Stirling-Formel][
  Es gilt $n! ≍ sqrt(n) (n/e)^n$.
]

]

#stichpunktgrenze

#if zeige(9) [
#kapitelstart(9)
#slidebreak()

#let ggT = math.op("ggT")
#let pmod(n) = $med \(mod #n\)$
#let grau(x) = text(fill: luma(55%), x)

= Modulorechnung
<sec:modulo>

#skript[
  Beim Rechnen mit Uhrzeiten und Wochentagen rechnen wir wie gewohnt mit ganzen Zahlen. Verlässt das Ergebnis aber den zulässigen Bereich, kommt es von der anderen Seite wieder herein: $9$ Uhr plus $5$ Stunden ist $2$ Uhr. In diesem Kapitel machen wir diese _Modulorechnung_ präzise.
]

#abbildung(caption: [Rechnen modulo $12$ auf dem Zifferblatt (mit $0$ statt $12$): $9 + 5 = 14$ landet bei $2$.])[
  #uhrbild()
]<abbUhr>

#definition[Division mit Rest][
  Für $a ∈ ℤ$ und $b ∈ ℕ⁺$ sei
  $ a mod b := a - b ⋅ ⌊a/b⌋ ∈ {0,…,b-1}, $
  gesprochen „$a$ modulo $b$“, der *Rest* von $a$ bei Division durch $b$.
]<divisionMitRest>

#uebung[
  Bestimmen Sie
  + $18 mod 5$,
  + $7 mod 1$,
  + $-3 mod 5$.
]

#loesung[
  + Es gilt $18 mod 5 = 18 - 5⋅⌊18/5⌋ = 18 - 5⋅3 = 3$.
  + Es gilt $7 mod 1 = 7 - 1⋅⌊7/1⌋ = 0$. (Rechnen mod 1 ergibt immer $0$.)
  + Es gilt $-3 mod 5 = -3 - 5⋅⌊-3/5⌋ = -3 - 5⋅(-1) = -3+5 = 2$.\
    Doch Vorsicht: Für negative Argumente ist der Modulo-Operator in Programmiersprachen nicht einheitlich definiert. In Python ergibt `-3 % 5` wie bei uns den Wert `2`, in C und Java dagegen den Wert `-3`.
]

#beispiel[Anwendungen][
  / Wochentage.: Ist heute Montag, dann ist in $100$ Tagen Mittwoch, denn $100 mod 7 = 2$.
  / Ganzzahlige Datentypen.: Ein vorzeichenloser 32-Bit-Integer speichert nur Zahlen aus ${0,…,2^32 - 1}$. Addition und Multiplikation werden modulo $2^32$ ausgeführt. Zum Beispiel ergibt $5-6$ den Wert $2^32 - 1 = 4.294.967.295$.
  / Kryptographie.: Die Caesar-Verschlüsselung nummeriert die Buchstaben $A, …, Z$ mit $0, …, 25$ und verschiebt jeden Buchstaben um einen geheimen Offset $d$, verschlüsselt also mit $x ↦ (x + d) mod 26$. Für $d = 3$ wird aus `HALLO` so `KDOOR`. Entschlüsselt wird mit $x ↦ (x - d) mod 26$. Moderne Verfahren sind viel raffinierter, trotzdem spielt Modulorechnung oft eine Rolle.
]

== Modulo als Äquivalenzrelation

#definition[Teilbarkeit#footnote[Teilbarkeit als Relation auf $ℕ$ hatten wir schon mal in @bspRelationen erwähnt.] auf $ℤ$][
  Für $a, b ∈ ℤ$ sei
  $ a divides b defiff ∃k ∈ ℤ: a ⋅ k = b. $
]

#definition[Kongruenz][
  Sei $n ∈ ℕ⁺$. Wir definieren eine Relation $≡_n$ auf $ℤ$, nämlich *Kongruenz modulo $n$*. Für $x, y ∈ ℤ$ gilt
  $ x ≡_n y defiff n divides x - y. $
  Gesprochen: „$x$ ist kongruent zu $y$ modulo $n$“.
]<kongruenz>

#notation[
  Statt $x ≡_n y$ schreibt man meist $x ≡ y med (mod n)$ oder einfach $x ≡ y$, wenn $n$ aus dem Kontext klar ist.
]

#beispiel[
  Es gilt $17 ≡ 2 med (mod 5)$ und $-3 ≡ 2 med (mod 5)$.
]

#satz[Restklassen][
  #set enum(numbering: "(1)")
  Sei $n ∈ ℕ⁺$.
  + Für alle $x, y ∈ ℤ$ gilt $x ≡_n y ⇔ x mod n = y mod n$.
  + $≡_n$ ist eine Äquivalenzrelation auf $ℤ$ mit genau $n$ Äquivalenzklassen:
    $ quot(ℤ, ≡_n) = {[0], [1], …, [n-1]}. $
    Diese Äquivalenzklassen heißen *Restklassen* modulo $n$.
]<restklassen>

#beweis[
  #set enum(numbering: "(1)")
  + Für $x, y ∈ ℤ$ gilt
    $ x ≡_n y
      &⇔^"Def." n divides x - y\
      &⇔ n divides (x mod n) - (y mod n)\
      &⇔ x mod n = y mod n. $
    Die zweite Äquivalenz gilt, weil $x$ und $x mod n$ sich nur um ein Vielfaches von $n$ Unterscheiden (analog $y$ und $y mod n$). Die letzte Äquivalenz gilt, weil die Differenz zweier Zahlen aus ${0,…,n-1}$ zwischen $-(n-1)$ und $n-1$ liegt und dort nur $0$ ein Vielfaches von $n$ ist.
  + Nach (1) gilt $x ≡_n y ⇔ f(x) = f(y)$ für die Funktion
    $ f: ℤ → {0,…,n-1}, quad x ↦ x mod n. $
    Nach @induziert ist $≡_n$ eine Äquivalenzrelation mit den Äquivalenzklassen:
    $ quot(ℤ,≡_n) &= {f^(-1)({k}) | k ∈ f(Z)} &&#weil[$f$ surjektiv]\
    &= {f^(-1)({0}),f^(-1)({1}),…,f^(-1)({n-1})} &&\
    &= {[0],[1],…,[n-1]}. qedhere $
]

#abbildung(caption: [Die Restklassen modulo $n = 12$ als Strahlen. Die ganzen Zahlen liegen auf einer Spirale, die sich nach innen mit den negativen Zahlen fortsetzt. Jede Zahl liegt auf dem Strahl ihrer Restklasse, zum Beispiel ist $[2] = {…, -10, 2, 14, 26, …}$.])[
  #spiralbild(markiert: (), strahlen: (2,))
]<abbSpirale>

#abbildung(slides: 1, caption: [Verschiedene Schreibweisen für dieselbe Aussage über $x, y ∈ ℤ$ und $n ∈ ℕ⁺$.])[
  #table(
    columns: 2,
    align: (left, left),
    table.header[*Schreibweise*][*Lesart*],
    table.hline(),
    [$n divides x - y$], [$x - y$ ist ein Vielfaches von $n$.],
    [$x mod n = y mod n$], [$x$ und $y$ haben denselben Rest modulo $n$.],
    [$x ≡_n y$], [$x$ und $y$ stehen in der Relation $≡_n$.],
    [$x ≡ y pmod(n)$], [$x$ ist kongruent zu $y$ modulo $n$.],
    [$[x] = [y]$], [$x$ und $y$ liegen in derselben Restklasse.],
    [$∃k ∈ ℤ: x = y + k n$],[$x$ und $y$ unterscheiden sich um Vielfaches von $n$]
  )
]<abbSchreibweisen>

== Rechnen modulo $n$

#beobachtung[Zwischenergebnisse ersetzen][
  Soll ein Term aus ganzen Zahlen, $+$, $-$ und $⋅$ modulo $n$ ausgewertet werden, so darf man jederzeit Zahlen durch kongruente Zahlen ersetzen. Zum Beispiel gilt
  $ 19 ⋅ 27 ⋅ 10 + 8 ≡ 5 ⋅ (-1) ⋅ 3 + 1 = -14 ≡ 0 pmod(7). $
]<zwischenergebnisse>

#begründung[
  Formal ist hier eine strukturelle Induktion über den Aufbau des Terms zu führen. Tauscht man zum Beispiel in einem Produkt $u v$ einen der Faktoren $u$ durch $u' ≡ u$ aus, so gilt $u' v ≡ u v$. Dasselbe ist für Summen und Differenzen zu prüfen.
]

#bemerkung[Vorsicht bei Potenzen][
  Für $k ∈ ℕ$ ist $a^k$ ein Produkt aus $k$ Faktoren $a$. Die Basis $a$ darf man also durch eine kongruente Zahl ersetzen, den Exponenten $k$ aber nicht. Zum Beispiel gilt modulo $3$ zwar $4 ≡ 1$, aber $2^4 = 16 ≡ 1 ≢ 2 = 2^1$.
]

#uebung[
  Bestimmen Sie die letzte Dezimalziffer von $7^2026$.
]

#loesung[
  Die letzte Dezimalziffer ist der Rest modulo $10$. Es gilt:
  $
    7^2 = 49 ≡ 9  ≡ -1 med (mod 10) quad  ⇒ quad 7^4 = (7^2)^2 ≡ (-1)^2 ≡ 1\
    ⇒ quad 7^2026 ≡ 7^(4⋅506 + 2) = (7^4)^(506)⋅7^2 ≡ 1^506 ⋅ 9 = 9 med (mod 10).
   $
  Man kann also in diesem Fall im Exponenten modulo $4$ rechnen, aber nicht modulo $10$ (z.B. gilt $7^12 ≢  7^2$).
]

== Kongruenzgleichungen

=== Inverse modulo $n$

#beispiel[Lösen einer linearen Gleichung][
  Um eine Gleichung wie $4x+3=5$ zu lösen, bringt man zunächst gleichartige Terme auf die selbe Seite und erhält $4x = 2$. Jetzt würde man gerne „durch 4 Teilen“. Auf $ℤ$ geht das aber nicht ohne Weiteres.
  #align(center, table(
    columns: 3,
    align: (center,left, left),
    table.header[*Bereich*][*Gleichung*][*Lösungen*],
    table.hline(),
    [$ℝ$], [$4x = 2$], [$x = 1/2$],
    [$ℤ$], [$4x = 2$], [keine, denn $1/2 ∉ ℤ$],
    [$ℤ$], [$4x ≡ 2 pmod(8)$], [keine, denn $4x ≡ 0$ oder $4x ≡ 4$],
    [$ℤ$], [$4x ≡ 2 pmod(9)$], [alle $x$ mit $x ≡ 5 pmod(9)$],
  ))
  Die Lösung modulo $9$ kann man systematisch finden: Es gilt $4 ⋅ 7 = 28 ≡ 1 pmod(9)$. In diesem Sinne ist $7$ ein _multiplikatives Inverses_ von $4$ modulo $9$. Damit gilt
  $ 4x ≡ a pmod(9) quad ⇔^(→^(⋅7))_(←^(⋅4)) quad 7 ⋅ 4 ⋅ x ≡ 7a pmod(9) quad ⇔ quad x ≡ 7a pmod(9). $
  Für $a = 2$ ergibt sich $x ≡ 14 ≡ 5 pmod(9)$.
]<bspInverses>

#skript[
  Im Folgenden klären wir: Wann gibt es zu $a$ eine Zahl $t$ mit $a t ≡ 1 pmod(n)$, und wie findet man sie?
]

#satz[Inverse modulo $n$][
  Sei $n ∈ ℕ⁺$ und $a ∈ ℤ$. Es gibt genau dann ein $t ∈ ℤ$ mit $a ⋅ t ≡ 1 pmod(n)$, wenn $ggT(n, a) = 1$ gilt.
]<inversModN>

#skript[
  Für den Beweis brauchen wir den Euklidischen Algorithmus.
]

=== ggT, Euklidischer Algorithmus und Lemma von Bézout

#definition[Größter gemeinsamer Teiler][
  #show footnote: box
  Für $a, b ∈ ℤ$ sei
  $
    ggT(a, b) := cases(0 &
    #[falls#footnote[Jede Zahl teilt $0$. Bezüglich der Teilbarkeit ist $0$ also der „größte“ Teiler von $0$ (vgl. @hasseTeiler). Die Konvention erspart Fallunterscheidungen.]]
    (a,b) = (0,0),
    max {d ∈ ℕ mid(:) d divides a ∧ d divides b} & "sonst".)
  $
  Wir sagen $a$ und $b$ sind *teilerfremd*, falls $ggT(a,b) = 1$.
]<ggT>

#bemerkung[Wohldefiniertheit][
  Das Maximum einer Menge $D ⊆ ℕ$ existiert nur wenn $D$ endlich und nicht leer ist. Für die Menge in der $ggT$ Definition ist das der Fall, denn sie enthält $1$ und wenn $a ≠ 0$ gilt, so gilt $d ≤ |a|$ für jeden Teiler $d ∈ ℕ$ von $a$.
]

#uebung[
  Bestimmen Sie $ggT(6, 10), ggT(-18, 27)$ und $ggT(10, 0)$.
]
#loesung[
  $ggT(6, 10) = 2$, $ggT(-18, 27) = 9$ und $ggT(10, 0) = 10$.
]

#lemma[Rechenregeln für den ggT][
  #set enum(numbering: "(1)")
  Für alle $a, b ∈ ℤ$ gilt:
  + $ggT(a, b) = ggT(|a|, |b|)$,
  + $ggT(a, b) = ggT(b, a)$,
  + $ggT(a, b) = ggT(a - k b, b)$, für beliebiges $k ∈ ℤ$,
  + $ggT(a, b) = ggT(a mod b, b)$, falls $b > 0$.
]<ggTRegeln>

#beweis[
  #set enum(numbering: "(1)")
  Der Fall $a = b = 0$ ist leicht zu überprüfen. Im Folgenden sei $(a,b) ≠ (0,0)$. Wir zeigen jeweils, dass auf beiden Seiten die selbe Menge gemeinsamer Teiler vorliegt. Dann stimmen auch die Maxima überein.
  + $a$ hat die selben Teiler wie $-a$ und $b$ die selben Teiler wie $-b$.
  + Die Definition ist symmetrisch in $a$ und $b$.
  + Wir zeigen: Gilt $d | a$ und $d | b$ so folgt auch $d | a - k b$. Ein gemeinsamer Teiler links ist also ein gemeinsamer Teiler rechts. (Die Umkehrung zeigt man ähnlich.)
    Sei also $d | a$ und $d | b$ und seien $a',b' ∈ ℤ$ mit $a = d a'$ und $b = d b'$. Dann gilt:
    $ a - k b = d a' - k d b' = d (a' - k b') "also" d | a - k b. $
  + Folgt aus (3) mit $k := ⌊a/b⌋$, denn $a mod b = a - ⌊a/b⌋ ⋅ b$.#qedhere
]

#satz[Euklidischer Algorithmus][
  Für alle $a, b ∈ ℕ$ gilt
  $ ggT(a, b) = cases(a & "falls" b = 0, ggT(b, a mod b) & "falls" b > 0.) $
  Wendet man diese Gleichung wiederholt an, so erreicht man nach endlich vielen Schritten den Fall $b = 0$.
]<euklid>

#beweis[
  Für $b = 0$ ist jede Zahl ein Teiler von $b$. Die gemeinsamen Teiler sind also die Teiler von $a$, und der größte ist $a$ (für $a = 0$ nach Konvention). Für $b > 0$ gilt nach @ggTRegeln (4) und (2)
  $ ggT(a, b) = ggT(a mod b, b) = ggT(b, a mod b). $
  Die Rekursion kommt nach endlich vielen Schritten zu einem Ende, weil $a mod b < b$ gilt. Das zweite Argument wird also in jedem Schritt echt kleiner.
]

#uebung[
  Bestimmen Sie $ggT(7,11)$ mit @euklid.
]
#loesung[
  Anwenden der Rekursionsformel liefert:
  $ ggT(7, 11) &= ggT(11, 7) = ggT(7, 4) = ggT(4, 3)\
  &= ggT(3, 1) = ggT(1, 0) = 1. $
  Ist wie hier $a < b$, so vertauscht der erste Schritt lediglich die Argumente.
]

#satz[Lemma von Bézout][
  Seien $a, b ∈ ℤ$. Dann gibt es $s, t ∈ ℤ$ mit
  $ s ⋅ a + t ⋅ b = ggT(a, b). $
]<bezout>

#beweis[
  Ohne Beschränkung der Allgemeinheit nehmen wir $a,b ∈ ℕ$ an. Ist etwa $a < 0$, so ersetzt man am Ende $s$ durch $-s$.

  Sei $m$ die Anzahl der Rekursionsschritte des Euklidischen Algorithmus. Jeder Schritt verschiebt das rechte Argument von $ggT(⋅,⋅)$ nach links und berechnet ein neues rechtes Argument. Bezeichnen wir die Eingaben mit $z₀ := a$ und $z₁ := b$ so durchlaufen wir die Folge
  $
    ggT(z₀,z₁)
      limits(⇝)^("Schritt 1")
    ggT(z₁,z₂)
      limits(⇝)^("Schritt 2")
    …
      limits(⇝)^(#[Schritt $m$])
    ggT(z_m,0)
  $
  wobei jeweils gilt
  $z_(i+1) = z_(i-1) mod z_i = z_(i-1) - underbrace(⌊z_(i-1)/z_i⌋,q_i :=)⋅z_i$.\
  Wir können nun induktiv für jedes $i ∈ {0,…,m}$ Zahlen $s_i, t_i ∈ ℤ$ berechnen, sodass gilt $z_i = s_i a + t_i b$. Es gilt nämlich:
  $
    z₀ = a = underbrace(1,s₀)⋅a + underbrace(0,t₀)⋅b &quad
    z₁ = b = underbrace(0,s₁)⋅a + underbrace(1,t₁)⋅b\
    z_(i+1) = z_(i-1) - q_i⋅z_i
    &= s_(i-1)⋅a + t_(i-1)⋅b - q_i (s_i ⋅a + t_i⋅b)\
    &= underbrace((s_(i-1) - q_i⋅s_i),s_(i+1))⋅a + underbrace((t_(i-1) - q_i ⋅ t_i), t_(i+1))⋅b.
  $
  Die letzte Zahl der Folge ist $z_m = ggT(a,b)$. Damit sind $s := s_m$ und $t := t_m$ die gesuchten Zahlen.
]

#technik[Erweiterter Euklidischer Algorithmus][
  Der Beweis liefert ein Verfahren, um $s$ und $t$ zu berechnen. Mit Stift und Papier kann man eine Tabelle wie folgt ausfüllen. In Schritt $i$ berechnet man zunächst $q_i := ⌊z_(i-1) / z_i⌋$ und bestimmt dann
  $ „"Zeile" i + 1“ = „"Zeile" i - 1“ - q_i ⋅ „"Zeile" i“ quad #[(in Spalten $z,s$ und $t$).]  $
  Für $a = 99$ und $b = 78$ ergibt sich:
  #align(center, table(
    columns: 8,
    align: (right, right, center, right, left, right, left, left),
    column-gutter: (1em, 0.2em, 0.2em, 0.1em, 0.2em, 0.1em, 1.5em),
    [$i$], [$z_i$], [], [$s_i$], [], [$t_i$], [], [$q_i$],
    table.hline(),
    [$0$], [$99$], grau[$=$], [$1$], grau[$⋅ a$], [$+0$], grau[$⋅ b$], [],
    [$1$], [$78$], grau[$=$], [$0$], grau[$⋅ a$], [$+1$], grau[$⋅ b$], [$1 = ⌊99/78⌋$],
    [$2$], [$21$], grau[$=$], [$1$], grau[$⋅ a$], [$-1$], grau[$⋅ b$], [$3 = ⌊78/21⌋$],
    [$3$], [$15$], grau[$=$], [$-3$], grau[$⋅ a$], [$+4$], grau[$⋅ b$], [$1 = ⌊21/15⌋$],
    [$4$], [$6$], grau[$=$], [$4$], grau[$⋅ a$], [$-5$], grau[$⋅ b$], [$2 = ⌊15/6⌋$],
    [$5$], [$3$], grau[$=$], [$-11$], grau[$⋅ a$], [$+14$], grau[$⋅ b$], [$2 = ⌊6/3⌋$],
    [$6$], [$0$], [], [], [], [], [], [],
  ))
  Hier ist $m = 5$. Also gilt $ggT(99, 78) = z_5 = 3 = -11 ⋅ 99 + 14 ⋅ 78$.
]<erweiterterEuklid>

#skript[
  Jetzt können wir @inversModN beweisen.
]

#beweis[von @inversModN][
  / „$⇒$“: Gelte $a t ≡ 1 pmod(n)$. Dann gibt es ein $k ∈ ℤ$ mit $k n + t a = 1$. Jeder gemeinsame Teiler $d ∈ ℕ$ von $n$ und $a$ teilt die linke Seite, also auch $1$. Also gilt $d = 1$ und damit $ggT(n, a) = 1$.
  / „$⇐$“: Nach @bezout gibt es $s, t ∈ ℤ$ mit $s n + t a = 1$.
            Daraus folgt $ a t ≡ 1 pmod(n) qedhere $
]

#uebung[
  Bestimmen Sie ein Inverses zu $17$ modulo $60$.
]

#loesung[
  Gesucht ist eine Zahl $t$ mit $17t ≡ 1 med (mod 60)$.
  Der erweiterte Euklidische Algorithmus mit $a = 60$ und $b = 17$ liefert:
  #align(center, table(
    columns: 8,
    align: (right, right, center, right, left, right, left, right),
    column-gutter: (1em, 0.2em, 0.2em, 0.1em, 0.2em, 0.1em, 1.5em),
    [$i$], [$z_i$], [], [$s_i$], [], [$t_i$], [], [$q_i$],
    table.hline(),
    [$0$], [$60$], grau[$=$], [$1$], grau[$⋅ a$], [$+0$], grau[$⋅ b$], [],
    [$1$], [$17$], grau[$=$], [$0$], grau[$⋅ a$], [$+1$], grau[$⋅ b$], [$3$],
    [$2$], [$9$], grau[$=$], [$1$], grau[$⋅ a$], [$-3$], grau[$⋅ b$], [$1$],
    [$3$], [$8$], grau[$=$], [$-1$], grau[$⋅ a$], [$+4$], grau[$⋅ b$], [$1$],
    [$4$], [$1$], grau[$=$], [$2$], grau[$⋅ a$], [$-7$], grau[$⋅ b$], [$8$],
    [$5$], [$0$], [], [], [], [], [], [],
  ))
  Damit ist $t₄ = -7$ ein Inverses zu $17$. Probe: $17⋅(-7) = -119 ≡ 1 med (mod 60)$. Eine ebenso gute Lösung ist $-7 mod 60 = 53$.
]

=== Chinesischer Restsatz

#beispiel[Simultane Kongruenz][
  Das chinesisches Rechenbuch Sunzi Suanjing (Meister Suns Mathematisches Handbuch, 3. bis 5. Jahrhundert) fragt sinngemäß nach einer Zahl $x ∈ ℤ$ mit
  $ x ≡ 2 pmod(3), quad x ≡ 3 pmod(5), quad x ≡ 2 pmod(7). $
]<bspSimultan>

#skript[
  Wir arbeiten auf eine allgemeine Methode hin solche Aufgaben zu lösen.
]

#satz[Chinesischer Restsatz][
  Seien $n_1, n_2 ∈ ℕ⁺$ mit $ggT(n_1,n_2) = 1$ und $n := n_1 ⋅ n_2$. Dann gibt es zu allen $a_1, a_2 ∈ ℤ$ ein $a ∈ ℤ$, sodass für alle $x ∈ ℤ$ gilt:
  $ x ≡ a_1 pmod(n_1) ∧ x ≡ a_2 pmod(n_2) quad ⇔ quad x ≡ a pmod(n). $
]<chinesischerRestsatz>

#beweis[
  Nach @bezout gibt es $s, t ∈ ℤ$ mit
  $ s n_1 + t n_2 = 1 quad &#[und damit insbesondere:]\
    t n_2 ≡ 1 pmod(n_1) quad &"und" quad s n_1 ≡ 1 pmod(n_2)\
    t n_2 ≡ 0 pmod(n_2) quad &"und" quad s n_1 ≡ 0 pmod(n_1). $
    Intuitiv nutzen wir $t n₂$ um einen Wert modulo $n₁$ einzustellen ohne ihn modulo $n₂$ zu beeinflussen und wir nutzen $s n₁$ um ihn modulo $n₂$ einzustellen ohne ihn modulo $n₁$ zu beeinflussen. Formal setzen wir $a := a_2 s n_1 + a_1 t n_2$. Dann gilt
    $ a ≡ a_1 t n_2 ≡ a_1 pmod(n_1) quad "und" quad a ≡ a_2 s n_1 ≡ a_2 pmod(n_2). $
  / „$⇐$“: Gelte $x ≡ a pmod(n)$. Es gibt also $k ∈ ℤ$ mit $x = a + k n$. Somit:
            $ x = a + k n = a + k n₁ n₂ ≡ a ≡ a₁ med (mod n₁). $
            Analog folgt $x ≡ a₂ med (mod n₂)$.
  / „$⇒$“: Die linken Kongruenzen liefern $k₁,k₂ ∈ ℤ$ mit $x = a₁ + k₁ n₁$ sowie $x = a₂ + k₂ n₂$.
            Umstellen nach $a₁$ bzw. $a₂$ liefert:
            $
              a &= a_2 s n_1 + a_1 t n_2 = (x - k₂ n₂) s n_1 + (x - k₁ n₁) t n_2\
                &≡ x s n_1 + x t n_2 = x (s n₁ + t n₂) = x med (mod n). qedhere
            $
]

#bemerkung[Mehr als zwei Kongruenzen][
  Der chinesische Restsatz erlaubt es also, zwei Kongruenzen modulo teilerfremder Zahlen $n_1$ und $n_2$ zu einer Kongruenz modulo $n := n_1 n_2$ zusammenzufassen. Das kann man iterieren: Hat man $k$ Kongruenzen modulo $n₁,n₂,…,n_k$ gegeben, so kann man $k-1$ mal je zwei Kongruenzen zusammenfassen. Insgesamt ergibt sich eine Kongruenz modulo $n := n₁ n₂ … n_k$. Dazu müssen die Zahlen $n₁,…,n_k$ paarweise teilerfremd sein. Den Beweis lassen wir weg, wir begnügen uns mit der Lösung des Beispiel von Meister Sun.

]

#beispiel[Lösung von @bspSimultan][
  Gegeben sind Kongruenzen modulo $3$, $5$ und $7$. Die ersten beiden fassen wir zu einer Kongruenz modulo $15$ zusammen. Zusammen mit der letzten ergibt sich eine Kongruenz modulo $105$. Die Rechnungen lassen wir weg:
  $
    underbrace(x ≡ 2 pmod(3) ∧ x ≡ 3 pmod(5)) ∧ x ≡ 2 pmod(7) &#weil[$(n₁,n₂,a₁,a₂) = (3,5,2,3)$]\
    ⇔ underbrace(x ≡ 8 pmod(15) ∧ x ≡ 2 pmod(7))med &#weil[$(n₁,n₂,a₁,a₂) = (15,7,8,2)$]\
    ⇔ x ≡ 23 pmod(105)
  $
]

]

#if zeige(10) [
#kapitelstart(10)
#slidebreak()

= Algebraische Strukturen

#bemerkung(slides: "titel")[Rechnen mit Dingen, die keine Zahlen sind][
  In der Schule rechnet man vor allem mit reellen Zahlen. Man kann aber auch mit anderen Objekten rechnen. Manche Rechenregeln gelten weiterhin, andere gehen irgendwie „kaputt“. @abbRechenbeispiele zeigt einige einfache Beispiele.
]

#abbildung(slides: 1, caption: [Rechnen mit verschiedenen Objekten. Die Code-Beispiele sind in Python geschrieben. Dabei steht `int8` für ganze Zahlen, die in 8 Bit gespeichert werden (etwa `numpy.int8`), und `float` für Gleitkommazahlen mit 64 Bit.])[
  #show raw: set text(size: 0.85em)
  #table(
    columns: (auto, 1fr, auto),
    align: left + horizon,
    table.header[*Objekte*][*Beispiel*][*Auffällig*],
    table.hline(),
    [Vektoren], [$3 ⋅ (1, 2) + (5, -2) = (8, 4)$], [Zahl mal Vektor],
    [Funktionen \ $ℕ → ℕ$],
      [$f(n) = n²$, $g(n) = 2n$: \
       $f ∘ g = (n ↦ 4n²)$ \
       $g ∘ f = (n ↦ 2n²)$],
      [$f ∘ g ≠ g ∘ f$],
    [Strings],
      [`"Hello"+"World" == "HelloWorld"` \
       `4*"hi" == "hihihihi"`],
      [Zahl mal String; \ kein $-$ und kein $÷$],
    [$ℤ$], [$127 + 1 = 128$], [],
    [`int8`], [`127+1 == -128` \ `64*4 == 0`], [Überlauf; \ $a b = 0$ mit $a, b ≠ 0$],
    [$ℝ$], [$3 ⋅ 0.1 = 0.3$], [],
    [`float`],
      [`3*0.1 == 0.30000000000000004` \
       `(0.1+0.2)+0.3 != 0.1+(0.2+0.3)`],
      [Rundungsfehler; \ nicht assoziativ],
    [$ℂ$], [$i² = -1$, #h(0.5em) $e^(2π i) = 1$], [Quadrat negativ],
  )
]<abbRechenbeispiele>

#bemerkung(slides: "titel")[„Mathematische Industriestandards“][
  Ein Ziel im Folgenden wird es sein, diese und weitere Strukturen anhand der Rechenregeln zu klassifizieren, die wie gewohnt gelten. Die wichtigsten Begriffe dabei sind Gruppe, Ring und Körper.
  Sie können sich das wie einen mathematischen Industriestandard vorstellen: Hat ein Gerät einen USB-C-Anschluss, können Sie es problemlos laden. Ist eine Struktur ein Körper, so können Sie problemlos lineare Gleichungen lösen.
]
#skript[
  Ein wichtiges Beispiel ist die Modulorechnung, die wir noch leicht anders fassen müssen.
]

== Rechnen mit Restklassen
<sec:rechnenRestklassen>

#bemerkung[Sichtweisen auf die Modulorechnung][
  / Uhr.: Wir rechnen mit Zahlen in ${0,…,n-1}$. Verlässt man den Bereich in eine Richtung, kommt man von der anderen Seite wieder rein.
  / Spirale.: Wir rechnen mit Zahlen aus $ℤ$, aber Ergebnisse vergleichen wir mit $≡_n$ statt mit $=$.
  / Strahlen.: Wir rechnen mit den Restklassen $[0]$, $[1]$, $…$, $[n-1]$ anstatt mit einzelnen Vertretern. Dafür müssen wir aber noch definieren, was zum Beispiel $[1]+[3]$ bedeuten soll. Das kommt jetzt.
]

#abbildung(caption: [Drei Sichtweisen auf die Modulorechnung für $n = 12$. Die Uhr kennt nur die rot unterlegten Zahlen $0, …, 11$. Die Spirale enthält alle ganzen Zahlen, etwa $14 + 23 = 37$. Bei den Strahlen rechnet man mit ganzen Restklassen: $[2] + [11] = [1]$.])[
  #spiralbild(strahlen: (11, 2, 1), streifen: (0, 11))
]<abbSichtweisen>


#definition[Rechnen mit Restklassen][
  Seien $n ∈ ℕ⁺$ sowie $[x],[y] ∈ quot(ℤ,≡_n)$. Wir definieren:
  $ [x] + [y] := [x + y], quad -[x] := [-x], quad [x] - [y] := [x - y], quad [x] ⋅ [y] := [x ⋅ y]. $
]<restklassenOperationen>

#beobachtung[Die Operationen sind wohldefiniert][
  Wir schauen die Operation „$+$“ nochmal genauer an. Die Summe $K = K₁ + K₂$ zweier Restklassen $K₁,K₂ ∈ quot(ℤ,≡_n)$ wird wie folgt bestimmt:
  + Wähle einen Repräsentanten $x ∈ K₁$ beliebig.
  + Wähle einen Repräsentanten $y ∈ K₂$ beliebig.
  + Berechne $z := x+y$ in $ℤ$.
  + Bilde die Klasse $K := [z]$ bezüglich $≡_n$.
  Potentiell problematisch ist hier „wähle … beliebig“. Wenn das Ergebnis $K$ abhängig von der getroffenen Wahl verschieden ausfallen könnte, wäre „$+$“ nicht _wohldefiniert_#footnote[Das Wort ist uns in @endlicheMenge schon mal begegnet.]. Tatsächlich beeinflusst die Wahl aber nur das Zwischenergebnis $z$, nicht das Endergebnis $K$ (siehe @wohldefiniertEndlich).
]

#notation[$ℤ_n$][
  Die Menge $quot(ℤ, ≡_n)$ ausgestattet mit den Operationen aus @restklassenOperationen bezeichnet man mit $ℤ_n$.
]

#uebung[
  Beantworten Sie folgende Verständnisfragen.
  + Wie viele Elemente hat $ℤ_n$?
  + Seien $a,b,c ∈ ℤ_n$. Wie schreibt man auf, dass $a$ und $b$ sich zu $c$ summieren?
]

#loesung[
  + Genau $n$ Elemente, nämlich $[0]$, $[1]$, …, $[n-1]$.
  + $a+b = c$. Hierbei kommt „$+$“ aus @restklassenOperationen und „$=$“ ist die Gleichheit von Mengen.
]

== Übersicht Algebraische Strukturen

// Tabelle mit den Eigenschaften einer bzw. zweier Verknüpfungen. Jede Zeile ist
// (Name, Kürzel) oder (Name, Kürzel, Ergebnis); `none` erzeugt eine Trennlinie.
// Das Kürzel enthält 9 Zeichen ✓, ✗, – oder _ (leer); „|“ dient nur der Lesbarkeit.
#let strukturTabelle(spalte, also: none, ..zeilen) = {
  let senkrecht(t) = rotate(-90deg, reflow: true, t)
  let eigenschaften(invers) = ([assoziativ], [neutral], invers, [kommutativ]).map(senkrecht)
  let mitAlso = also != none
  let zellen = ()
  for z in zeilen.pos() {
    if z == none { zellen.push(table.hline(stroke: 0.4pt)); continue }
    zellen.push(z.at(0))
    for c in z.at(1).clusters().filter(c => c != "|") {
      zellen.push(if c == "_" [] else [#c])
    }
    if mitAlso { zellen.push(z.at(2)) }
  }
  table(
    columns: (auto,) + (1.5em,) * 9 + if mitAlso { (auto,) } else { () },
    align: (x, y) => (if x == 0 or x == 10 { left } else { center })
      + (if y <= 1 { bottom } else { horizon }),
    inset: (x: 4pt, y: 3pt),
    stroke: (x, y) => (left: if x in (1, 5, 9, 10) { 0.4pt } else { none }),
    table.header(
      table.cell(rowspan: 2, align: left + bottom, spalte),
      table.cell(colspan: 4)[$∘$ bzw. $+$],
      table.cell(colspan: 4)[$⋅$],
      table.cell(rowspan: 2, align: center + bottom, senkrecht[distributiv]),
      ..if mitAlso { (table.cell(rowspan: 2, align: left + bottom, also),) } else { () },
      ..eigenschaften([invers]),
      ..eigenschaften([invers ($a ≠ 0$)]),
    ),
    table.hline(stroke: 0.6pt),
    ..zellen
  )
}

#skript[
  Wir legen jetzt die Rechenregeln fest, nach denen wir Strukturen wie die aus @abbRechenbeispiele sortieren. Jede dieser Strukturen besteht aus einer Menge und einer oder zwei Verknüpfungen.
]

#definition[Verknüpfung][
  Sei $M$ eine Menge. Eine *Verknüpfung* auf $M$ ist eine Funktion $∘ : M × M → M$. Statt $∘(a, b)$ schreiben wir $a ∘ b$.
]<verknuepfung>

#beispiel[
  Die Addition ist eine Verknüpfung auf $ℕ$, auf $ℤ$ und auf $ℤ_n$. Die Subtraktion ist eine Verknüpfung auf $ℤ$, aber nicht auf $ℕ$, denn $2 - 3 ∉ ℕ$. Die Division ist keine Verknüpfung auf $ℤ$, denn $1 / 2 ∉ ℤ$, und $a / 0$ ist gar nicht definiert. Eine Verknüpfung führt also nie aus der Menge heraus. Man sagt auch: $M$ ist unter $∘$ _abgeschlossen_.
]

#definition[Assoziativ, kommutativ][
  Sei $∘$ eine Verknüpfung auf $M$. Sie heißt
  - *assoziativ*, wenn $(a ∘ b) ∘ c = a ∘ (b ∘ c)$ für alle $a, b, c ∈ M$ gilt,
  - *kommutativ*, wenn $a ∘ b = b ∘ a$ für alle $a, b ∈ M$ gilt.
]

#bemerkung[
  Ist $∘$ assoziativ, so hängt der Wert von $a_1 ∘ a_2 ∘ … ∘ a_k$ nicht davon ab, wie man Klammern setzt. Man lässt die Klammern deshalb weg. Die Reihenfolge der $a_i$ darf man aber nur dann ändern, wenn $∘$ auch kommutativ ist.
]

#definition[Neutrales Element][
  Sei $∘$ eine Verknüpfung auf $M$. Ein Element $e ∈ M$ heißt
  - *linksneutral*, wenn $e ∘ a = a$ für alle $a ∈ M$ gilt,
  - *rechtsneutral*, wenn $a ∘ e = a$ für alle $a ∈ M$ gilt,
  - *neutral*, wenn es links- und rechtsneutral ist.
]<neutralesElement>

#beispiel[
  - $0$ ist neutral bezüglich $+$ auf $ℤ$, und $1$ ist neutral bezüglich $⋅$ auf $ℤ$.
  - $∅$ ist neutral bezüglich $∪$ auf $2^U$, denn $∅ ∪ X = X = X ∪ ∅$ für alle $X ⊆ U$.
  - $id_A$ ist neutral bezüglich $∘$ auf $A^A$, denn $id_A ∘ f = f = f ∘ id_A$ für alle $f: A → A$.
  - $0$ ist rechtsneutral bezüglich $-$ auf $ℤ$, denn $a - 0 = a$. Aber $0$ ist nicht linksneutral, denn $0 - 1 ≠ 1$.
]

#satz[Eindeutigkeit des neutralen Elements][
  Sei $∘$ eine Verknüpfung auf $M$. Ist $e$ linksneutral und $e'$ rechtsneutral, so gilt $e = e'$. Insbesondere gibt es höchstens ein neutrales Element.
]<neutralEindeutig>

#beweis[
  Weil $e'$ rechtsneutral ist, gilt $e ∘ e' = e$. Weil $e$ linksneutral ist, gilt $e ∘ e' = e'$. Also ist $e = e'$. Sind $e$ und $e'$ beide neutral, so ist insbesondere $e$ linksneutral und $e'$ rechtsneutral, also $e = e'$.
]

#definition[Inverses Element][
  Sei $∘$ eine Verknüpfung auf $M$ mit neutralem Element $e$ und sei $a ∈ M$. Ein Element $b ∈ M$ heißt *invers* zu $a$, wenn $a ∘ b = e$ und $b ∘ a = e$ gilt. Gibt es ein solches $b$, so heißt $a$ *invertierbar*.
]<inversesElement>

#beispiel[
  - Bezüglich $+$ auf $ℤ$ ist $-a$ invers zu $a$.
  - Bezüglich $⋅$ auf $ℤ$ sind nur $1$ und $-1$ invertierbar. Bezüglich $⋅$ auf $ℚ$ ist jedes $a ≠ 0$ invertierbar, mit Inversem $1 / a$.
  - Bezüglich $⋅$ auf $ℤ_n$ ist $[a]$ genau dann invertierbar, wenn $"ggT"(n, a) = 1$ gilt (@inversModN).
  - Bezüglich $∘$ auf $A^A$ ist $f$ genau dann invertierbar, wenn $f$ bijektiv ist. Das Inverse ist dann die Umkehrfunktion $f^(-1)$ (@umkehrfunktion, @bijektion-durch-umkehrung). Wir schreiben $"Bij"(A)$ für die Menge der Bijektionen $A → A$.
]

#satz[Eindeutigkeit des Inversen][
  Sei $∘$ eine assoziative Verknüpfung auf $M$ mit neutralem Element $e$. Dann hat jedes $a ∈ M$ höchstens ein Inverses. Ist $a$ invertierbar, so bezeichnen wir sein Inverses mit $a^(-1)$.
]<inversEindeutig>

#beweis[
  Seien $b$ und $c$ invers zu $a$. Dann gilt
  $ b = b ∘ e = b ∘ (a ∘ c) = (b ∘ a) ∘ c = e ∘ c = c. qedhere $
]

#definition[Distributivität][
  Seien $+$ und $⋅$ Verknüpfungen auf $M$. Dabei bindet $⋅$ wie gewohnt stärker als $+$. Die Verknüpfung $⋅$ heißt *distributiv* über $+$, wenn für alle $a, b, c ∈ M$ gilt:
  $ a ⋅ (b + c) = a ⋅ b + a ⋅ c quad "und" quad (a + b) ⋅ c = a ⋅ c + b ⋅ c. $
  Ist $⋅$ kommutativ, so folgt die zweite Gleichung aus der ersten.
]<distributivitaet>

#definition[Algebraische Strukturen][
  Eine Menge $M$ mit einer Verknüpfung $∘$ heißt *Magma*, *Halbgruppe*, *Monoid*, *Gruppe* oder *abelsche Gruppe*, wenn $(M, ∘)$ die in der folgenden Tabelle angehakten Eigenschaften hat. Eine Menge $R$ mit zwei Verknüpfungen $+$ und $⋅$ heißt *Ring* oder *Körper*, wenn $(R, +, ⋅)$ die angehakten Eigenschaften hat.
  #align(center, strukturTabelle([*Struktur*],
    ([Magma], "____|____|_"),
    ([Halbgruppe], "✓___|____|_"),
    ([Monoid], "✓✓__|____|_"),
    ([Gruppe], "✓✓✓_|____|_"),
    ([abelsche Gruppe], "✓✓✓✓|____|_"),
    none,
    ([Ring], "✓✓✓✓|✓✓__|✓"),
    ([Körper], "✓✓✓✓|✓✓✓✓|✓"),
  ))
  Die Spalten bedeuten: Die Verknüpfung ist assoziativ; es gibt ein neutrales Element; jedes Element ist invertierbar; die Verknüpfung ist kommutativ; $⋅$ ist distributiv über $+$. Dabei bezeichnet $0$ das neutrale Element von $+$ und $1$ das neutrale Element von $⋅$. Bezüglich $⋅$ wird nur für $a ≠ 0$ ein Inverses verlangt. Bei einem Körper fordert man zusätzlich $0 ≠ 1$.
]<algStrukturen>

#bemerkung[
  - Ein Ring ist also eine abelsche Gruppe $(R, +)$ zusammen mit einem Monoid $(R, ⋅)$, die durch das Distributivgesetz verbunden sind.
  - Ist $⋅$ kommutativ, spricht man von einem *kommutativen Ring*. Ebenso spricht man von kommutativen Halbgruppen und Monoiden.
  - Viele Autoren verlangen von einem Ring kein neutrales Element bezüglich $⋅$. Bei uns hat jeder Ring eine $1$.
  - Es heißt _das_ Monoid. Abelsche Gruppen sind nach dem norwegischen Mathematiker Niels Henrik Abel benannt.
]

#abbildung(caption: [Beispiele für algebraische Strukturen. Ein Strich bedeutet, dass es kein neutrales Element gibt und die Frage nach Inversen deshalb keinen Sinn ergibt.])[
  #strukturTabelle([*Beispiel*], also: [*also*],
    ([$(2^U, ∪)$], "✓✓✗✓|____|_", [Monoid]),
    ([`float` mit `+`], "✗✓✗✓|____|_", [Magma]),
    ([$(ℤ, -)$], "✗✗–✗|____|_", [Magma]),
    ([$(ℕ, max)$], "✓✓✗✓|____|_", [Monoid]),
    ([$(ℕ, min)$], "✓✗–✓|____|_", [Halbgruppe]),
    ([$(ℕ ∪ {∞}, min)$], "✓✓✗✓|____|_", [Monoid]),
    ([$(ℤ, +)$], "✓✓✓✓|____|_", [abelsche Gruppe]),
    ([$(A^A, ∘)$], "✓✓✗✗|____|_", [Monoid]),
    ([$("Bij"(A), ∘)$], "✓✓✓✗|____|_", [Gruppe]),
    ([Strings mit `+`], "✓✓✗✗|____|_", [Monoid]),
    ([Zauberwürfel], "✓✓✓✗|____|_", [Gruppe]),
    none,
    ([$(ℕ, +, ⋅)$], "✓✓✗✓|✓✓✗✓|✓", [kein Ring]),
    ([$(ℤ, +, ⋅)$], "✓✓✓✓|✓✓✗✓|✓", [Ring]),
    ([$(ℤ_6, +, ⋅)$], "✓✓✓✓|✓✓✗✓|✓", [Ring]),
    ([`int8` mit `+`, `*`], "✓✓✓✓|✓✓✗✓|✓", [Ring]),
    ([$(ℤ_7, +, ⋅)$], "✓✓✓✓|✓✓✓✓|✓", [Körper]),
    ([$(ℝ, +, ⋅)$], "✓✓✓✓|✓✓✓✓|✓", [Körper]),
  )
]<abbStrukturBeispiele>

#bemerkung[Zu @abbStrukturBeispiele][
  - Bei $(2^U, ∪)$ sei $U ≠ ∅$. Aus $X ∪ Y = ∅$ folgt $X = Y = ∅$, also ist nur $∅$ invertierbar.
  - Bei `float` fehlt die Assoziativität (@abbRechenbeispiele). Inverse fehlen wegen Sonderwerten wie `inf` (unendlich): Für jedes endliche `x` ist `inf + x == inf`, und `inf + -inf` ergibt `nan` („not a number“).
  - Bei $(ℤ, -)$ ist $0$ nur rechtsneutral.
  - Ein neutrales Element $e$ bezüglich $min$ müsste $min(e, a) = a$ für alle $a ∈ ℕ$ erfüllen, also mindestens so groß sein wie jede natürliche Zahl. Ein solches Element gibt es erst, wenn man $∞$ hinzunimmt.
  - Die Kreuze bei $A^A$ gelten für $|A| ≥ 2$, das Kreuz bei der Kommutativität von $"Bij"(A)$ für $|A| ≥ 3$.
  - Bei Strings ist `+` die Verkettung, und das neutrale Element ist der leere String `""`. Die Menge aller Strings über einem Alphabet mit der Verkettung heißt *freies Monoid* über diesem Alphabet.
  - Beim Zauberwürfel sind die Elemente die Zugfolgen, wobei zwei Zugfolgen als gleich gelten, wenn sie dieselbe Wirkung haben. Die Verknüpfung ist das Hintereinanderausführen. Jede Zugfolge lässt sich rückgängig machen, aber die Reihenfolge spielt eine Rolle.
  - $(ℕ, +, ⋅)$ fehlen zum Ring nur die Inversen bezüglich $+$. Diese Lücke schließen die ganzen Zahlen.
  - In $ℤ_6$ ist $[2]$ wegen $"ggT"(6, 2) = 2$ nicht invertierbar (@inversModN), in $ℤ_7$ ist jedes $[a] ≠ [0]$ invertierbar. Allgemein ist $ℤ_n$ genau dann ein Körper, wenn $n$ eine Primzahl ist. Darauf kommen wir bei Ringen und Körpern zurück.
  - `int8` rechnet modulo $2^8 = 256$. Es ist also im Wesentlichen $ℤ_256$, nur mit den Repräsentanten $-128, …, 127$ statt $0, …, 255$.
]

#satz[Gleichungen in Gruppen][
  Sei $(G, ∘)$ eine Gruppe und seien $a, b ∈ G$. Dann hat die Gleichung $a ∘ x = b$ genau eine Lösung $x ∈ G$, nämlich $x = a^(-1) ∘ b$. Ebenso hat $x ∘ a = b$ genau eine Lösung, nämlich $x = b ∘ a^(-1)$.
]<gleichungGruppe>

#beweis[
  Sei $e$ das neutrale Element. Dann ist $x := a^(-1) ∘ b$ eine Lösung, denn
  $ a ∘ (a^(-1) ∘ b) = (a ∘ a^(-1)) ∘ b = e ∘ b = b. $
  Ist umgekehrt $x$ eine Lösung, so gilt
  $ x = e ∘ x = (a^(-1) ∘ a) ∘ x = a^(-1) ∘ (a ∘ x) = a^(-1) ∘ b. $
  Die Gleichung $x ∘ a = b$ behandelt man genauso.
]

#skript[
  Diesen Satz haben wir einmal bewiesen und können ihn nun in jeder Gruppe verwenden, ob in $(ℤ, +)$, in $("Bij"(A), ∘)$ oder beim Zauberwürfel.
]

#bemerkung[Verknüpfungstafeln][
  Ist $M$ endlich, so kann man eine Verknüpfung $∘$ als Tabelle angeben: In Zeile $a$ und Spalte $b$ steht $a ∘ b$. Ist $(M, ∘)$ eine Gruppe, so kommt nach @gleichungGruppe in jeder Zeile und in jeder Spalte jedes Element genau einmal vor, ähnlich wie beim Sudoku. @abbTafeln zeigt das für $(ℤ_6, +)$. Die Tafel von $(ℤ_6, ⋅)$ enthält dagegen Wiederholungen, also ist $(ℤ_6, ⋅)$ keine Gruppe.
]

#let tafel(op, f, hervor: ()) = table(
  columns: 7,
  align: center,
  inset: 4pt,
  stroke: (x, y) => (left: if x == 1 { 0.4pt }, top: if y == 1 { 0.4pt }),
  fill: (x, y) => if y > 0 and (y - 1) in hervor { luma(90%) },
  op, ..range(6).map(b => [#b]),
  ..range(6).map(a => ([#a],) + range(6).map(b => [#f(a, b)])).flatten(),
)

#abbildung(caption: [Die Verknüpfungstafeln von $(ℤ_6, +)$ und $(ℤ_6, ⋅)$. Wir schreiben kurz $k$ statt $[k]$. Rechts sind die Zeilen der invertierbaren Elemente $1$ und $5$ hervorgehoben.])[
  #grid(columns: 2, column-gutter: 3em,
    tafel([$+$], (a, b) => calc.rem(a + b, 6)),
    tafel([$⋅$], (a, b) => calc.rem(a * b, 6), hervor: (1, 5)),
  )
]<abbTafeln>

#satz[Invertierbare Elemente][
  Sei $(M, ∘)$ ein Monoid und sei $M^*$ die Menge der invertierbaren Elemente von $M$. Dann ist $(M^*, ∘)$ eine Gruppe. Für alle $a, b ∈ M^*$ gilt dabei $(a ∘ b)^(-1) = b^(-1) ∘ a^(-1)$.
]<invertierbareGruppe>

#beweis[
  Sei $e$ das neutrale Element von $M$.
  - _$∘$ ist eine Verknüpfung auf $M^*$._ Seien $a, b ∈ M^*$. Dann gilt
    $ (a ∘ b) ∘ (b^(-1) ∘ a^(-1)) = a ∘ (b ∘ b^(-1)) ∘ a^(-1) = a ∘ e ∘ a^(-1) = a ∘ a^(-1) = e $
    und ebenso $(b^(-1) ∘ a^(-1)) ∘ (a ∘ b) = e$. Also ist $a ∘ b$ invertierbar mit Inversem $b^(-1) ∘ a^(-1)$.
  - _Assoziativität._ Sie gilt in $M$, also erst recht in $M^*$.
  - _Neutrales Element._ Wegen $e ∘ e = e$ ist $e$ invertierbar, also $e ∈ M^*$.
  - _Inverse._ Ist $a ∈ M^*$, so ist $a$ invers zu $a^(-1)$. Also ist auch $a^(-1) ∈ M^*$.#qedhere
]

#beispiel[
  - In $(A^A, ∘)$ sind die invertierbaren Elemente genau die Bijektionen. Also ist $("Bij"(A), ∘)$ eine Gruppe. Sie heißt *symmetrische Gruppe* von $A$.
  - In $(ℤ_6, ⋅)$ sind genau $[1]$ und $[5]$ invertierbar. Also ist $({[1], [5]}, ⋅)$ eine Gruppe (siehe @abbTafeln).
]

#bemerkung[
  Die Formel $(a ∘ b)^(-1) = b^(-1) ∘ a^(-1)$ kennt man aus dem Alltag: Wer erst Socken und dann Schuhe anzieht, muss zuerst die Schuhe und dann die Socken ausziehen.
]

#bemerkung[Multiplikative und additive Schreibweise][
  Oft schreibt man $⋅$ statt $∘$ oder lässt das Zeichen ganz weg: $a b$ statt $a ⋅ b$. Das neutrale Element heißt dann $1$ und das Inverse $a^(-1)$. Für $k ∈ ℕ$ setzt man
  $ a^k := underbrace(a ⋅ a ⋅ … ⋅ a, k "Faktoren"), quad a^0 := 1, $
  und in Gruppen zusätzlich $a^(-k) := (a^(-1))^k$. Bei kommutativen Verknüpfungen verwendet man oft die additive Schreibweise: $a + b$, neutrales Element $0$, Inverses $-a$ und $k a := a + … + a$ statt $a^k$.
  Man kann zeigen, dass die Potenzgesetze $a^(m+n) = a^m a^n$ und $(a^m)^n = a^(m n)$ für alle $m, n ∈ ℕ$ gelten, in Gruppen sogar für alle $m, n ∈ ℤ$. Die Regel $(a b)^k = a^k b^k$ gilt dagegen im Allgemeinen nur, wenn die Verknüpfung kommutativ ist.
]

#definition[Direktes Produkt][
  Seien $∘_A$ eine Verknüpfung auf $A$ und $∘_B$ eine Verknüpfung auf $B$. Auf $A × B$ definieren wir die Verknüpfung $∘$ komponentenweise:
  $ (a, b) ∘ (a', b') := (a ∘_A a', b ∘_B b'). $
  Bei zwei Verknüpfungen $+$ und $⋅$ verfährt man mit beiden so, bei mehr als zwei Faktoren analog.
]<direktesProdukt>

#satz[
  Sind $A$ und $B$ beide Halbgruppen, Monoide, Gruppen, abelsche Gruppen oder Ringe, so ist auch $A × B$ eine solche Struktur.
]<produktStrukturen>

#beweis[
  Jede Eigenschaft überträgt sich komponentenweise. Zum Beispiel gilt für die Assoziativität
  $ ((a, b) ∘ (a', b')) ∘ (a'', b'') &= ((a ∘_A a') ∘_A a'', (b ∘_B b') ∘_B b'') \
    &= (a ∘_A (a' ∘_A a''), b ∘_B (b' ∘_B b'')) \
    &= (a, b) ∘ ((a', b') ∘ (a'', b'')). $
  Sind $e_A$ und $e_B$ neutral, so ist $(e_A, e_B)$ neutral. Ist $a^(-1)$ invers zu $a$ und $b^(-1)$ invers zu $b$, so ist $(a^(-1), b^(-1))$ invers zu $(a, b)$. Kommutativität und Distributivität rechnet man genauso nach.
]

#skript[
  Ein einziger Beweis erledigt hier fünf Arten von Strukturen auf einmal.
]

#beispiel[
  - $(ℝ, +) × (ℝ, +)$ ist die Ebene mit der Vektoraddition, zum Beispiel $(1, 2) + (5, -2) = (6, 0)$.
  - $(ℤ_2)^n = ℤ_2 × … × ℤ_2$ ist die Menge der Bitstrings der Länge $n$. Die Addition ist das bitweise XOR, zum Beispiel $(1, 0, 1, 0) + (0, 1, 1, 0) = (1, 1, 0, 0)$. Jedes Element ist zu sich selbst invers.
]

#bemerkung[Produkte von Körpern][
  Für Körper gilt @produktStrukturen nicht. Sind $K$ und $L$ Körper, so ist $K × L$ zwar ein Ring, aber kein Körper: Es gilt $(1, 0) ≠ (0, 0)$, aber $(1, 0)$ ist nicht invertierbar, denn $(1, 0) ⋅ (x, y) = (x, 0) ≠ (1, 1)$ für alle $(x, y)$. Der Grund ist, dass sich die Bedingung „jedes Element $≠ 0$ ist invertierbar“ nicht komponentenweise überträgt. Außerdem gilt $(1, 0) ⋅ (0, 1) = (0, 0)$. Solche Elemente heißen _Nullteiler_, dazu später mehr.
]

== Untergruppen und Nebenklassen

- [siehe Manfreds Notizen, Nr.17]
- Normalteiler weglassen.
- Unterstrukturen (Notation "≤" einführen?)
  - Übung: Positiv- und Negativbeispiele unterscheiden.
  - Bedeutung der Notation a + b⋅M für Mengen
  - Beispiel nℤ ≤ ℤ
  - $<a> := {a^z | z ∈ ℤ}$ ist die von a erzeugte zyklische Untergruppe. Sie hat Größe ord(a) := min {z ∈ ℕ⁺ | a^z = 1} (bzw. ∞, falls es kein solches z gibt)
- Definition Nebenklassen und Quotientengruppe für abelsche Gruppen.
  - Nebenklassen: a + U
  - 3 + 7⋅ℤ = 3 + {…,-14,-7,0,7,14} = {…,-11,-4,3,10,17,…}
  - Hauptbeispiel: $ℤ_n = ℤ/n ℤ$ ergibt die Modulorechnung!
- Bemerkung: Sowas gibt es auch in nicht-abelsch.
- Satz von Lagrange
  - $a^n = 1 ⇔ "ord"(a) | n$
  - $a^(|G|) = 1$

== Ringe und Körper

- [siehe Manfreds Notizen]
- Beispiele
  - Definition Nullteiler.
    - Beispiel: $ℤ_2 × ℤ_2$ und $ℤ_6$ ($2 ⋅ 3 = 0$).
  - Ring: (ℤ,+,⋅) (nicht ℕ)
  - $ℤ_n$ ist Ring.
  - Körper: ℚ, ℝ, ℂ
  - Körper: $ℤ_2$, also ${0,1}$ mit $1 + 1 = 0$
  - Ausblick: Matrizenring.
  - Ausblick: Polynomring. Definition der Menge der Polynome und Beispiel für eine Addition und Multiplikation.
- Definition Einheitengruppe $R^*$.
  - Beispiel: $ℤ^* = ({-1,1},⋅)$.
- Satz: $(ℤ_n)^*= {k + n ℤ | "ggT"(n,k) = 1}$
  - Korollar: $ℤ_p$ ist Körper genau dann, wenn $p$ prim ist.
  - Bemerkung: Inverse modulo $n$ berechnet man mit dem erweiterten Euklidischen Algorithmus.
- Satz (Kleiner Satz von Fermat). Für Primzahl p und a ∈ ℤ gilt a^p ≡ a mod p
  - Beweis mit dem Satz von Lagrange: „Element hoch Gruppenordnung ist 1“. Das liefert $a^(p-1) ≡ 1$ für $p ∤ a$. Der Fall $p | a$ ist separat (aber trivial).

== Morphismen
- Bemerkung: Den Graphisomorphismus kennen wir schon. Auch dort ist ein Isomorphismus eine Bijektion, welche die Struktur erhält.
- Homomorphismen, Isomorphismen
    - n ↦ 2n ist Monoid Homomorphismus auf ℕ
    - z ↦ -z auf ℤ ist Gruppenhomomorphismus, aber kein Ringhomomorphismus
    - ℤ → ℤₙ ist Ringhomomorphismus
    - $ℤ_N → ℤ_(n_1) × … × ℤ_(n_k)$ für paarweise teilerfremde $n_i$ und $N = n_1 ⋯ n_k$ ist Ringisomorphismus, das ist gerade der chinesische Restsatz.

== Exkurs: Das RSA-Kryptosystem

- [Manfred: VL 20]
- Initialisierung, Verschlüsseln, Entschlüsseln; kleines Zahlenbeispiel
- Korrektheit mit kleinem Fermat und chinesischem Restsatz
- Bemerkung: Warum ist das sicher? Faktorisieren gilt als schwer. Das ist eine Annahme, kein Satz.
]

#if zeige(11) [
#kapitelstart(11)
#slidebreak()
= Aussagenlogik

#skript[
  Junktoren, Wahrheitstafeln und die de-Morganschen Regeln kennen wir schon aus dem Kapitel „Aussagen und Beweise“. Dort war die Logik Werkzeug: eine Sprache, in der wir mathematische Aussagen präzise hinschreiben. Jetzt machen wir die Logik selbst zum Gegenstand: Formeln sind Objekte, über die wir Sätze beweisen.

  Das ist nicht nur Selbstzweck. Die Aussagenlogik ist die einfachste Beschreibungssprache, in der man Probleme so formulieren kann, dass ein Programm sie löst. SAT-Solver sind in der Praxis erstaunlich gut, und viele Probleme lassen sich als Erfüllbarkeitsproblem schreiben.
]

== Exkurs: Färbungen von Graphen

#definition("Färbung")[
  Sei $G = (V,E)$ ein Graph und $k ∈ ℕ$. Eine *$k$-Färbung* von $G$ ist eine Funktion $c: V → {1,…,k}$. Sie heißt *zulässig*, falls benachbarte Knoten verschiedene Farben haben, also
  $ ∀ {v,w} ∈ E: c(v) ≠ c(w). $
  $G$ heißt *$k$-färbbar*, falls eine zulässige $k$-Färbung existiert.
]

- Beispiele: Landkarten, Klausurtermine ohne Überschneidung, Registerzuweisung im Compiler, Frequenzvergabe im Mobilfunk.
- Beobachtung: $K_n$ braucht $n$ Farben. Ein Graph ist 1-färbbar genau dann, wenn er keine Kanten hat.

#definition("bipartit")[
  Ein Graph $G = (V,E)$ heißt *bipartit*, falls sich $V$ so in zwei disjunkte Mengen $A$ und $B$ mit $V = A ∪ B$ zerlegen lässt, dass jede Kante einen Knoten in $A$ und einen Knoten in $B$ hat, also
  $ E ⊆ {{a,b} | a ∈ A, b ∈ B}. $
]

/*
Das hier kam vom Relationskapitel wo es um bipartite Graphen mit fester Bipartition ging. Hier ist die Abgrenzung zu ungerichteten Graphen, die bipartit sind.
#bemerkung[Der zugrunde liegende ungerichtete Graph][
  Aus einem bipartiten Graphen $(A,B,E)$ mit fester Bipartition erhält man einen ungerichteten Graphen, indem man die Richtung vergisst. Sind $A$ und $B$ disjunkt, so leistet das
  $ (A ∪ B, {{a,b} | (a,b) ∈ E}). $
  Im Allgemeinen muss man die beiden Seiten erst auseinanderhalten und benutzt dafür die disjunkte Vereinigung aus @disjunkteVereinigung:
  $ (A union.dot B, {{(a,1),(b,2)} | (a,b) ∈ E}). $
  Der so entstehende Graph ist bipartit im Sinne der Definition oben.

  Die Rückrichtung ist dagegen nicht eindeutig. Dem ungerichteten Graphen zu @magbild sieht man nicht mehr an, dass „braun“ auf die rechte Seite gehört — an „braun“ liegt ja gar keine Kante. Ein bipartiter Graph lässt im Allgemeinen mehrere Bipartitionen zu; welche gemeint ist, gehört bei der Schreibweise $(A,B,E)$ zu den Daten und bei $(V,E)$ nicht.
]*/


#satz[
  Ein Graph ist genau dann bipartit, wenn er 2-färbbar ist.
]

- Beweis: Die beiden Farbklassen sind gerade die Mengen $A$ und $B$ der Bipartition.

#satz[
  Ein Graph ist genau dann bipartit, wenn er keinen Kreis ungerader Länge enthält.
]

- Beweis „⇒“: Entlang eines Kreises wechselt die Farbe bei jeder Kante; nach ungerade vielen Schritten ist man bei der anderen Farbe, also nicht am Ausgangsknoten.
- Beweis „⇐“: OE $G$ zusammenhängend (sonst komponentenweise). Wähle $v_0 ∈ V$ und färbe jeden Knoten nach der Parität seines Abstands zu $v_0$. Hätte eine Kante zwei gleichfarbige Enden, so erhielte man einen Kreis ungerader Länge.
- Bemerkung: 2-Färbbarkeit ist also leicht zu prüfen. Für $k ≥ 3$ ist die Frage nach $k$-Färbbarkeit dagegen schwer (NP-vollständig); genau deshalb ist sie ein gutes Beispiel für die Modellierung als SAT-Problem.

== Syntax

- Def: Atomare Formeln (Variablen), Junktoren, Klammern
- Def: Formel, rekursiv definiert
  - Bemerkung: Das ist dieselbe Art rekursiver Definition wie bei den Klammerausdrücken und den Binärbäumen.
- Def: Teilformel; Syntaxbaum einer Formel
  - Bemerkung: Der Syntaxbaum ist ein geordneter gewurzelter Baum.
- Abkürzende Schreibweisen: $and.big$, $or.big$, Klammern weglassen

== Semantik

- Def: Belegung; passende Belegung
- Def: Auswertung einer Formel unter einer Belegung (rekursiv über den Formelaufbau)
- Def: $𝒜 ⊨ F$, Modell
- Def: erfüllbar, unerfüllbar, allgemeingültig (Tautologie)
- Satz: $F$ allgemeingültig $⇔ ¬F$ unerfüllbar
- Wahrheitstafeln
- Def: Semantische Äquivalenz $F ≡ G$
  - Satz: $≡$ ist eine Äquivalenzrelation (Rückbezug auf das Kapitel über Relationen)
  - Satz: $F ≡ G ⇔ ⊨ (F ↔ G)$
- Bemerkung: Jetzt können wir die frühere Unterscheidung von $→$ und $⇒$ nachtragen: $⇒$ war informell „aus $A$ folgt $B$“; präzise gefasst ist das $⊨ (A → B)$.
- Satz: Rechenregeln (Idempotenz, Kommutativität, Assoziativität, Distributivität, de Morgan, Kontraposition, Doppelnegation)
  - Bemerkung: Die de-Morganschen Regeln haben wir früher benutzt; jetzt sind sie ein Satz über Formeln mit Beweis per Wahrheitstafel.
- Satz (Ersetzbarkeitstheorem): $F ≡ G$ $⇒$ $H(F) ≡ H(G)$ für jeden Kontext $H$
  - Beweis durch strukturelle Induktion über den Formelaufbau.
  - Bemerkung: Das ist der Satz, der das „Ersetzen von Teilformeln“ rechtfertigt, das wir vorher schon gemacht haben.

== Normalformen

- Def: Literal, KNF, DNF
- Satz: Zu jeder Formel gibt es äquivalente Formeln in KNF und in DNF
  - Beweis mit de Morgan, Distributivität und Ersetzbarkeitstheorem
- Bemerkung: KNF und DNF lassen sich aus der Wahrheitstafel ablesen
- Bemerkung: Die Umformung kann die Formel exponentiell größer machen

== Modellierung und Erfüllbarkeit

- Idee: Ein Problem in eine Formel übersetzen, sodass die Modelle der Formel genau den Lösungen entsprechen.
- Beispiel: $k$-Färbbarkeit eines Graphen
  - Variablen $x_(v,i)$ für „Knoten $v$ hat Farbe $i$“
  - Klauseln: jeder Knoten hat mindestens eine Farbe; benachbarte Knoten haben nicht dieselbe Farbe
  - Übung: Formulieren Sie zusätzlich „jeder Knoten hat höchstens eine Farbe“. Warum ist das für die Korrektheit nicht nötig?
- Beispiel: Ein kleines Logikrätsel (Ritter und Schurken nach Raymond Smullyan: Ritter sagen stets die Wahrheit, Schurken lügen stets).
  - Übung: 4 Damen auf dem $4 × 4$-Schachbrett
- Bemerkung: SAT-Solver in der Praxis; Bezug zur Einführung in die Informatik (Solver auf der Kommandozeile aufrufen)
- Ausblick: SAT ist NP-vollständig. Was das heißt, ist Inhalt einer späteren Vorlesung.

== Exkurs: 2-SAT

#skript[
  Erfüllbarkeit ist im Allgemeinen schwer. Beschränkt man sich auf Klauseln mit zwei Literalen, wird das Problem leicht — und der Grund dafür sind gerichtete Graphen.
]

- Def: 2-KNF, also KNF mit höchstens zwei Literalen pro Klausel
- Idee: Die Klausel $a ∨ b$ ist äquivalent zu $¬a → b$ und zu $¬b → a$.
- Def: Implikationsgraph
  - Knoten: alle Literale
  - Kanten: für jede Klausel $a ∨ b$ die gerichteten Kanten $¬a → b$ und $¬b → a$
- Satz: Eine 2-KNF ist unerfüllbar genau dann, wenn es eine Variable $x$ gibt, sodass im Implikationsgraphen $x$ von $¬x$ und $¬x$ von $x$ erreichbar ist.
  - Beweis „⇐“: Aus einer erfüllenden Belegung folgt, dass entlang gerichteter Kanten aus wahren Literalen wieder wahre Literale werden. Ein solcher Zyklus erzwingt dann $x$ und $¬x$ gleichzeitig.
  - Beweis „⇒“: nur Skizze (Belegung entlang der Erreichbarkeit konstruieren).
- Bemerkung: Erreichbarkeit in gerichteten Graphen kennen wir aus dem Kapitel über Relationen; die Bedingung besagt, dass $x$ und $¬x$ in derselben starken Zusammenhangskomponente liegen.
- Korollar: 2-Färbbarkeit lässt sich als 2-SAT-Problem schreiben und ist damit leicht entscheidbar. Das passt zum Satz über bipartite Graphen.
- Bemerkung: Für drei Literale pro Klausel (3-SAT) ist keine solche Methode bekannt; 3-SAT ist NP-vollständig.

- Bemerkung: Prädikatenlogik als formales System (Strukturen, Semantik, Normalformen) behandeln wir nicht. Wer Formeln mit $∀$ und $∃$ nur zum Aufschreiben mathematischer Aussagen braucht, hat das Nötige im Kapitel „Aussagen und Beweise“ gesehen.

== Kompaktheitssatz der Aussagenlogik

- Lemma von Kőnig: Jeder unendliche Baum mit endlichem Grad an jedem Knoten hat einen unendlichen Pfad
- Kompaktheitssatz

== Ausblick: Prädikatenlogik

- Begriff eines Modells, Universum usw.
- Manfreds Wunsch umsetzen, dass Studenten folgendes verstehen:
  - $∀x:∃y: x > y$ ist wahr auf ℤ und falsch auf ℕ.
  - $∀x:∃y: P(x,y)$ ist wahr auf $ℤ$ wenn $P$ als $>$ interpretiert wird.
  - $∀x:∃y: P(x,y) ∨ ¬ P(x,y)$ ist wahr in jeder Interpretation.
]

#if zeige(12) [
#kapitelstart(12)
#slidebreak()
= Graphentheorie

#skript[
  Zum Abschluss beweisen wir zwei klassische Sätze über Graphen. Beide stammen von Euler, und beide sind gute Beispiele dafür, wie man mit den Techniken dieser Vorlesung (Induktion, doppeltes Abzählen, Widerspruch) zu überraschenden Ergebnissen kommt.
]

== Spannbäume

- Falls nötig: Definition Teilgraph, vermutlich aber verzichtbar:
#definition[Teilgraph][
  Seien $G_1 = (V_1,E_1)$ und $G_2 = (V_2,E_2)$ Graphen. Wir schreiben $G_1 ⊆ G_2$ und nennen $G_1$ einen *Teilgraphen* von $G_2$, falls $V_1 ⊆ V_2$ und $E_1 ⊆ E_2$.

  Für $W ⊆ V$ heißt
  $ G[W] := (W, {e ∈ E | e ⊆ W}) $
  der von $W$ *induzierte Teilgraph*.
]

- Beispiel: Bild mit $G$, $G[W]$ und einem Teilgraphen, der nicht induziert ist.


- Def: Spannbaum
- Satz: Jeder zusammenhängende Graph hat einen Spannbaum
  - Beweis: Kanten aus Kreisen entfernen, solange es Kreise gibt.

== Eulerkreise

- Def: Eulerkreis, eulerscher Graph
- Motivation: Königsberger Brückenproblem
- Satz: Ein zusammenhängender Graph ist eulersch genau dann, wenn alle Knoten geraden Grad haben.
  - Beweisrichtung „⇒“ mit dem Handschlag-Argument (Betreten und Verlassen)
  - Beweisrichtung „⇐“ über einen längsten Weg, der keine Kante wiederholt (Extremalprinzip)
- Übung: Eulerpfad (Start und Ziel dürfen verschieden sein); genau 0 oder 2 Knoten ungeraden Grades
- Bemerkung (Ausblick): Der Hamiltonkreis (jeder Knoten genau einmal) sieht ähnlich aus, ist aber schwer (NP-vollständig). Ähnlich aussehende Probleme können sehr unterschiedlich schwer sein.

== Planare Graphen

- Def: Planarer / (seltener: plättbarer) Graph
- Def: Einbettung, ebener Graph
- Def: Facette
- Bemerkung: Einbettung in die Ebene und auf die Kugeloberfläche sind gleichwertig (ohne Beweis, mit Bild).
- Allgemeine Eulerformel: n - m + f = 1 + z (Manfred:22)
  - Beweis: Induktion über $m$ mit Fallunterscheidung, ob die Kante auf einem Kreis liegt.
- Korollar: Eulerformel für zusammenhängende Graphen: $n - m + f = 2$
- Maximale Kantenzahl planarer Graphen ist 3n-6 = O(n) für n ≥ 3
  - Beweis durch doppeltes Abzählen der Kantenseiten
  - Korollar: Es gibt einen Knoten von Grad ≤ 5
  - Korollar: Sechsfarbensatz (Induktion über $n$; Anknüpfung an die Färbungen aus dem Logikkapitel)
  - Bemerkung: Fünf-Farben-Satz und Vierfarbensatz
- Satz: Planar und bipartit mit $n ≥ 3$ $⇒ m ≤ 2n - 4$
- Korollar: K₅ nicht planar, K₃,₃ nicht planar.
- Eulerscher Polyeder Satz
  - Tabelle von Knoten, Kanten, Facettenzahl mit den platonischen Körpern und einem Fußball
  - Beispiel mit Ikosaeder durchrechnen: W20, Kanten sind 20⋅5 / 2, Knoten sind ...
- Satz: Kuratowski (subtil anders als Wagner), ohne Beweis
  - Animation: Petersen-Graph enthält eine Unterteilung von K₃,₃: https://de.wikipedia.org/wiki/Planarer_Graph#/media/Datei:Kuratowski.gif
- Bemerkung: Dieses Kapitel steht am Ende, damit klar ist, was bei Zeitmangel entfallen kann.
]
