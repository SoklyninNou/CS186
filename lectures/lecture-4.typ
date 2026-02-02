== Variable length
In the case of variable-length fields (e.g., VARCHAR), the record is stored with padding to make space for the maximum possible length of the field. The disadvantage of this is that it must account for the worst-case scenario, leading to wasted space if most entries are shorter than the maximum length. We could also introduce headers to indicate the actual length of each field, but this adds overhead and complexity to record management.

In the real world, Postgres and MySQL places the meta data at the bottom of the page and the records at the top of the page, growing towards each other.

= Cost Models
To evaluate the the cost and performance of the data processing, big O notation is not sufficient, as it only captures the asymptotic behavior of algorithms. This is because the constant factors and lower-order terms can have a significant impact on performance, especially for smaller datasets. This is the foundation of query optimization.

In the context of databases, the cost model typically focuses on the time to execute a query over a unit of time.

== Cost Model for Analysis
We denote the following variables for our cost model:
- B: Number of pages (blocks) in the file
- R: Number of records per block
- D: Average time to read or write a page from disk (I/O time)

This focuses on the analysis for uniform workload by assuming:
- squential vs random I/O
- Pre-fetching and caching eviction consists
- any CPU cists after fetching into memory
- Reading/writing of header pages for heap files
- Data need to be brought into memory before operated on and potentially written back to disk afterwards, both will cost I/O.
- Single record insert and delete
- Equality selection – exactly one match
- For Heap Files:
  - Insert always appends to end of file.
- For Sorted Files:
  - Packed: Files compacted after deletions (i.e., no holes)
  - Sorted according to search key

Consider the example below:
#align(center)[#image("../images/sorted_vs_heap.png", width: 70%) ]

#align(center)[
`
|--------------------|--------------------|--------------------|
|                    |     Heap File      |    Sorted File     |
|--------------------|--------------------|--------------------|
|Scanning All Records|         BD         |         BD         |
|--------------------|--------------------|--------------------|
|  Equility Search   |        0.5BD       |      log(B)D       |
|--------------------|--------------------|--------------------|
|   Range Search     |         BD         |  (log(B) + page)D  |
|--------------------|--------------------|--------------------|
|  Insertion Cost    |         2D         |   (log(B) + B)D    |
|--------------------|--------------------|--------------------|
|  Deletion Cost     |     (0.5B+1)D      |   (log(B) + B)D    |
|--------------------|--------------------|--------------------|
`
]
*Scanning All Records:*\
Both heap files and sorted files require reading all B pages, resulting in a cost of BD.

*Equality Search:*\
For sorted files, a binary search can be performed, requiring log_2(B) page reads, resulting in a cost of log_2(B)D.\

For heap files, we could also use binary search, the process is as such:
scanning the median record of the file takes 1 I/O cost and has $1/B$ probability of being the target record. The two medians on the left and right each has $1/(B/2) = 2/B$ probability of being the target record, costing $2(2/B)$. Continuing this process, we have the expected cost as:
$
  1(1/B) + 2(2/B) + 3(2^2/B) + ... + k(2^k/B)
$
This averages to $0.5 B D$

*Range Search:*\
For sorted files, we first perform a binary search to find the starting point, costing $log_2(B)D$. Then, we read the pages sequentially until we reach the end of the range, which in the worst case could be all $B$ pages, resulting in a total cost of $(log_2(B) + B)D$.\
For heap files, we still need to scan all $B$ pages, resulting in a cost of $B D$.

*Insertion Cost:*\
For heap files, we can simply append the new record to the end of the file, which requires reading the last page and writing it back, resulting in a cost of $2D$.\
For sorted files, we first need to find the correct position to insert the new record using binary search, costing $log_2(B)D$. Then, we may need to shift records to make space for the new record, which in the worst case could involve reading and writing all B pages, resulting in a total cost of $(log_2(B) + B)D$.

*Deletion Cost:*\
For heap files, we need to search for the record to delete, which on average requires scanning half of the B pages, costing $0.5B D$. After finding the record, we need to read the page containing the record and write it back after deletion, adding an additional 2D, resulting in a total cost of $(0.5B + 1)D$.\
For sorted files, we first perform a binary search to find the record to delete, costing $log_2(B)D$. Then, we may need to shift records to fill the gap left by the deleted record, which in the worst case could involve reading and writing all B pages, resulting in a total cost of $(log_2(B) + B)D$.