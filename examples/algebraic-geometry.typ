#import "../lib.typ" as party
#import party: items, part-label, part-ref
#import "@preview/ctheorems:2.0.0": thm-rules, thm-themes

#let theorem = thm-themes.ams.theorem.with(base: none)
#let proof = thm-themes.ams.proof
#let tensor = sym.times.o
#let vee = sym.or

#set page(paper: "a4", margin: (x: 2.5cm, y: 2.5cm))
#set par(justify: true)
#set enum(numbering: "(a)")
#show link: set text(fill: rgb("#1d4ed8"))
#show: thm-rules
#show: party.ctheorems

Let $C$ be a smooth projective curve of genus $g$ over an algebraically closed field $k$, with canonical bundle $omega_C$ of degree $2g - 2$. The following theorem establishes the classical degree thresholds for a line bundle $cal(L) in "Pic"(C)$, culminating in the projectivity criterion @curve-bundles[@very-ample].

#theorem("Global generation and very ampleness on curves")[
  Let $cal(L)$ be a line bundle of degree $d = deg cal(L)$ on a smooth projective curve $C$ of genus $g$.
  #items[
    #part-label(<vanishing>)
    If $d >= 2g - 1$, then $H^1(C, cal(L)) = 0$ and $h^0(C, cal(L)) = d + 1 - g$.
  ][
    #part-label(<base-point-free>)
    If $d >= 2g$, then $cal(L)$ is globally generated (base-point-free), and its global sections define a morphism $phi_cal(L) : C -> PP(H^0(C, cal(L))^vee) tilde.equiv PP^(d - g)$ by #part-ref(<vanishing>).
  ][
    #part-label(<very-ample>)
    If $d >= 2g + 1$, then $cal(L)$ is very ample: the morphism $phi_cal(L)$ from #part-ref(<base-point-free>) is a closed immersion embedding $C$ as a smooth curve of degree $d$ in $PP^(d - g)$.
  ]
]<curve-bundles>

#proof[
  For @curve-bundles[local,@vanishing], Serre duality gives $h^1(C, cal(L)) = h^0(C, omega_C tensor cal(L)^vee)$. Since
  $ deg(omega_C tensor cal(L)^vee) = (2g - 2) - d < 0, $
  any global section of $omega_C tensor cal(L)^vee$ vanishes identically, so $H^1(C, cal(L)) = 0$. The Riemann–Roch theorem
  $ h^0(C, cal(L)) - h^1(C, cal(L)) = d + 1 - g $
  then immediately yields $h^0(C, cal(L)) = d + 1 - g$.

  For @curve-bundles[local,@base-point-free], fix any closed point $P in C$ and consider the short exact sequence
  $ 0 -> cal(L)(-P) -> cal(L) -> cal(L) tensor kappa(P) -> 0. $
  Because $deg cal(L)(-P) = d - 1 >= 2g - 1$, applying @curve-bundles[local,@vanishing] both to $cal(L)$ and to $cal(L)(-P)$ gives
  $ h^0(C, cal(L)(-P)) = (d - 1) + 1 - g = h^0(C, cal(L)) - 1. $
  The restriction map $H^0(C, cal(L)) -> cal(L) tensor kappa(P)$ is therefore nonzero (hence surjective) at every $P in C$, so $cal(L)$ is base-point-free and defines $phi_cal(L) : C -> PP^(d - g)$.

  For @curve-bundles[local,@very-ample], let $P, Q in C$ be closed points (allowing $P = Q$). Since $deg cal(L)(-P - Q) = d - 2 >= 2g - 1$, applying @curve-bundles[local,@vanishing] to $cal(L)(-P - Q)$ together with the dimension count from @curve-bundles[local,@base-point-free] gives
  $ h^0(C, cal(L)(-P - Q)) = (d - 2) + 1 - g = h^0(C, cal(L)(-P)) - 1 = h^0(C, cal(L)) - 2. $
  Global sections of $cal(L)$ therefore separate distinct points ($P != Q$) as well as tangent vectors ($P = Q$), so the morphism $phi_cal(L)$ from @curve-bundles[local,@base-point-free] is a closed immersion.
]

In particular, when $g >= 2$, the tricanonical bundle $omega_C^(tensor 3)$ has degree $6g - 6 >= 2g + 1$; by @curve-bundles[@very-ample] and @curve-bundles[@vanishing], it is base-point-free (@curve-bundles[@base-point-free]) and embeds $C$ canonically into $PP^(5g - 6)$.
