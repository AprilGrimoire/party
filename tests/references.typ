#import "@local/party:0.1.0" as parts
#import "@preview/ctheorems:2.0.0": thm-rules, thm-themes

#let solution = thm-themes.ams.proposition.with(supplement: "Solution", base: none)
#show: thm-rules
#show: parts.ctheorems.with(format: (parent, marker) => [
  #metadata(marker)<test-marker>#parent#marker
])
#let failure = sys.inputs.at("failure", default: none)

#context {
  let height(..options) = measure([
    #set par(leading: 6pt, spacing: 20pt)
    #parts.items(..options)[One.][Two.]
    Continued.
  ]).height
  assert.eq(height(), height(end-par: true))
  assert.eq(height() - height(end-par: false), 14pt)
}

// Inspect the numbering passed to the displayed list as well as to its references.
#let check-list(markers, body) = {
  show enum: e => {
    let step = if e.reversed { -1 } else { 1 }
    let displayed = range(e.children.len()).map(i => {
      numbering(e.numbering, calc.max(0, e.start + step * i))
    })
    assert.eq(displayed, markers)
    e
  }
  body
}

// Inspect the marker and the destination of each rendered reference.
#let check(name, marker, body, marker-only: false) = {
  show <test-marker>: m => {
    assert.eq(m.value, marker)
    [#metadata(name)<test-checked-marker>]
  }
  show link: it => {
    if marker-only { assert.eq(it.body, text(marker)) }
    [#metadata((name: name, dest: it.dest))<test-link>]
    it
  }
  body
}

#check("forward", "2.")[@first[@weakness]].
#check("bracket-forward", "(6)")[@brackets[@freshkey]].
#check("marker-only-forward", "(6)", marker-only: true)[@brackets[local,@freshkey]].
#check("whole", none)[@first]. Also @sample[p. 7].

// Record what the theorem and figure formatters actually render.
#[
  #show regex("Solution|Figure|hello|local,|1"): it => [#metadata(it.text)<attachment-token>#it]
  #show strong: it => [#metadata("strong")<attachment-token>#it]
  @first[hello]. @first[local, *hello*]. @first[]. @first[(see @literal)]. @literal[hello].
]
#context {
  assert.eq(query(<attachment-token>).map(it => it.value), (
    "Solution", "1", "hello",
    "Solution", "1", "local,", "strong", "hello",
    "Solution", "1",
    "Solution", "1", "Figure", "1",
    "hello", "1",
  ))
  assert.eq(measure([@first[hello]]), measure([@first#text("hello")]))
  assert.eq(measure([@first[ hello]]), measure([@first hello]))
}

#solution[
  #parts.list(
    [
      #parts.part-label("resistance")
      + Ordinary material.
      + More ordinary material.

      #solution[
        #set enum(numbering: "(a)")
        #show: check-list.with(("(a)",))
        #parts.items(numbering: none)[
          #parts.part-label(<weakness>) Only the inner solution has this weakness.
        ]
        See #check("inner-local", none)[#parts.part-ref("weakness")].
      ]<inner>
    ],
    [
      #parts.part-label(<weakness>)#parts.part-label("alias") The weakness of the first solution.
      #figure([An ordinary figure.], caption: [A native reference target.])<literal>
      #metadata(("party:key", <literal>))
    ],
  )
  See #check("first-local", none)[#parts.part-ref(<weakness>)].
  #if failure == "local-literal" [#parts.part-ref("literal")]
]<first>

#solution[
  #set enum(numbering: "(A)")
  #show: check-list.with(("(ii)", "(iii)", "(iv)"))
  #parts.list(
    numbering: "(i)", start: 2,
    [#parts.part-label(<weakness>) The weakness of the second solution.],
    [
      #parts.part-label(<middle>) This item contains a native label with another part's name.
      #figure([An independent figure.], caption: [A colliding label.])<weakness>
    ],
    [#parts.part-label("resistance") The resistance of the second solution.],
  )
  See #check("marker-only-named-parent", "2.", marker-only: true)[@first[local, @weakness]].
]<second>

#solution[
  #show: check-list.with(("0.", "1."))
  #parts.list(numbering: none, start: 0)[
    #parts.part-label(<base>) Base case.
  ][
    #parts.part-label(<step>) Induction step.
  ]
]<induction>

#solution[
  #set enum(start: 4, reversed: true)
  #check-list(("4.", "3."), parts.items(numbering: auto)[
    #parts.part-label(<four>) Four.
  ][
    #parts.part-label(<three>) Three.
  ])
  #check-list(("8.", "7."), parts.list(start: 8)[
    #parts.part-label(<eight>) Eight.
  ][
    #parts.part-label(<seven>) Seven.
  ])
]<descending>

