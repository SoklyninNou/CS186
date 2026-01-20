#set math.equation(numbering: "(1)")
#set math.vec(delim: "[", align: right)
#set math.mat(delim: "[", column-gap: 1em)
#set page(
  paper: "us-letter",
  header: [
    #smallcaps[_CS 186_]
    #h(1fr)
    #link(<toc>)[Back to TOC]
    #h(1fr)
    _Soklynin Nou_
    #line(length: 100%)
  ],
  numbering: "1",
)
#set par(
  justify: true,
)
#set text(
  font: "Libertinus Serif",
  size: 11pt,
)
#set heading(numbering: "1.")
#set list(indent: 1.2em)
#set enum(indent: 1.2em)

#let topic(title, lecture, date) = {
  align(center, text(17pt)[
    #rect(width: 80%, inset: 20pt)[
      *#title* \
      #set text(size: 12pt)
      Lecture #lecture \
      #date/26
]
])
}

#let dis(dis, date) = {
  align(center, text(12pt)[
      *Discussion #dis* \
      #date/26
])
}

#include "cover.typ"
#pagebreak()

#include "contents.typ"
#pagebreak()

#topic("Introduction", "1", "1/20")
#include "lectures/lecture-1.typ"
#linebreak()

#topic("", "", "")
#include "lectures/lecture-2.typ"
#linebreak()

#topic("", "", "")
#include "lectures/lecture-3.typ"
#linebreak()

#topic("", "", "")
#include "lectures/lecture-4.typ"
#linebreak()

#topic("", "", "")
#include "lectures/lecture-5.typ"
#linebreak()

#topic("", "", "")
#include "lectures/lecture-6.typ"
#linebreak()

#topic("", "", "")
#include "lectures/lecture-7.typ"
#linebreak()

#topic("", "", "")
#include "lectures/lecture-8.typ"
#linebreak()

#topic("", "", "")
#include "lectures/lecture-9.typ"
#linebreak()

#topic("", "", "")
#include "lectures/lecture-10.typ"
#linebreak()

#topic("", "", "")
#include "lectures/lecture-11.typ"
#linebreak()

#topic("", "", "")
#include "lectures/lecture-12.typ"
#linebreak()

#topic("", "", "")
#include "lectures/lecture-13.typ"
#linebreak()

#topic("", "", "")
#include "lectures/lecture-14.typ"
#linebreak()

#topic("", "", "")
#include "lectures/lecture-15.typ"
#linebreak()

#topic("", "", "")
#include "lectures/lecture-16.typ"
#linebreak()

#topic("", "", "")
#include "lectures/lecture-17.typ"
#linebreak()

#topic("", "", "")
#include "lectures/lecture-18.typ"
#linebreak()

#topic("", "", "")
#include "lectures/lecture-19.typ"
#linebreak()

#topic("", "", "")
#include "lectures/lecture-20.typ"
#linebreak()

#topic("", "", "")
#include "lectures/lecture-21.typ"
#linebreak()

#topic("", "", "")
#include "lectures/lecture-22.typ"
#linebreak()

#topic("", "", "")
#include "lectures/lecture-23.typ"
#linebreak()

#topic("", "", "")
#include "lectures/lecture-24.typ"
#linebreak()

#topic("", "", "")
#include "lectures/lecture-25.typ"
#linebreak()




