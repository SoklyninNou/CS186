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

#topic("Introduction", "1", "1/21")
#include "lectures/lecture-1.typ"
#linebreak()

#topic("Joins and Composing Queries", "2", "1/26")
#include "lectures/lecture-2.typ"
#linebreak()

#topic("Intro to DBMS Internals", "3", "1/28")
#include "lectures/lecture-3.typ"
#linebreak()

#topic("Cost Models and Indexes", "4", "2/1")
#include "lectures/lecture-4.typ"
#linebreak()

#topic("Tree Indexes", "5", "2/04")
#include "lectures/lecture-5.typ"
#linebreak()

#topic("B+ Trees and Costs", "6", "2/09")
#include "lectures/lecture-6.typ"
#linebreak()

#topic("Spatial Indexes", "7", "2/11")
#include "lectures/lecture-7.typ"
#linebreak()

#topic("Buffer Management", "8", "2/18")
#include "lectures/lecture-8.typ"
#linebreak()

#topic("Sorting and Hashing", "9", "2/23")
#include "lectures/lecture-9.typ"
#linebreak()

#topic("Join Algorithms", "10", "2/25")
#include "lectures/lecture-10.typ"
#linebreak()

// #topic("", "11", "")
// #include "lectures/lecture-11.typ"
// #linebreak()

// #topic("", "12", "")
// #include "lectures/lecture-12.typ"
// #linebreak()

// #topic("", "13", "")
// #include "lectures/lecture-13.typ"
// #linebreak()

// #topic("", "14", "")
// #include "lectures/lecture-14.typ"
// #linebreak()

// #topic("", "15", "")
// #include "lectures/lecture-15.typ"
// #linebreak()

// #topic("", "16", "")
// #include "lectures/lecture-16.typ"
// #linebreak()

// #topic("", "17", "")
// #include "lectures/lecture-17.typ"
// #linebreak()

// #topic("", "18", "")
// #include "lectures/lecture-18.typ"
// #linebreak()

// #topic("", "19", "")
// #include "lectures/lecture-19.typ"
// #linebreak()

// #topic("", "20", "")
// #include "lectures/lecture-20.typ"
// #linebreak()

// #topic("", "21", "")
// #include "lectures/lecture-21.typ"
// #linebreak()

// #topic("", "22", "")
// #include "lectures/lecture-22.typ"
// #linebreak()

// #topic("", "23", "")
// #include "lectures/lecture-23.typ"
// #linebreak()

// #topic("", "24", "")
// #include "lectures/lecture-24.typ"
// #linebreak()

// #topic("", "25", "")
// #include "lectures/lecture-25.typ"
// #linebreak()




