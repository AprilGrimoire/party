// Fletcher-inspired documentation style and function reference renderer for party.

#let colors = (
  "default": luma(230),
  "content": rgb("#a6ebe6"),
  "str": rgb("#d1ffe2"),
  "label": rgb("#d0e2ff"),
  "int": rgb("#ffcbc4"),
  "bool": rgb("#ffedc1"),
  "function": rgb("#f9dfff"),
  "selector": rgb("#e8daff"),
  "arguments": rgb("#f9dfff"),
  "none": rgb("#ffcbc4"),
  "auto": rgb("#ffcbc4"),
  "signature-func-name": rgb("#4b69c6"),
)

#let show-type(t) = {
  let c = colors.at(t, default: colors.at("default"))
  box(outset: 2pt, fill: c, radius: 2pt, raw(t, lang: none))
}

#let fn-label(fn-name) = label(fn-name + "()")
#let fn-param-label(fn-name, arg-name) = label(fn-name + "." + arg-name.trim("."))

// Link to a specific parameter of a function, like Fletcher's #param and #the-param.
#let param(func, arg, full: false) = {
  let func = if type(func) == content { func.text } else { str(func) }
  let arg = if type(arg) == content { arg.text } else { str(arg) }
  let clean-arg = arg.trim(".")
  let l1 = fn-param-label(func, clean-arg)
  let l2 = fn-label(func)
  if full {
    [the #link(l1, raw(clean-arg)) option of #link(l2, raw(func + "()"))]
  } else {
    link(l1, raw(clean-arg))
  }
}
#let the-param = param.with(full: true)

#let show-parameter-list(fn) = {
  set text(size: 0.88em)
  raw(lang: none, "")
  block(
    fill: luma(248),
    inset: (x: 10pt, y: 8pt),
    radius: 4pt,
    width: 100%,
    {
      set text(font: ("DejaVu Sans Mono", "Liberation Mono"), size: 0.92em)
      text(fn.name, fill: colors.at("signature-func-name"), weight: "bold")
      "("
      let inline = fn.args.len() <= 1
      if not inline { "\n  " }
      let rendered = fn.args.map(arg => {
        let clean = arg.name.trim(".")
        let linked-name = if arg.at("description", default: none) != none {
          link(fn-param-label(fn.name, clean), arg.name)
        } else {
          arg.name
        }
        if "types" in arg and arg.types.len() > 0 {
          linked-name + ": " + arg.types.map(show-type).join(" ")
        } else {
          linked-name
        }
      })
      rendered.join(if inline { ", " } else { ",\n  " })
      if not inline { ",\n" }
      ")"
      if "returns" in fn and fn.returns != none {
        " -> " + fn.returns.map(show-type).join(" ")
      }
    },
  )
}

#let show-parameter-block(fn-name, arg) = {
  let clean-name = arg.name.trim(".")
  let sep(it) = box(inset: (x: 5pt), text(0.8em, it))
  let type-pills = arg.at("types", default: ()).map(show-type).join(sep[or])
  let has-default = "default" in arg and arg.default != none
  block(
    inset: 10pt,
    breakable: false,
    {
      block(
        outset: 10pt,
        radius: 10pt,
        stroke: (top: 0.6pt + gray),
      )[
        #text(1em, {
          strong(raw(arg.name))
          if arg.at("types", default: ()).len() > 0 {
            h(1em)
            type-pills
          }
          if has-default {
            sep[default]
            show-type(arg.default)
          }
          h(1fr)
          text(gray, link(fn-label(fn-name), $arrow.tl$))
        })
        #fn-param-label(fn-name, clean-name)
      ]
      arg.description
    },
  )
}

#let show-function(fn, level: 2) = {
  block(breakable: false)[
    #text(1.15em)[
      #heading(raw(fn.name + "()"), level: level)
      #fn-label(fn.name)
    ]
    #fn.description
    #show-parameter-list(fn)
  ]
  for arg in fn.args {
    if arg.at("description", default: none) == none { continue }
    show-parameter-block(fn.name, arg)
  }
  v(2.2em, weak: true)
}
