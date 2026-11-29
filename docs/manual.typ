#import "../lib.typ" as party
#import party: items, list, part-label, part-ref, rules, ctheorems, great-theorems
#import "style.typ"
#import style: param, the-param, show-function
#import "@preview/ctheorems:2.0.0": thm-rules, thm-themes
#import "@preview/great-theorems:0.1.2": great-theorems-init, mathblock

#let solution = thm-themes.ams.proposition.with(supplement: "Solution", base: none)
#let theorem = thm-themes.ams.theorem.with(base: none)
#let lemma = mathblock(blocktitle: "Lemma", counter: counter("lemma"))

#show: thm-rules
#show: great-theorems-init
#show: party.ctheorems
#show: party.great-theorems

#set page(numbering: "1")
#set par(justify: true)
#show link: underline.with(stroke: 1pt + blue.lighten(70%))

// Show references to headings as the heading title with a link, like Fletcher.
#show ref: it => {
  if it.element != none and it.element.func() == heading {
    link(it.target, it.element.body)
  } else {
    it
  }
}

#show heading.where(level: 1): set text(18pt)
#show heading.where(level: 1): it => it + v(0.5em)

#let VERSION = toml("../typst.toml").package.version

#let scope = (
  party: party,
  parts: party,
  items: items,
  list: list,
  part-label: part-label,
  part-ref: part-ref,
  rules: rules,
  ctheorems: ctheorems,
  solution: solution,
  theorem: theorem,
  lemma: lemma,
  param: param,
  the-param: the-param,
)

// Automatically link inline raw function calls like `items()` to their reference section.
#show raw.where(block: false): it => {
  let m = it.text.match(regex("^(?:party\.)?([a-z-]+)\(\)$"))
  if m == none {
    it
  } else {
    let fn-name = m.captures.first()
    let l = style.fn-label(fn-name)
    context {
      if query(l).len() > 0 {
        link(l, it)
      } else {
        it
      }
    }
  }
}

#show raw.where(block: true): set text(8pt)

#let code-example(src, reset: true) = (
  {
    set text(0.88em)
    let code = src.text.replace(regex("(^|\n).*// hide\n|^[\s\S]*// setup\n"), "")
    box(
      width: 100%,
      fill: luma(248),
      inset: 8pt,
      radius: 4pt,
      raw(block: true, lang: src.lang, code),
    )
  },
  box(
    width: 100%,
    inset: (x: 6pt, y: 4pt),
    {
      if reset {
        state("thm-counters", (:)).update((:))
        counter("lemma").update(0)
      }
      eval(src.text, mode: "markup", scope: scope)
    },
  ),
)

#let code-example-row(src, reset: true) = {
  let (code, preview) = code-example(src, reset: reset)
  block(
    breakable: false,
    width: 100%,
    inset: (y: 4pt),
    grid(
      columns: (1.25fr, 1fr),
      gutter: 14pt,
      align: (top, horizon),
      code,
      preview,
    ),
  )
}

// ============================================================================
// Cover Page
// ============================================================================

#v(0.2fr)

#align(center)[
  #stack(
    spacing: 14pt,
    block(
      fill: luma(248),
      stroke: 0.6pt + luma(210),
      inset: (x: 16pt, y: 12pt),
      radius: 6pt,
      grid(
        columns: (auto, auto, auto),
        gutter: 12pt,
        align: horizon,
        raw(lang: "typ", "@first[@weakness]"),
        text(1.3em, fill: rgb("#4b69c6"))[$arrow.r.long$],
        box(
          fill: white,
          stroke: 0.6pt + blue.lighten(60%),
          inset: (x: 8pt, y: 5pt),
          radius: 4pt,
          underline(stroke: 1pt + blue.lighten(70%), [*Solution 1(B)*]),
        ),
      ),
    ),
    text(2.7em, `party`),
    [_(noun) a gathering of parts_],
  )

  #v(24pt)

  A #link("https://typst.app/")[Typst] package for declaring and referencing named parts of theorems\
  with `@theorem[@part]`.

  #emph[
    Scoped part keys,
    forward & local references,
    inherited & custom numbering,
    theorem-package adapters...
  ]

  #link("https://github.com/AprilGrimoire/party")[`github.com/AprilGrimoire/party`]

  *Version #VERSION*
]

