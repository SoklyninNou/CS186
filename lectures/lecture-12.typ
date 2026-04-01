= Query Parsing & Optimization
A *Query Optimizer* is a component of a database system that transforms a high-level query (like SQL) into an efficient execution plan. It analyzes the query, considers various execution strategies, and selects the one that minimizes resource usage and execution time. The optimizer consists of several key components:
1. *Generate* all possible execution plans for a given query.
2. *Estimate* the cost of each plan based on factors like I/O, CPU usage, and memory consumption.
The optimizer then passes the best plan to the query executor, which uses the iterator interface to execute the query and produce results.

== Query Optimizer
The *Query Parser* is responsible for checking the correctness and generating a parse tree. The *Query Rewriter* transforms the parse tree into a more efficient form for execution. The *Plan Generator* creates a search space of possible execution plans, while the *Cost Estimator* evaluates the cost of each plan. Finally, the *Plan Selector* chooses the optimal plan based on the cost estimates.

== Plan Space
The *Plan Space* refers to the set of all possible execution plans that can be generated for a given query. To manipulate the plan space, we can use relational algebra equivalences, which allow us to transform one plan into another without changing the semantics of the query. Some common equivalences include:
- *Selection:*
  - Cascade: $sigma_(c_1 and dots and c_n)(R) = sigma_(c_1)(sigma_(c_2)(dots sigma_(c_n)(R) dots))$
  - Commutativity: $sigma_(c_1)(sigma_(c_2)(R)) = sigma_(c_2)(sigma_(c_1)(R))$
- *Projection:*
  - Cascade: $pi_(a_1, dots, a_n)(R) = pi_(a_1)(pi_(a_2)(dots pi_(a_n)(R) dots))$
- *Cartesian Product:*
  - Associativity: $R times (S times T) = (R times S) times T$
  - Commutativity: $R times S = S times R$

For Joins, we can think of them as associative and commutative operations, but we need to be careful for when join turns into a Cartesian product. For example, $R join S = S join R$ is not always true if the join condition is not symmetric:
#align(center)[
  #image("/assets/image-21.png", width: 75%)
]
#linebreak()
#align(center)[
  #image("/assets/image-22.png", width: 75%)
]
=== Plan Space Heuristics
To efficiently search the plan space, we can use heuristics to prune the search space. Some common heuristics include:
- *Selection cascade and pushdown:* Apply selections as soon as you have the relevant columns.
- *Projection cascade and pushdown:* Keep only the columns you need to evaluate downstream operators.
- *Avoid Cartesian products:* Do theta-joins rather than cross-products, only do cross-products when necessary.

*Example:*\
Sailors (sid: integer, sname: text, rating: integer, age: real)
  - Each tuple is 50 bytes long, 80 tuples per page, 500 pages.
  - Assume there are 10 different ratings (each equally likely)
  - Assume we have B = 5 pages to use for joins
Reserves (sid: integer, bid: integer, day: date, rname: text)
  - Each tuple is 40 bytes long, 100 tuples per page, 1000 pages.
  - Assume there are 100 boats (each equally likely)
Given the query:
`
    SELECT S.sname
    FROM Reserves R, Sailors S
    WHERE R.sid=S.sid
    AND R.bid=100
    AND S.rating>5
`
This simple query could produce a large plan space:
#grid(columns: 2)[
- Basic page nested loops (500,500)
- Selection pushdown on left (250,500)
- More selection pushdown on right (250,500)
- Join ordering (6000)
- Materializing inner loop (4250)
][
- Join ordering again with materialization (4010)
- Sort-merge join (3540)
- Block nested loops (2350)
- Projection cascade, plus reordering again (1500)
- Index nested loops (1010)
]
This is just a small subset of the possible plans, and the actual plan space can be much larger for more complex queries. The optimizer's job is to navigate this plan space efficiently to find the best execution plan for the query.