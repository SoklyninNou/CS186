= K-dimensional Tree
A *K-dimensional Tree* is a binary tree that is used for indexing multi-dimensional data. It is a generalization of a binary search tree to multiple dimensions. Each node in the tree represents a point in the multi-dimensional space, and the tree is organized based on the values of the points in each dimension.

== Construction of K-dimensional Tree
To construct a K-dimensional Tree:
1. If we have a single point, then the point forms the tree
2. Otherwise, divide the points in half by a line perpendicular to one of the axes.
3. Recursively construct k-d trees for the two partitioned sets of points.
#align(center)[#image("/assets/image-8.png", width: 40%)]

This corresponds to the following B-Tree:
#align(center)[#image("/assets/image-9.png", width: 40%)]

As we can see, the partitions in the plane correspond to the inner nodes in the B-Tree, where the starting partition is the root node and each subsequent partition becomes a child of the previous node. Finally, the leaf nodes of the B-Tree correspond to the points in the K-dimensional Tree.

== Searching in K-dimensional Tree
To search for a point in a K-dimensional Tree, we compare the axis value of the point we are searching for with the axis the current partitioning line. If the point's value is less than the root's value, we search the left subtree; otherwise, we search the right subtree. We repeat this process recursively until we find the point or reach a leaf node. The total cost of searching for a point in a K-dimensional Tree will be: $("# of I/Os") * D
= ("I/Os for index search" + "I/Os for heap file read") * D$, which means:
$
"cost" = (log_2 (B*R) + 2) dot D
$

== Range Search in K-dimensional Tree
The detail about K-dimensional Tree is that it allows us to perform efficient range searches since we have the coordinates of each point. To perform a range search:
`
    range_search(n):
        if n is a leaf:
        print n if n is in r
        else if n splits by x:
        if xs <= n.x: search(n.left)
        if xe >= n.x: search(n.right)
        else # split by y:
        if ys <= n.y: search(n.left)
        if ye >= n.y: search(n.right)
`

== Insertion and Deletion in K-dimensional Tree
To insert a point into a K-dimensional Tree, we follow the same process as searching for a point, but instead of just searching, we also insert the point into the appropriate subtree. The costs of each operation when inserting a point into a K-dimensional Tree will be:
- Tranverse down the tree to find the appropriate leaf node: $log_2 (B*R) + 1$
- Read corresponding page and modify in memory: 1
- Write back the modified leaf node: 2
Therefore, the total cost of inserting a point into a K-dimensional Tree is:
$
(log_2 (B R) + 4) * D
$
This mekes our table of costs:
#align(center)[
  #image("/assets/image-10.png")
]

== Nearest Neighbor Search
Since K-dimensional Trees implies a partitioning of the space, we can use it to perform efficient nearest neighbor searches. To do this, we perform Depth-First Search (DFS) on the tree, starting from the root node. We keep track of the closest point we have found so far and the Euclidean distance to that point. Note that if we are at a node that is farther away from the closest point than the distance to the closest point, we can prune that subtree since it cannot contain a closer point. This allows us to efficiently find the nearest neighbor in a K-dimensional Tree. An example of this is shown below:
#align(center)[
  #image("/assets/image-11.png", width: 50%)
]
The current closest point is `F`. When we reach the inner node containing `H`, we can prune the entire subtree containing `H` since it is farther away from `P` than the distance from `P` to `F`. This allows us to efficiently find the nearest neighbor without having to search through the entire tree.

This can be generalized to finding the k-nearest neighbors by keeping track of the k closest points we have found so far and their distances to the query point. We can then prune subtrees that are farther away than the distance to the kth closest point. A useful data structure for keeping track of the k closest points is a max-heap, which allows us to efficiently maintain the k closest points and their distances.