#v(1fr)

#columns(2)[
  #outline(
    title: align(center, box(width: 100%)[Guide]),
    indent: 1em,
    target: selector(heading).before(<func-ref>, inclusive: false),
  )
  #colbreak()
  #outline(
    title: align(center, box(width: 100%)[Reference]),
    indent: 1em,
    target: selector(heading.where(level: 1)).or(heading.where(level: 2)).after(<func-ref>, inclusive: true),
  )
]

#v(1fr)

#pagebreak()

// ============================================================================
// Guide
// ============================================================================

= Usage examples

Import `party` and enable its show rule after your theorem package's rules:

#raw(
  block: true,
  lang: "typ",
  "#import \"@preview/party:" + VERSION + "\"\n#import party: items, part-label",
)

Two theorems or solutions can each declare a part with the same key (such as `<weakness>`). Writing `@first[@weakness]` links directly to the start of that item inside `<first>`, even before `<first>` has been declared.

#table(
  columns: (1.25fr, 1fr),
  align: (top, horizon),
  stroke: none,
  gutter: 14pt,
  inset: (x: 0pt, y: 6pt),

  ..code-example(```typ
  #set enum(numbering: "(A)")

  Compare @first[@weakness] with @second[@weakness].

  #solution[
    #items[
      The first solution tolerates heat.
    ][
      #part-label(<weakness>)
      It degrades in sunlight.
    ][
      Store it in an opaque container.
    ]
  ]<first>

  #solution[
    #items[
      #part-label(<weakness>)
      The second solution degrades in humid air.
    ][
      It tolerates sunlight.
    ]
  ]<second>
  ```),

  ..code-example(```typ
  #set enum(numbering: "(A)")

  #solution[
    #items[
      #part-label(<claim>)
      Every bounded sequence here converges.
    ][
      #part-label(<rate>)
      The error halves at each step; see #part-ref(<claim>).
    ]
  ]<conv>

  In the proof of @conv, step @conv[local,@rate]
  follows from @conv[@claim].
  ```),

  ..code-example(```typ
  #lemma[
    #items(start: 3, numbering: "(i)")[
      There is a least positive integer.
    ][
      #part-label(<unique>)
      Any two least elements coincide.
    ]
  ]<least>

  By @least[@unique], the least positive
  integer is unique.
  ```),
)

= Declaring parts

== Positional items

Use `items()` (or its alias `list()`) inside a registered theorem to create a numbered list of parts. Pass one positional content block `[...]` per item. Every item receives a marker according to the active numbering.

#code-example-row(```typ
#set enum(numbering: "(a)")
#theorem[
  #items[
    First statement of the theorem.
  ][
    #part-label(<main>)
    Second statement, named for citation.
  ]
]<pos-demo>

See @pos-demo[@main].
```)

An item is ordinary Typst content: it can contain multiple paragraphs, nested lists, equations, item-local `set` or `show` rules, markup escapes such as `\]`, or even a nested theorem.

#code-example-row(```typ
#solution[
  #items[
    #part-label(<notation>)
    #set text(fill: eastern)
    The closing token is written as \].
  ][
    The next item keeps the surrounding text color.
  ]
]<rich-item>

