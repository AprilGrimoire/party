#import "../lib.typ" as parts
#import parts: items, part-label
#import "@preview/ctheorems:2.0.0": thm-rules, thm-themes

#let solution = thm-themes.ams.proposition.with(supplement: "Solution", base: none)
#show: thm-rules
#show: parts.ctheorems
#set enum(numbering: "(A)")

Compare @first[@weakness] with @second[@weakness].

#solution[
  #items[
    #part-label(<resistance>)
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
    Store it in a dry place.
  ][
    #part-label(<resistance>)
    It tolerates sunlight.
  ]
  Compare this with part #parts.part-ref("weakness").
]<second>

The resistance claims are @first[@resistance] and @second[@resistance].
