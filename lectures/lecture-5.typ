= Indexes
An *index* is data structure that enables fast lookup and modification of data entries by search key. Indexes are used to support fast insert and delete. Now we can design an index data structure that is I/O efficient.

A simple idea is to sort the heap file and leave some space to make insertion more efficient. We then could use bunary search on the records to find the desired page(s). This allows us to find an item in $O(log_2(K))$ time.

To implement indexes, we keep separate key lookup pages, laid out sequentially to maintain a mapping between keys and item. This allows us to not sorted a heap file since we can use the lookup page.

Even though a factor of two is efficient, we can improve this by branching out in higher factors.

== B+ Tree
A *B+ Tree* is a dynamic tree index that is always balanced and fans out very quickly, meaning that it is generally shorter than other trees. This then allows us to support efficient insertion and deletion. The actually record pointers itself is only on the leaf nodes, none are on the parents.

A B+ Tree consists of interior nodes. An interior node consists of values $K$ and its corresponding left and right pointers. The right pointer $K_(i,r)$ points to a tuple with values greater than or equal to the value $K_i$ while the left pointer $K_(i,l)$ point to a tuple which has values strictly less than the value $K_i$.

#align(center)[#image("../images/b_plus_tree.png")]

Some properties of a B+ Tree are:
1. Nodes in a B+ tree must obey an *occupancy invariant*:

  Each interior/leaf node is full beyond a certain minimum d, which is the *order of the tree*. This means that each node must have at least half of its capacity before spliting into children. This ensures that we will not default into a binary tree and fans out effectively. Only the root node is exempt from this property.

2. Leaves do not need be stored in sorted order (but often are)

  This is because the Next and prev. pointers help examining them in sequence. once we reach the node will the value, the numbe of nodes is small enough to just scan the entire node without losing too much efficiency.

== Searching the B+ tree
To transverse a B+ tree, we perform binary search on a node and go to the corresponging pointer. This process is then repeated until we reach the leaf page. One benefit of this is that if we want a range of pages, we can use it to find the first record and scanning everything in the leaf node.

== Inserting into B+ Trees
A naive approach to inserting into a B+ Tree is to find the leaf L and inserting the values there. If L has doesn't have enough space, we must split L into L and a new node L2. we then redistribute entries evenly, copy up middle key and ptr to L2. Finally, insert index entry pointing to L2 into parent of L. Below is an illustration of inserting the value $8$ into a b+ tree:
#align(center)[
  #image("../images/b_plus_tree_insert.png", width: 50%)
]
*Example:*
Assume we want to insert the number 26 into a B+ Tree, we would first tranverse down the tree to the appropiate leaf node. If there is room: we place, sort, and :
#image("/assets/bplus_insert1.png")

In the case where there is no room:
#image("/assets/image.png")

We create a new leaf node and place `d+1` keys in the new node.
#image("/assets/image-1.png")

We then try to copy the left most number of the new node to the parent. If the parent is full, recursively split the inner node, putting `d+1` keys in the right node, then pushing the left most key of the right node to it's parent.
#image("/assets/image-2.png")

Note that when the leaf node is full, we copy so that we don't lose the original node. While when the inner node is full, we push as we don't need it for traversing anymore. 

== Bulk Loading of B+ Tree
Suppose we want to build an index on a large table from scratch, calling insert multiple times will be inefficient because we constantly need to search from root. A more efficient way of inserting in bulk is by first sorting the records by key. This allows as to efficiently create leaf nodes. Each leaf node should contain `d-1` keys, with the parent's node having the left most key of the right node of every pair.
#image("/assets/image-3.png")

If the parent node is full, we split it and more the left most node of the right child to the parent:
#image("/assets/image-4.png")

After this split, the bottom left of the tree remains unchanged, so we can move it to the disk, saving on IO cost.

In summary, *Bulk loading* can be much faster than repeated inserts for creating a B+ tree on a large data set since we don't have to transverse down the entire tree for every insert.
