#set math.equation(numbering: "(1)")
#set math.vec(delim: "[", align: right)
#set math.mat(delim: "[", column-gap: 1em)
#set page(
  paper: "us-letter",
  header: [
    #smallcaps[_CS186_]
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
  size: 10pt,
)

#set heading(numbering: "1.")
#set list(indent: 1.2em)
#set enum(indent: 1.2em)

#text(size: 24pt)[
  #align(center)[
    *Must be handwritten*
  ]
]
= SQL Basics
All relations must be flat, this means the relations is in first normal form (1NF). This means that each attribute value is atomic, meaning it cannot be further subdivided.
` 
    SELECT S.dept, AVG(S.gpa), COUNT(\*)
    FROM Students AS S
    WHERE S.state = 'CA'
    GROUP BY S.dept
    HAVING MAX(S.gpa) >= 2
    ORDER BY S.dept;
`
- *Primary Key:* A set of attributes that uniquely identifies each tuple in a relation.
- *Foreign Key:* An attribute in one relation that refers to the primary key of another relation, establishing a link between the two relations.
#align(center)[
  #image("images/join_diagram.png")
]
*X Outer Join:* returns all rows from the X table and the matched rows from the Y table. If there is no match, NULL values are returned for columns from the Y table.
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

= Disk Space Management
The Disk Space Manager is responsible for managing the allocation and deallocation of disk space for storing data in blocks or pages. It keeps track of which pages are free and which are in use, and it handles requests for reading and writing pages to and from disk.

*Unordered Heap:* Doubly linked list structure whereew records are added to the end of the file, and deleted records leave gaps that can be reused for future inserts.

*Page Directory:* maintains a list of pointers to pages that contain records, allowing for faster access to specific pages without scanning the entire file.

*Packed Layout:* 
- *Search:* $"Offset" = "Header" + ("Recorder Size") dot (n-1)$
- *Delete:* remove the record and move the next record to the deleted record's position
- *Insert:* add the record to the end of the page

*Unpacked Layout:* Maintain metadata about the location of each record on the page, allowing for variable-length records. When deleting a record, we can simply mark the record as deleted.

*Slotted Page:* The footer with meta data is stored at the end of the page, and the records are stored from the beginning of the page. Each entry in the slot directory contains a pointer to the start of the record and its length.

= Cost Analysis
- B: Number of pages (blocks) in the file
- R: Number of records per block
- D: Average time to read or write a page from disk (I/O time)
#align(center)[
  #image("/assets/image-10.png")
]

= B+ Tree
A *B+ Tree* is a dynamic tree index that is always balanced and fans out very quickly.
- *occupancy invariant*: each node must have at least half of its capacity before spliting into children. This ensures that we will not default into a binary tree and fans out effectively. Only the root node is exempt from this property.
- *Search:* We perform binary search on each node and go to the corresponging pointer.
- *Insertion:* Traverse down the tree to find the appropriate leaf node. In the case where there is no room, we create a new leaf node and place `d+1` keys in the new node. we then try to copy the left most number of the new node to the parent. If the parent is full, recursively split the inner node, putting `d+1` keys in the right node, then pushing the left most key of the right node to it's parent.

== Leaf Node Alternatives
- *By Values:* Contains the actual values of the records, the tuples, themselves, cutting down the I/O cost of going from the leaf node to the actual record, but can be inefficient in terms of space.
- *By References:* In this alternative, the leaf node contains references to the actual records.
- *By List of References:* contains a list of references to the different records. This means that we have multiple records that have the same key value, and we can store them in a list, but have to scan through the list of references to find the desired record, which takes up more cost.

== Clustering vs. Non-clustering Indexes
- *Clustering Index:* determines the physical order of the records in the table, allowing for efficient range queries. However, this can lead to inefficient insertions and deletions because we need to maintain the physical order of the records. Additionally, a clustering index can only maintain a sorted order on one attribute, so if we want to have multiple indexes on different attributes, we would need to choose which one is the clustering index and which ones are non-clustering indexes.
- *Non-clustering Index:* does not determine the physical order of the records in the table, allowing for efficient insertions and deletions because we don't need to maintain the physical order of the records, but can lead to inefficient range queries because we need to go from the index to the actual records for every element.

- Search for a record: $(log_F ((B dot R)/E) + 2) dot D$
  - Traverse down the tree then find the leaf node: $log_F ((B dot R)/E) + 1$
  - Read the leaf node: 1
- Range Search: $(log_F(N) + 3 dot "#pages") dot D$
  - Find the first record in the range: $log_F(N)$
  - Scan through the index leaf pages to find which heap file pages to read: $3/2 dot "#pages"$
- Insertion: $(log_F(N) + 4) dot D$
  - Search index to find heap file page to modify: $log_F(N) + 1$
  - Read corresponding page and modify in memory: 1
  - Write back the modified index leaf and heap file pages: 2 (One for the leaf page and one for the heap file page)

= Nearest Neighbor Search
Since K-dimensional Trees implies a partitioning of the space, we can use it to perform efficient nearest neighbor searches. To do this, we perform Depth-First Search (DFS) on the tree, starting from the root node. We keep track of the closest point we have found so far and the Euclidean distance to that point. Note that if we are at a node that is farther away from the closest point than the distance to the closest point, we can prune that subtree since it cannot contain a closer point. This allows us to efficiently find the nearest neighbor in a K-dimensional Tree.

= Buffer Management
The buffer manager provides an API for the database system to interact with the buffer pool. The API typically includes reading and writing pages.
- *Frame ID:* A unique identifier for each frame in the buffer pool.
- *Dirty Pages:* a bit that indicates whether a page in the buffer pool has changed but not yet written back to disk.
- *Dirty Bit:* A flag that indicates whether the page in the frame has been modified (dirty) or not (clean).
- *Pin Count:* A counter that indicates how many clients are currently using the page in the frame. When a page is pinned, it cannot be evicted from the buffer pool until it is unpinned.

== Page Replacement Policies
- Correctness: We must ensure that dirty pages are written back to disk before they are evicted to prevent data loss.
- Accuracy: Only clear the necessary pages.
- Speed: We must ensure that the buffer manager can efficiently manage the buffer pool and handle page requests in a timely manner to maintain the performance of the database system.
- Meta-data overhead: We need to manage the metadata for each frame efficiently to minimize overhead and ensure that the buffer manager can quickly determine which pages are in memory and which are dirty.

- LRU: evict the page that has not been used for the longest time. 
- Clock: maintain a circular list of pages in the buffer pool, and a "clock hand" that points to the next page to be considered for eviction, do so if the page is not dirty and has not been referenced recently.
- MRU: evict the page that has been used most recently.