Token syntax is defined in @rich-item[@notation].
```)

In paged output, #the-param[items][end-par] controls the vertical spacing after the list when text continues inside the same theorem. By default (`end-par: true`), a normal paragraph gap separates the list from following text. Setting `end-par: false` uses the surrounding paragraph's line spacing (`par.leading`) instead:

#code-example-row(```typ
#solution[
  #items(end-par: false)[
    #part-label(<compact>)
    First step.
  ][
    Second step.
  ]
  Text continues immediately with line spacing.
]<compact-demo>
```)

== Scoped part keys

Only `part-label()` registers a part key. Pass it either a Typst label such as `<weakness>` or a string such as `"weakness"`. The key is private to the nearest enclosing theorem:

- *Multiple lists in one theorem* share the theorem's key scope.
- *Multiple keys on one item* act as aliases for the same item.
- *Nested theorems* create their own isolated scope so an inner theorem cannot accidentally capture an outer item, and vice versa.
- *Missing or duplicate keys* within the same theorem trigger a clear compile-time assertion error identifying both the key and the theorem label.

#code-example-row(```typ
#set enum(numbering: "(a)")
#solution[
  #items[
    #part-label(<outer-only>)
    #part-label("alias")
    Outer claim with two keys.

    #solution[
      #set enum(numbering: "(i)")
      #items[
        #part-label(<inner-key>)
        Inner sub-solution part.
      ]
    ]<nested-inner>
  ]
]<nested-outer>

Outer: @nested-outer[@outer-only] (or @nested-outer[@alias]). \
Inner: @nested-inner[@inner-key].
```)

Because `part-label()` stores keys in private metadata records, a standard Typst `<label>` placed inside an item keeps its normal document-wide behavior without interfering with `party`:

#code-example-row(```typ
#solution[
  #items[
    #part-label(<part-a>)
    See the embedded figure below.
    #figure([A diagram.], caption: [Target.])<native-fig>
  ]
]<with-fig>

Part reference: @with-fig[@part-a]. \
Figure reference: @native-fig.
```)

= Referencing parts

== Theorem-qualified references

Once a theorem is labeled (for example `<first>`), cite any of its named parts from anywhere in the document—including before the theorem appears—using `@theorem[@key]`:

```typ
Compare @first[@weakness] with @second[@weakness].
```

The entire rendered reference (such as *Solution 1(B)*) becomes a single hyperlink pointing to an invisible anchor at the start of the target item.

== Marker-only & local references

When writing a proof or discussion right after a theorem, repeating the theorem name on every part citation can be verbose. `party` provides two ways to print only the linked marker (such as *(B)*):

1. *From anywhere in the document:* Write `@theorem[local,@key]` (or `@theorem[local, @key]`) to link to `<key>` in `<theorem>` using only its printed marker.
2. *Inside the theorem itself:* Call `part-ref()` with a label or string key (`#part-ref(<key>)` or `#part-ref("key")`) to reference another part of the current enclosing theorem.

#code-example-row(```typ
#set enum(numbering: "(A)")
#theorem[
  #items[
    #part-label(<existence>)
    A stationary point exists.
  ][
    #part-label(<stability>)
    The point from #part-ref(<existence>) is stable.
  ]
]<stationary>

_Proof._ We prove @stationary[local,@existence] first
and deduce @stationary[local, @stability].
```)

== Unrecognized supplements

`party` only intercepts references of the form `@theorem[@key]` and `@theorem[local,@key]` on elements matched by the registered parent selector. Any other bracketed supplement on a registered theorem is appended directly after the ordinary theorem reference:

#code-example-row(```typ
#solution[
  #items[#part-label(<core>) Main claim.]
]<supp-demo>

- Part reference: @supp-demo[@core]
- Tight suffix: @supp-demo[(draft)]
- Spaced suffix: @supp-demo[ (draft)]
- Plain reference: @supp-demo
```)

= Numbering and formatting

== Inherited and custom numbering

By default, #the-param[items][numbering] is `none` and #the-param[items][start] is `auto`, which means each list inherits the surrounding `enum.numbering`, `enum.start`, and `enum.reversed` settings. With Typst's built-in defaults, markers are *1.*, *2.*, and so on.

You can override #param[items][numbering], #param[items][start], or both on any individual call to `items()` or `list()`. Every reference automatically uses the exact marker displayed by its item:

#code-example-row(```typ
#solution[
  #items(start: 0, numbering: "(1)")[
    #part-label(<base>)
    Base case at zero.
  ][
    #part-label(<step>)
    Induction step.
  ]
]<zero-based>

#solution[
  #set enum(reversed: true)
  #items(start: 3, numbering: "I.")[
    #part-label(<top>)
    Countdown start.
  ][
    #part-label(<next>)
    Next stage.
  ]
]<reversed-demo>

