== Leaf Node Alternatives
As we seen before, the leaf node is the actually node that contains the record pointers. However, there are other alternatives:
- Alternative 1: By Values
- Alternative 2: By References
- Alternative 3: By List of References

If we want to support multiple indexes per table, by reference is required, otherwise we would be replicating the entire tuples for every index when we have multiple trees.

=== Alternative 1: By Values
In this alternative, the leaf node contains the actual values of the records, the tuples, themselves. This allows us to avoid the extra indirection, one extra I/O cost, of having to go from the leaf node to the actual record. However, this is not very efficient because we need to copy the entire record into the leaf node, which can be large and take up a lot of space.

=== Alternative 2: By References
In this alternative, the leaf node contains references to the actual records. This allows us to avoid copying the entire record into the leaf node, which can save space. However, this is not very efficient because we need to go from the leaf node to the actual record, which can take up more time.

=== Alternative 3: By List of References
In this alternative, the leaf node contains a list of references to the different records. This means that we have multiple records that have the same key value, and we can store them in a list. This is more compact than the previous two alternatives because we can store multiple records with the same key value, being able to handle non-unique keys. However, this could lead to inefficient lookups because we need to scan through the list of references to find the desired record, which takes up more cost.

== Clustering vs. Non-clustering Indexes
A *clustering index* is an index that determines the physical order of the records in the table. This means that the records are stored in the same order as the index, which allows for efficient range queries. However, this can lead to inefficient insertions and deletions because we need to maintain the physical order of the records. Additionally, a clustering index can only maintain a sorted order on one attribute, so if we want to have multiple indexes on different attributes, we would need to choose which one is the clustering index and which ones are non-clustering indexes.

A *non-clustering index* is an index that does not determine the physical order of the records in the table. This means that the records are stored in a different order than the index, which can lead to inefficient range queries because we need to go from the index to the actual records for every element. However, this allows for efficient insertions and deletions because we don't need to maintain the physical order of the records.
#image("/assets/image-5.png")

== B+ Trees Costs
Since the B+ Tree is a dynamic tree index that is always balanced and fans out very quickly, it allows us to support efficient insertion and deletion. 
=== Scan all records
Recall that we assume on clustered indexes, the heap file is only filled up to 2/3, so the cost will be
$
"cost" = ("order" dot "Average time")/ "fill factor" = 3/2 B D
$
=== Search for a record
To search for a record, we need to traverse down the tree from the root to the leaf node, which costs
$
"cost" = log_F (N) + 1
$
where $d$ is the order of the tree and $N$ is the number of leaves. To calculate the number of leaves, we find the total number of records, $R$, and divide it by the average number of records per leaf, which is denoted as $E$. This gives us $N = (B dot R)/E$. The constant 1 is added to account for the cost of reading the leaf node, which is an extra I/O cost. If we also consider the cost of going from the leaf node to the actual record, we add 1 more to the cost. Therefore, the cost of searching for a record in a B+ Tree is:
$
"cost" = (log_F ((B dot R)/E) + 2) dot D
$

=== Range Search
To perform a range search, we first need to find the first record in the range, which costs $log_F(N)$. After finding the first record, we can scan through the index leaf pages to find which heap file pages to read, which cost $3/2 "#pages"$. Then we read the corresponding records from the heap file, which also costs $3/2 "#pages"$. Therefore, the total cost of a range search is:
$
"cost" = (log_F(N) + 3 "#pages") dot D
$

== Insertion and Deletion Costs
To insert or delete a record in a B+ Tree, we need to perform the following steps
1. Search index to find heap file page to modify:\
    cost = $log_F(N) + 1$
2. Read corresponding page and modify in memory:\
    cost = 1
3. Write back the modified index leaf and heap file pages:\
    cost = 2 (One for the leaf page and one for the heap file page)
Therefore, the total cost of inserting a record into a B+ Tree is:
$
"cost" = (log_F(N) + 4) dot D
$

== Summary
Putting everything together, we get the following table for costs of different operations:
#image("/assets/image-6.png")
In big O notation, we can summarize the costs as follows:
#image("/assets/image-7.png")
