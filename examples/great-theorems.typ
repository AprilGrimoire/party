#import "../lib.typ" as parts
#import "@preview/great-theorems:0.1.2": great-theorems-init, mathblock

#let lemma = mathblock(blocktitle: "Lemma", counter: counter("lemma"))
#show: great-theorems-init
#show: parts.great-theorems

#lemma[
  #parts.items(start: 3, numbering: "(i)")[
    There is a least positive integer.
  ][
    #parts.part-label(<uniqueness>)
    Any two least elements coincide.
  ]
]<least>

By @least[@uniqueness], the least positive integer is unique.