Zero-based: @zero-based[@base], @zero-based[@step]. \
Reversed: @reversed-demo[@top], @reversed-demo[@next].
```)

== Custom reference formatting

By default, `rules()` and `ctheorems()` format a parent reference and a part marker with `format-part`:

- If `marker` is a string starting with `"("` or `"["`, it is attached directly to the theorem reference: `[#parent#marker]` (for example, *Solution 1(B)*).
- Otherwise, a nonbreaking space separates them: `[#parent~#marker]` (for example, *Solution 1 2.*).

To customize how the parent reference and part marker are combined, pass a two-argument function `(parent, marker) => ...` to #the-param[rules][format]:

#code-example-row(```typ
#show: party.ctheorems.with(
  format: (parent, marker) => [#parent, part~#marker],
)
#set enum(numbering: "(A)")

#solution[
  #items[
    First observation.
  ][
    #part-label(<custom>)
    Second observation.
  ]
]<fmt-demo>

See @fmt-demo[@custom].
```)

= Theorem package integration

`party` has no external runtime dependencies and works with any theorem package whose environments produce referenceable elements.

== Using `ctheorems`

For `ctheorems` (`@preview/ctheorems:2.0.0`), install `party.ctheorems` immediately after `thm-rules`:

```typ
#import "@preview/party:0.1.0"
#import "@preview/ctheorems:2.0.0": thm-rules, thm-themes

#show: thm-rules
#show: party.ctheorems
```

== Using `great-theorems`

For `great-theorems` (`@preview/great-theorems:0.1.2`), install `party.great-theorems` (equivalent to `party.rules.with(figure.where(kind: "great-theorem-counted"))`) after `great-theorems-init`:

```typ
#import "@preview/party:0.1.0"
#import "@preview/great-theorems:0.1.2": great-theorems-init, mathblock

#show: great-theorems-init
#show: party.great-theorems
```

== Custom environments

To adapt any other theorem package or custom `figure` kind, pass a selector matching the referenceable theorem container to `rules()`:

```typ
#show: party.rules.with(figure.where(kind: "my-theorem"))
```

#pagebreak(weak: true)

// ============================================================================
// Reference
// ============================================================================

#align(center, text(2em)[*Reference*])
#v(1em)

= Main functions <func-ref>

#show-function((
  name: "items",
  description: [
    Lay out a numbered list of theorem parts in paged or HTML output and register invisible link anchors at the start of each item.

    Each positional argument must be a content block representing one part. Place `part-label()` inside an item's content block to give it a scoped key within the enclosing theorem.
  ],
  returns: ("content",),
  args: (
    (
      name: "..args",
      types: ("content",),
      description: [
        Positional content blocks, one per numbered part. Named arguments other than #param[items][numbering], #param[items][start], and #param[items][end-par] are not permitted.
      ],
    ),
    (
      name: "numbering",
      types: ("none", "auto", "str", "function"),
      default: "none",
      description: [
        How to number the parts in this list. When set to `none` or `auto`, inherits the surrounding `enum.numbering`. Accepts any Typst numbering pattern string (such as `"(A)"`, `"(i)"`, or `"(1)"`) or a unary function from the item's integer index to content or string.
      ],
    ),
    (
      name: "start",
      types: ("auto", "int"),
      default: "auto",
      description: [
        The starting number for the first item in the list. Must be a nonnegative integer (`>= 0`). When `auto`, inherits `enum.start` (or defaults to `1` in ascending lists and the number of items in `enum.reversed` lists). For `start: 0`, use a numbering pattern or function that formats zero, such as `"(1)"` or `"1."`.
      ],
    ),
    (
      name: "end-par",
      types: ("bool",),
      default: "true",
      description: [
        Whether to keep the standard paragraph gap after the list in paged output. When `false`, inserts `#v(par.leading, weak: true)` so that text immediately following the list uses the surrounding paragraph's line spacing.
      ],
    ),
  ),
))

