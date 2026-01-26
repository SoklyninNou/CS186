= Composing Queries
When composing a queriy, we follw the order of:
`
    SELECT [DISTINCT] <column expression list>
    FROM <single table>
    WHERE <predicate>
    GROUP BY <column list>
    HAVING <predicate>
    ORDER BY <column list>
    LIMIT <Integer>
`
Putting it all together, we can write complex queries that filter, aggregate, and sort data from a single table.
`
    SELECT S.dept, AVG(S.gpa), COUNT(\*)
    FROM Students AS S
    WHERE S.state = 'CA'
    GROUP BY S.dept
    HAVING MAX(S.gpa) >= 2
    ORDER BY S.dept;
`

= Joins
A join combines columns from two tables based on a related column between them.

In the basic form of joining, we take the cross product of two tables and then filter the results using a WHERE clause.

Consider the following tables:
#align(center)[
  #image("../images/tables_example.png", width: 80%)
]
and the given query:
`
    SELECT S.sid, S.sname, R.bid
    FROM Sailor AS S, Reserves AS R
    WHERE S.sid = R.sid;
`
The second line cross product will result in the following intermediate table:
#align(center)[
  #image("../images/cross_product.png", width: 80%)
]
We then filter the cross product based on the join condition specified in the `WHERE` clause:

#align(center)[
  #image("../images/filtered_cross_product.png", width: 30%)
]

== Types of Joins
There are several types of joins, including:
#align(center)[
  #image("../images/join_diagram.png")
]
There is also natural join, which automatically joins tables based on columns with the same name. This means that the natural join will implicitly use equality conditions for all columns with the same name in both tables.

The common types of joins are:
- `INNER JOIN`: returns the rows that have matching values in both tables.
- `LEFT OUTER JOIN`: returns all rows from the left table and the matched rows from the right table. If there is no match, NULL values are returned for columns from the right table.
- `RIGHT OUTER JOIN`: returns all rows from the right table and the matched rows from the left table. If there is no match, NULL values are returned for columns from the left table.
- `FULL OUTER JOIN`: returns all rows from both tables, with NULLs in places where there is no match.

IN the case where there are NULL values in the `WHERE` clause, the row is excluded from the result set. If we want to include NULL values, we can use `IS NULL` in the `WHERE` clause.

== Null in Boolean Logic
In a Three-valued logic system, NULL is treated as an unknown value. The truth table for logical operations with NULL is as follows:
`
|-----|-----|-----|-----|     |-----|-----|-----|-----|     |-----|-----|-----|-----|
| AND |  T  |  F  |  N  |     | OR  |  T  |  F  |  N  |     | NOT |  T  |  F  |  N  |
|-----|-----|-----|-----|     |-----|-----|-----|-----|     |-----|-----|-----|-----|
|  T  |  T  |  F  |  N  |     |  T  |  T  |  T  |  T  |     |     |  F  |  T  |  N  |
|-----|-----|-----|-----|     |-----|-----|-----|-----|     |-----|-----|-----|-----|
|  F  |  F  |  F  |  F  |     |  F  |  T  |  F  |  N  |
|-----|-----|-----|-----|     |-----|-----|-----|-----|
|  N  |  N  |  F  |  N  |     |  N  |  T  |  N  |  N  |
|-----|-----|-----|-----|     |-----|-----|-----|-----|

`
When aggregating data with NULL values, aggregation functions ignore NULLs. 

== Expressions
We can also use arithmetic expressions in joins. For example, consider the following query:
`
    SELECT S.age, S.age-5 AS age1, 2*S.age AS age2
    FROM Sailors AS S
    WHERE S.sname = 'Popeye'
    
    SELECT S1.sname AS name1, S2.sname AS name2
    FROM Sailors AS S1, Sailors AS S2
    WHERE 2*S1.rating = S2.rating - 1
`
One thing to note is that SQL uses '=' for both equality comparison.\

We can also use regular expressions in join conditions, in place of `LIKE`. For example:
`
  Old School SQL
    SELECT S.sname
    FROM Sailors S
    WHERE S.sname LIKE ‘B_%’
    Returns Bob
  Standard Regular Expressions
    SELECT S.sname
    FROM Sailors S
    WHERE S.sname ~ ‘B.*’
`

