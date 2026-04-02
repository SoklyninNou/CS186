=== Query Blocks
Query blocks are the units of optimization. A query is broken down into query blocks, which are then optimized independently. 

A system R heuristic is to only consider left deep join trees. This restricts the search space, and allows us to pipeline the results of joins.

== Cost Estimation
When picking a plan to execute, we want to pick the one with the lowest cost. We can estimate the cost of a plan by looking at the number of disk accesses it will require. For each plan considered, must estimate total cost and estimate size of result for each operation in tree as it affects the cost of subsequent operations.

== Statistics and Catalogs
When grouping the table, we use a statistics catalog to store needed info on relations and indexes involved in a *Catalog*. Catalogs typically contain at least:
#align(center)[
  #image("/assets/image-23.png", width: 65%)
]
The catalog is updated periodically as updating continuously is expensive. The statistics are used to estimate the cost of plans, and to estimate the size of intermediate results.

== Size Estimation and Selectivity
To estimate the size of intermediate results, we use selectivity estimates. The selectivity of a predicate is the fraction of tuples that satisfy the predicate. For example, if we have a predicate that selects 10% of the tuples in a relation, then the selectivity of that predicate is 0.1. We can use selectivity estimates to estimate the size of intermediate results, which in turn affects the cost of subsequent operations.

== Reduction Factors and Histograms
To estimate selectivity, we can use reduction factors and histograms. A reduction factor is the fraction of tuples that satisfy a predicate. For example, if we have a predicate that selects 10% of the tuples in a relation, then the reduction factor of that predicate is 0.1. A histogram is a data structure that summarizes the distribution of values in a relation. We can use histograms to estimate the selectivity of predicates that involve attributes with a large number of distinct values.

=== Computing selectivity with histograms
To compute selectivity with histograms, we first have to outline the assumptions we make about the data. We assume that the values in each bin are uniformly distributed (i.e $1/5$ of the population of bin [25,30) has age $< 26$). Additionally, the values in the relation are independent. This means we can compute the selectivity of a predicate by multiplying the selectivities of the individual predicates. For example, given the selectivity of two predicates, we can compute the overall selectivity as $50% + 46% - (50% times 46%) = 73%$. This is because we have to account for the fact that some tuples may satisfy both predicates, and we don't want to double count those tuples ($A + B = A union B - A inter B$).

== Search Algorithms
To search for the optimal plan, we can use dynamic programming. We can break down the search space into subproblems, and solve each subproblem independently.

=== Enumeration of Alternative Plans
There are two main cases:
- Single-table plans (base case)
- Multiple-table plans (induction)

For single-table plans, we can consider all possible access paths (e.g. full table scan, index scan). For multiple-table plans, we can consider all possible ways to join the tables together.

== Principles of Optimality
When optimizing a query, we can use dynamic programming to find the optimal plan. Dynamic programming relies on the principle of optimality, which states that the optimal solution to a problem can be constructed from the optimal solutions to its subproblems. In the context of query optimization, this means that the optimal plan for a query can be constructed from the optimal plans for its subqueries.\
*Example:*\
When joining three tables A, B, and C, we can first find the optimal plan for joining A and B, and then use that optimal plan to find the optimal plan for joining the result with C.

The principle of optimality might not hold for some cases, such as when the subproblems are not independent (e.g. when there are correlated predicates). 