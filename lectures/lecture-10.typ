= Join Algorithms
During query execution involving multiple tables, we need to combine the data from these tables based on some join condition. This process is called joining. There are several algorithms for performing joins, including: *Nested loop, Sort merge, Hash join,* and *Grace hash join*

== Simple Nested Loop Join
The simple nested loop join is the most basic join algorithm. It works by iterating through each record in the first table (the outer table) and for each record, it iterates through all records in the second table (the inner table) to find matching records based on the join condition.
`
  For each record r in the outer table:
    For each record s in the inner table:
      If condition(r, s) is true:
        add (r, s) to the output
`

This will lead to a cost of $"num_page"(r) + "num_record"(r) dot "num_page"(s)$

== Page Nested Loop Join
The page nested loop join is an optimization of the simple nested loop join. Instead of iterating through each record in the inner table for every record in the outer table, it iterates through pages of the inner table.
`
  For each page P_r in the outer table:
    For each page P_s in the inner table:
      For each record r in P_r:
        For each record s in Q_s:
          If condition(r, s) is true:
            add (r, s) to the output
`
This will lead to a cost of $"num_page"(r) + ("num_page"(r) dot "num_page"(s))$

== Block Nested Loop Join
The block nested loop join is an optimization of the page nested loop join. Instead of iterating through pages of the inner table for each page of the outer table, it iterates through blocks of the inner table. A block is a collection of pages that can fit in memory.
`
  For each block B_r of the outer table:
    Load B_r into memory
    For each page P_s in the inner table:
      For each record r in B_r:
        For each record s in P_s:
          If condition(r, s) is true:
            add (r, s) to the output
`
This will lead to a cost of $"num_page"(r) + ("num_block"(r) dot "num_page"(s))$

== Index Nested Loop Join
The index nested loop join uses an index on the inner table to speed up the search for matching records. Instead of iterating through all records in the inner table, it uses the index to directly access the relevant records.
`
  For each record r in the outer table:
    Use the index to find all records s in the inner table that match the join condition:
      If condition(r, s) is true:
        add (r, s) to the output
`
This will lead to a cost of $"num_page"(r) + ("num_record"(r) dot "num_index_access"(s))$

== Sort-Merge Join
The sort-merge join is an efficient algorithm for joining two tables that are sorted on the join key. It works by first sorting both tables on the join key and then merging the sorted tables together.
`
  Sort the outer table on the join key
  Sort the inner table on the join key
  Initialize pointers for both tables to the first record
  While both pointers are not at the end of their respective tables:
    If the join keys of the records pointed to are equal:
      Add the joined record to the output
      Move the pointer of the inner table to the next record
    Else if the join key of the outer table is less than the join key of the inner table:
      Move the pointer of the outer table to the next record
    Else:
      Move the pointer of the inner table to the next record
`
One benefit is when the two tables are already sorted on the join key, we will know when we can skip records that are not in the matching range.

The best case cost for this is: $"Sort"(R) + "Sort"(S) + ("num_page"(R) + "num_page"(S))$\
$"Sort"(X)$ is usually $2 dot 2[X]$, since we need to read and write each page once per pass, and $X$ can be sorted in 2 passes.

== Hash-based Joins
Hash joins are often the default join algorithm. It requires an equilty predicate, and the naive assumption that one of the tables can fit in memory. This is because it will build a hash table in memory and probe it to find matches. How the algorithm works:
1. *Build phase:* We read the smaller table (the build table) and build a hash table in memory based on the join key.
2. *Probe phase:* We read the larger table (the probe table) and for each record, we use the hash function to find the corresponding bucket in the hash table. We then check for matches based on the join condition.
This will lead to a cost of $2("num_page"(R) + "num_page"(S))$, assuming that there is little key skew where we would have to recursively hash the data.
\
\

== Grace Hash Join
If none of the tables can fit in memory, we can use a variant called the *Grace Hash Join*, which partitions both tables into smaller chunks, then perform the hash join on each pair of corresponding partitions.
#align(center)[
  #image("/assets/image-20.png", width: 50%)
]
The algorithm works as follows:
`
  For i in [0..(B-1)) // for each partition
    For page in Ri
      For tup on page
        Build tup into memory hashr(tup.joinkey)
  For page in Si
    Read page into input buffer
      For tup on page
        Probe memory hashr(tup.joinkey) for matches
        Send all matches to output buffer
  if buffer full:
  Flush output buffer to disk`