#solution[
  #let literal-text = regex("before|after|\\[|\\]")
  #let record-text(node) = [#metadata(node.text)<test-literal-text>#node]
  #parts.items(start: 3, numbering: "(1)")[
    An unnamed opening item.
  ][
    #parts.part-label(<weakness>)
    #show literal-text: record-text
    before #text("]") after.
  ][
    An unnamed middle item after the closing bracket.
  ][
    #parts.part-label(<freshkey>)#parts.part-label(<freshkey>)
    #show literal-text: record-text
    before #text("[") after.
  ]
  See #check("bracket-local", none)[#parts.part-ref(<freshkey>)].
]<brackets>

The ordinary figure references @literal and @weakness still resolve.
#check("first-resistance", "1.")[@first[@resistance]].
#check("inner-weakness", "(a)")[@inner[@weakness]].
#check("first-weakness", "2.")[@first[@weakness]].
#check("first-alias", "2.")[@first[@alias]].
#check("second-weakness", "(ii)")[@second[@weakness]].
#check("second-middle", "(iii)")[@second[@middle]].
#check("second-resistance", "(iv)")[@second[@resistance]].
#check("zero", "0.")[@induction[@base]] and #check("one", "1.")[@induction[@step]].
#check("four", "4.")[@descending[@four]] and #check("three", "3.")[@descending[@three]].
#check("eight", "8.")[@descending[@eight]] and #check("seven", "7.")[@descending[@seven]].
#check("bracket-weakness", "(4)")[@brackets[@weakness]].
#check("bracket-freshkey", "(6)")[@brackets[@freshkey]].
#bibliography(bytes("sample:\n  type: Book\n  title: Reference Test"))

#context {
  let links = query(<test-link>).map(it => (it.value.name, it.value.dest))
  let targets = links.to-dict()
  assert.eq(links.len(), targets.len(), message: "Each reference should render one link.")
  let markers = query(<test-checked-marker>).map(it => it.value)
  assert.eq(markers, ("forward", "bracket-forward", "first-resistance", "inner-weakness",
    "first-weakness", "first-alias", "second-weakness", "second-middle", "second-resistance",
    "zero", "one", "four", "three", "eight", "seven", "bracket-weakness", "bracket-freshkey"))
  assert.eq(targets.forward, targets.first-weakness)
  assert.eq(targets.first-local, targets.first-weakness)
  assert.eq(targets.first-alias, targets.first-weakness)
  assert.eq(targets.inner-local, targets.inner-weakness)
  assert.eq(targets.bracket-local, targets.bracket-freshkey)
  assert.eq(targets.bracket-forward, targets.bracket-freshkey)
  assert.eq(targets.marker-only-forward, targets.bracket-freshkey)
  assert.eq(targets.marker-only-named-parent, targets.first-weakness)
  let positions = ("whole", "first-resistance", "inner-weakness", "first-weakness",
    "second-weakness", "second-middle", "second-resistance", "zero", "one",
    "four", "three", "eight", "seven", "bracket-weakness", "bracket-freshkey")
    .map(name => targets.at(name).position())
  for (a, b) in positions.zip(positions.slice(1)) {
    assert(a.page < b.page or (a.page == b.page and a.y < b.y), message: "Wrong part destination.")
  }
  assert.eq(query(<literal>).map(it => it.func()), (figure,))
  assert.eq(query(<weakness>).map(it => it.func()), (figure,))
  assert.eq(query(<resistance>), ())
  assert.eq(query(<freshkey>), ())
  let literal-text = query(<test-literal-text>).map(m => m.value)
  assert.eq(literal-text, ("before", "]", "after", "before", "[", "after"))
}

// Errors must identify the key and the parent that was searched.
#if failure == "missing" [@inner[@resistance]]
#if failure == "marker-only-missing" [@inner[local,@resistance]]
#if failure == "literal" [@first[@literal]]
#if failure == "duplicate" [
  #solution[
    #parts.list([#parts.part-label(<key>) One.])
    #parts.items[#parts.part-label("key") Two.]
  ]<duplicate>
  @duplicate[@key]
]
#if failure == "outside" [#parts.part-ref(<weakness>)]
#if failure == "negative-start" [#parts.list(start: -1)[Invalid.]]
#if failure == "named-item" [#parts.list(key: [Old named shorthand.])]
#if failure == "dict-item" [#parts.items((key: <key>, body: [Old dictionary entry.]))]
#if failure == "item-wrapper" [#parts.item(<key>)[Old wrapper.]]
#if failure == "duplicate-marker" [
  #solution[
    #parts.items[#parts.part-label(<key>) One.][#parts.part-label(<key>) Two.]
  ]<twice>
  @twice[@key]
]