#show-function((
  name: "list",
  description: [
    Alias for `items()`. Accepts the same positional content blocks and named options (#param[items][numbering], #param[items][start], and #param[items][end-par]).
  ],
  returns: ("content",),
  args: (
    (name: "..args", types: ("content",)),
    (name: "numbering", types: ("none", "auto", "str", "function")),
    (name: "start", types: ("auto", "int")),
    (name: "end-par", types: ("bool",)),
  ),
))

#show-function((
  name: "part-label",
  description: [
    Assign a scoped key to the current item within its nearest enclosing registered theorem.

    Multiple calls to `part-label()` inside the same item register aliases for that item. Calling `part-label()` with the same key in two different items of the same theorem causes references to that key to fail with an ambiguity error.
  ],
  returns: ("content",),
  args: (
    (
      name: "key",
      types: ("label", "str"),
      description: [
        The part key to register, such as `<weakness>` or `"weakness"`. Normalized internally to a label value and stored in private metadata so ordinary Typst labels in the document are unaffected.
      ],
    ),
  ),
))

#show-function((
  name: "part-ref",
  description: [
    Link to a named part of the current enclosing theorem, displaying only that part's printed marker (for example, *(B)*).

    Must be called inside an element matched by the parent selector registered with `rules()` or `ctheorems()`. To print a marker-only link from _outside_ the theorem, write `@theorem[local,@key]` instead.
  ],
  returns: ("content",),
  args: (
    (
      name: "key",
      types: ("label", "str"),
      description: [
        The scoped key of the target part within the current enclosing theorem, such as `<weakness>` or `"weakness"`.
      ],
    ),
  ),
))

#show-function((
  name: "rules",
  description: [
    Install show rules enabling `@parent[@key]` and `@parent[local,@key]` references for all theorem elements matching #param[rules][parents].

    Apply with `#show: party.rules.with(parent-selector)` after your theorem package's own show rules.
  ],
  returns: ("content",),
  args: (
    (
      name: "parents",
      types: ("selector", "function", "label"),
      description: [
        A selector matching the referenceable theorem elements that wrap theorem bodies and receive trailing labels, such as `figure.where(kind: "thm-env")` for `ctheorems` or `figure.where(kind: "great-theorem-counted")` for `great-theorems`.
      ],
    ),
    (
      name: "body",
      types: ("content",),
      description: [
        The document content to transform when applied via a `#show:` rule.
      ],
    ),
    (
      name: "format",
      types: ("function",),
      default: "format-part",
      description: [
        A function `(parent, marker) => content` controlling how a theorem reference and a part marker are formatted together in `@parent[@key]`. By default, string markers starting with `"("` or `"["` are attached directly (`[#parent#marker]`), and all other markers are separated by a nonbreaking space (`[#parent~#marker]`).
      ],
    ),
  ),
))

#show-function((
  name: "ctheorems",
  description: [
    Preconfigured show-rule adapter for `@preview/ctheorems`, equivalent to `rules.with(figure.where(kind: "thm-env"))`. Install after `#show: thm-rules`.
  ],
  returns: ("content",),
  args: (
    (
      name: "body",
      types: ("content",),
      description: [
        The document content to transform when applied via `#show: party.ctheorems`.
      ],
    ),
    (
      name: "format",
      types: ("function",),
      default: "format-part",
      description: [
        Custom reference formatter `(parent, marker) => content`, forwarded to #the-param[rules][format].
      ],
    ),
  ),
))

#show-function((
  name: "great-theorems",
  description: [
    Preconfigured show-rule adapter for `@preview/great-theorems`, equivalent to `rules.with(figure.where(kind: "great-theorem-counted"))`. Install after `#show: great-theorems-init`.
  ],
  returns: ("content",),
  args: (
    (
      name: "body",
      types: ("content",),
      description: [
        The document content to transform when applied via `#show: party.great-theorems`.
      ],
    ),
    (
      name: "format",
      types: ("function",),
      default: "format-part",
      description: [
        Custom reference formatter `(parent, marker) => content`, forwarded to #the-param[rules][format].
      ],
    ),
  ),
))
