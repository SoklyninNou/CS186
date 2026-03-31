= Iterator Interface
An iterator interface is a common abstraction for traversing a collection of items. It typically provides methods to check if there are more items to iterate over, to retrieve the next item, and to reset the iteration.
`
  abstract class iterator {             // Invoked when “wiring” dataflow
    void setup(List<Iterator> inputs);  // Configure the input (children) args
    void init(args);                    // Invoked before calling next: sets up state
    tuple next();                       // Invoked repeatedly: return another tuple
    void close();                       // Invoked when finished
  }`

In the context of query execution, calling next() can either result in streaming or blocking algorithms:
- Streaming algorithms produce output tuples one at a tim.
- Blocking algorithms require all input tuples to be processed before producing any output, which can lead to increased memory usage and latency.

*Example: Heap Scan*
`
  init(relation):
    heap = open heap file for this relation;      // file handle
    cur_page = heap.first_page();                 // first page
    cur_slot = cur_page.first_slot();             // first slot on that page
  next():
    if (cur_page == NULL) return EOF;
    current = [cur_page, cur_slot];               // we will return this recordId
    cur_slot = cur_slot.advance();                // advance the slot for subseq. calls
    if (cur_slot == NULL) {                       // advance to next page first slot
      cur_page = cur_page.advance();
      if (cur_page != NULL)
        cur_slot = cur_page.first_slot();
    }
    return current;
  close():
    heap.close()                                  // close file`\

*Example: Group by*
`
init(group_keys, aggs):
  child.init();
  cur_group = NULL;                               // no group so far
next():
  result = NULL;
  do {
    tup = child.next();
    if (group(tup) != cur_group) {                // New group!
      if (cur_group != NULL)                      // Have we seen a group previously?
        result = [cur_group, final() of all aggs] // Form result for that current group
        cur_group = group(tup);                   // Initialize new group state
        call init() on group state
      }
      call merge(tup) to merge tup into state
    } while (!result);                            // Exit if curr group result is formed
  return result;
close():
  child.close()`\

In summary,the process of query execution involves:
1. Parsing the file using Heap Scan
2. filtering the data using SELECT
3. Sorting the data using by the group keys
4. Computing the aggregate values for each group using GROUP BY

== Query Execution Plan
A *Query Execution Plan* is a sequence of operations that the database engine will perform to execute a query. When there is a GROUP BY clause, it will call the sort iterator, which calls the SELECT operator to filter the data, which in turn calls the heap scan operator to read the data from disk.

Notice that the sort iterator is a blocking operator, while the SELECT and heap scan operators are streaming operators. This means that the sort iterator will need to read all the data from the SELECT operator before it can produce any output. In other words, the result of the Heap Scan operator is a stream of tuples, which is then filtered by the SELECT operator, sorted by the sort iterator, then aggregated using the group by operator.

= Relational Algebra
*Relational Algebra* relational algebra is a theory that uses algebraic structures for modeling data and defining queries on it with well founded semantics. The basic operations in relational algebra include:
- Selection ($sigma$): Filters tuples based on a specified condition.
- Projection ($pi$): Selects specific attributes from a relation.
- renaming ($rho$): Renames the attributes of a relation.
- Union ($union$): Combines the tuples of two relations, eliminating duplicates.
- Set difference ($-$): Returns tuples that are in one relation but not in another.
- Cartesian product ($times$): Combines tuples from two relations in a pairwise manner.
- Intersection ($inter$): Returns tuples that are in both relations.
- Join ($join_theta, join$): Combines tuples from two relations based on a specified condition.