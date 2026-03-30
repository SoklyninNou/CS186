= Query Execution
When we execute a query, we need to determine how to access the data and how to combine it if there are multiple tables involved. This process is called query execution. Therefore, we will need: *Sorting* and *Hashing*. The difference between sorting and hashing is:
- *Sorting:* Produce an output file *F* with contents *R* stored in order by a given sorting criterion
- *Hashing:* Produce an output file *F* with contents *R*, arranged on disk so that no two records that have the same value are separated by a record with a different value.

== Sorting
Sorting is a fundamental operation in databases. Sorting is an easy way to find duplicates, group for summariztion, and to perform joins. Sorting is also used in external sorting algorithms, which are used when the data does not fit in memory (e.g., sorting 100GB of data with 1GB of RAM).

Out-of-core sorting algorithms are used to sort data that does not fit in RAM. there are two themes to out-of-core sorting: single-pass and multi-pass:
- Single-pass streaming data through RAM
- Divide (into RAM sized chunks) and Conquer

=== Single-Pass Streaming
In single-pass streaming, we read the data in a single pass and sort it as we go. This is efficient for small datasets that can fit in memory, but it is not suitable for large datasets that exceed memory limits. The approach is to read a chunk of data from the input, perform an operation on it (e.g., sorting), and then write the result to an output file. This process is repeated until all data has been processed. This minimizes the number of I/O operations.

=== Double Buffering
Double buffering is a technique used to improve the performance of single-pass streaming. It involves using two buffers in memory, which allows one set of data to be used while another set of data is collected, and then these two sets of data switch places. This allows for continuous processing without waiting for I/O operations to complete, thus improving efficiency.

== Two-Way External Merge Sort
Two-way external merge sort is a multi-pass sorting algorithm that is used when the dataset exceeds memory limits.
#align(center)[
  #image("/assets/image-16.png", width: 45%)
]
The algorithm works as follows:
1. *Divide:* The input data is divided into chunks that can fit in memory. Each chunk is read into memory, sorted using an efficient in-memory sorting algorithm (like quicksort or mergesort), and then written back to disk as a sorted run.
2. *Merge:* The sorted runs are then merged together in a multi-way merge process. In the first pass, pairs of sorted runs are merged together to create larger sorted runs. This process is repeated until all runs have been merged into a single sorted output file.

Cost:
- Each pass, we read and write each page in file once, so the cost is $2N$ I/O operations per pass.
- The number of passes required is $ceil(log_2(N)) + 1$ (the +1 accounts for the initial pass to create sorted runs).
Total I/O: $2N(ceil(log_2(N))+1)$

=== General External Merge Sort
General external merge sort is a more efficient multi-pass sorting algorithm that allows for merging more than two runs at a time, which reduces the number of passes required.

To sort a file with N pages using a B buffer pages:
- pass 1: use B buffer pages. produce $ceil(N/B)$ sorted runs.
- pass 2, 3, ...: use B-1 buffer pages to merge B-1 runs at a time.
Total I/O: $2N(ceil(log_(B-1) (N))+1)$

== Hashing
Hashing is another fundamental operation in databases. Hashing is used to group records based on a hash function, but we don't need orders. Hashing is often used for operations like duplicate elimination, grouping for summarization, and joins. Hashing is also used in external hashing algorithms, which are used when the data does not fit in memory.

=== Streaming Partitioning
In streaming partitioning, we read the data in a single pass and partition it into buckets based on a hash function:
1. *Divide:* use a hash function to partition the input data into B buckets, where B is the number of buffer pages available.
2. *Conquer:* Read out the RAM hash table buckets and write to disk. Each bucket will contain records that hash to the same value, which allows for efficient grouping and duplicate elimination.
What if a bucket is too big to fit in memory? We can recursively apply the same hashing process to that bucket until all buckets are small enough to fit in memory.

#align(center)[
  #image("/assets/image-18.png", width: 60%)
]

== Parallelized Sorting and Hashing
Both sorting and hashing can be parallelized to improve performance. In parallelized sorting, the input data is divided into chunks shuffled across machinesprocessed in parallel.
#grid(columns: 2)[
  #align(center)[
    Hashing
    #image("/assets/image-17.png", width: 70%)
  ]
][
  #align(center)[
    Sorting\
    $f(x)$
    #image("/assets/image-19.png", width: 70%)
  ]
]