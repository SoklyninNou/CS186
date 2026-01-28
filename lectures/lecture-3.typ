== Nested Queries
A nested query is a query that contains another query inside it. Nested queries are often used to perform operations that require multiple steps or to filter results based on the results of another query. Example:
`
    SELECT S.sname
    FROM Sailors S
    WHERE S.sid IN
      (SELECT R.sid
      FROM Reserves R
      WHERE R.bid=102);
`
In the case where the nested query is parameterized by the outer query, it is called a correlated subquery. Example:
`
    SELECT S.sname
    FROM Sailors S
    WHERE EXISTS
      (SELECT *
      FROM Reserves R
      WHERE R.sid=102 AND S.sid=R.bid);
`

== CREATE VIEW
A view is a virtual table that is defined by a query. It can be thought of as declaring a function. Example:
`
    CREATE VIEW Redcount AS
      SELECT B.bid, COUNT(*) AS scount
      FROM Boats B, Reserves R
      WHERE R.bid=B.bid AND B.color=‘red’
      GROUP BY B.bid
`

== Common Table Expressions (CTE)
A Common Table Expression (CTE) is a temporary result set that can only be referenced within a statement. This can be thought of as a local function. Example:
`
    WITH Redcount(bid, scount) AS
      (SELECT B.bid, COUNT (*)
      FROM Boats B, Reserves R
      WHERE R.bid = B.bid AND B.color = 'red'
      GROUP BY B.bid)
    SELECT * FROM Redcount
    WHERE scount < 10
`

= DBMS Architecture
A Database Management System (DBMS) is a software system that uses a standard method of cataloging, retrieving, and running queries on data. The architecture of a DBMS typically consists of several layers, including:
#align(center)[ 
  #image("../images/dbms.png", width: 30%) 
]
 Accross these layers, the DBMS manages data storage also has concurrency control and recovery.

== Disk
At the lowest level, data is stored on disk. The Disk API:
- READ: transfer “page” of data from disk to RAM.
- WRITE: transfer “page” of data from RAM to disk.
- No random reads / writes
#align(center)[ 
  #image("../images/disk_structure.png", width: 100%) 
]
What we want is that the data is stored in RAM from the SSD and Disk before processing.

== Flash (SSD)
Flash storage, such as Solid State Drives (SSDs), is faster than traditional hard drives but still slower than RAM. Flash storages are organized into "cells", which allows us to perform random reads and writes. However, writing to flash storage is slower than reading from it, and flash memory has a limited number of write cycles before it wears out.

== Disk Space Management
The Disk Space Manager is responsible for managing the allocation and deallocation of disk space for storing data in blocks or pages. It keeps track of which pages are free and which are in use, and it handles requests for reading and writing pages to and from disk.

The main idea is to read and write large chunks of squential data to minimize the number of disk accesses, as disk access is a major bottleneck in database performance.

When implementing a Disk Space Manager, we work with the OS, allocate single large "contiguous" files, on an empty disk. The Disk Space Manager asks the OS for large chunks of space, and then manages that space internally.

== Files
A *DB File* is a collection of pages, each containing multiple records. API for higher layers of the DBMS:
- Reads:
  - Fetch a particular record by record id ...
  - Record id is a pointer encoding pair of (pageID, location on page)
  - Scan all records
  - Possibly with some conditions on the records to be retrieved
- Updates: Insert/delete/modify record

=== Unordered Heap
An unordered heap is a simple file organization where records are stored in no particular order, often in a doubly linked list structure. New records are added to the end of the file, and deleted records leave gaps that can be reused for future inserts. Scanning the entire file is necessary to find specific records, which can be inefficient for large datasets.

=== Page Directory
To improve the efficiency of record retrieval in an unordered heap, a page directory can be used. The page directory maintains a list of pointers to pages that contain records, allowing for faster access to specific pages without scanning the entire file.

The problem with this is that the number of directories can grow large, and we may need to read multiple pages to find a record.

== Page Layout
A page is a fixed-size block of data that is read from or written to disk. The *Page Header* contains metadata about the page, such as the number of records, free space, and pointers to the next and previous pages. Some things to address is that the length of the tuple could be constant or varying,such as in the case of characters.

=== Packed Layout
One implementation is to assume that the records are of fixed length. We pack each record squentially to make reading the entire page faster.

To find a record, we can the offset can be calculated by $"Offset" = "Header" + ("Recorder Size") dot (n-1)$. When deleting a record, we remove the record and move the next record to the deleted record's position to maintain contiguity, which makes the reading faster. When inserting a record, we can add the record to the end of the page if there is enough free space.

=== Unpacked Layout
We could also add a bit of overhead, in the form of a slot directory, to have an unpacked implementation, where we maintain a slot directory to track of index is occupied. Each entry in the slot directory contains a pointer to the actual record location on the page. This allows for variable-length records and makes it easier to manage free space within the page.

When deleting a record in this implementation, we simply mark the corresponding slot as free, without moving any other records. When inserting a new record, we can reuse any free slots or add a new entry if there are no free slots available.

=== Slotted Page Layout
In the case of variable-length records, we need to storage the location of where the records begin as we can no ong rely on the offset formula above. We can use a slotted page layout, where the records are stored from the beginning of the page, and the slot directory is stored at the end of the page. Each entry in the slot directory contains a pointer to the start of the record and its length. This allows for efficient storage and retrieval of variable-length records.

#align(center)[ 
  #image("../images/slotted_page.png", width: 40%) 
]

When deleting a record, we mark the corresponding slot as free in the slot directory.

When inserting a new record, we place record in free space on page, create pointer/length pair in next open slot in slot directory, then update the free space pointer

When deleting a record, we mark the corresponding slot as free in the slot directory. When inserting a new record, we can either reuse a free slot or add a new entry to the slot directory if there is enough space in the page.

As we can see from the diagram, the slot directory is at the bottom of the page and grows upwards, while the records are stored from the top of the page and grow downwards. This way, we can efficiently utilize the space within the page for variable-length records and we know that if they meet, the page is full.