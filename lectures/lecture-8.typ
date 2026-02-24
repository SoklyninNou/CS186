= Buffer Management
So far, we have learned about how to store data on disk, and how to index it. However, we have not yet discussed how to manage the data in memory. We still have to learn how to manage the buffer pool, which is the portion of main memory that is used to hold pages from disk.

A *Buffer* is a portion of main memory that is used to hold pages from disk. The buffer pool is a collection of buffers that are used to cache pages from disk. This allows us to connect the location of the page and the index module.

An abstraction we must have is that all the data is in memory, even though it is actually on disk. to do this, we need to implement a *Buffer Manager*.

Our goal is to create the illusion of accessing and modifying data in memory, while in reality, the data is being read from and written to disk. 
#align(center)[
  #image("/assets/image-11.png", width: 70%)
]

The buffer manager is stored in the RAM of the database system. Inside the RAM also consider of *Frames* which is a fixed-size block of memory that can hold one page from disk. The buffer manager maintains a pool of frames, and each frame can be used to hold a page from disk.

== Buffer Manager API
The buffer manager provides an API for the database system to interact with the buffer pool. The API typically includes reading and writing pages.

If the user makes an API call to read a page, the buffer manager will first check if the page is already in the buffer pool. If it is, it will return a pointer to the page in memory. If it is not, the buffer manager will make a call to the disk manager to read the page from disk into a frame in the buffer pool, and then return a pointer to the page in memory.

== Handling Dirty Pages
When a page is modified in memory, it is marked as *dirty*, meaning that it has been changed but not yet written back to disk. The buffer manager must ensure that dirty pages are eventually written back to disk to maintain data integrity. The buffer manager can use a policy to determine when to write dirty pages back to disk, such as when the buffer pool is full or when a certain amount of time has passed.

Our goal is to ensure that the buffer pool is efficiently managed, and that dirty pages are written back to disk in a timely manner to prevent data loss. To implement this, we can add metadata to each frame in the buffer pool to track whether the page is dirty using a dirty bit.

== Architecture of Buffer Manager
The buffer manager has a large array of frames, and each frame can hold one page from disk. The buffer manager also maintains a table of metadata for each frame:
#align(center)[
  #image("/assets/image-12.png", width: 70%)
]
- *Frame ID:* A unique identifier for each frame in the buffer pool.
- *Page ID:* The identifier of the page currently stored in the frame. If the frame is empty, this can be set to null or a special value.
- *Dirty Bit:* A flag that indicates whether the page in the frame has been modified (dirty) or not (clean).
- *Pin Count:* A counter that indicates how many clients are currently using the page in the frame. When a page is pinned, it cannot be evicted from the buffer pool until it is unpinned.

We need to keep the metadata in memory, as well as keep an in-memory hash table of page IDs to frame IDs to quickly look up whether a page is in the buffer pool and where it is located.

== Page Request Workflow
When a page is requested, the buffer manager follows these steps:
1. Choose an un-pinned fram for replacement if the buffer pool is full.
2. If the chosen frame is dirty, write the page back to disk.
3. Read the requested page from disk into the chosen frame.
4. Pin the page and return a pointer to the page in memory.

Some details to consider is that we can pre-fetch pages into the buffer pool based on access patterns. When the buffer pool is full, we need to use a page replacement policy to determine which page to evict. This policy need to ensure the dirty pages':
- Correctness: We must ensure that dirty pages are written back to disk before they are evicted to prevent data loss.
- Accuracy: Only clear the necessary pages.
- Speed: We must ensure that the buffer manager can efficiently manage the buffer pool and handle page requests in a timely manner to maintain the performance of the database system.
- Meta-data overhead: We need to manage the metadata for each frame efficiently to minimize overhead and ensure that the buffer manager can quickly determine which pages are in memory and which are dirty.

== Page Replacement Policies
When the buffer pool is full and a new page needs to be loaded, the buffer manager must decide which page to evict from the buffer pool. This is done using a *page replacement policy*. Common page replacement policies include Least Recently Used (LRU), First-In-First-Out (FIFO), and Clock. The choice of page replacement policy can have a significant impact on the performance of the database system, as it determines which pages are kept in memory and which are evicted.

=== Least Recently Used (LRU)
The LRU policy evicts the page that has not been used for the longest time. This policy is based on the idea that pages that have been used recently are more likely to be used again in the near future, also known as *Temporal Locality*. The LRU policy can be implemented using `Last Used` metadata for each frame, which is updated every time a page is accessed. Additionally, we need to have a datastructure to keep track of the order of page accesses, such as a linked list or a queue. This is greatly increases the overhead of the buffer manager, as we need to update the metadata and the datastructure every time a page is accessed. This is because even when we found the minimum, that minimum could be pinned, so we need to go to the next minimum, and so on.

We can optimize the LRU policy by using a `Clock` policy, which uses approximations to determine if a page is "recently used" without maintaining an explicit order of page accesses. The idea is to maintain a circular list of pages in the buffer pool, and a "clock hand" that points to the next page to be considered for eviction. Each page has a reference bit that is set to 1 when the page is accessed. The clock hand then goes through the list of pages in a circular fashion. When the clock hand points to a page, if the reference bit is 0, the page is evicted. If the reference bit is 1, it is cleared and the clock hand moves to the next page.
#align(center)[
  #image("/assets/image-13.png", width: 30%)
]
#align(center)[
  #image("/assets/image-14.png", width: 60%)
]
The problem with the LRU policy is that it does not take into account the access patterns of the pages. For example, if a page is accessed frequently but not recently, it may be evicted by the LRU policy, even though it is still being used, *Sequential Flooding*. This can lead to poor performance, as the page will need to be read from disk again when it is accessed.

== Most Recently Used (MRU)
The MRU policy evicts the page that has been used most recently. This policy is based on the idea that pages that have been used recently are less likely to be used again in the near future. The MRU policy can be implemented using `Last Used` metadata for each frame, which is updated every time a page is accessed. Additionally, we need to have a datastructure to keep track of the order of page accesses, such as a linked list or a queue. This is similar to the LRU policy, but instead of evicting the least recently used page, we evict the most recently used page. This leads to the opposite problem of the LRU policy, where pages that are accessed frequently but not recently may be evicted, even though they are still being used.

== Pre-fetching
Pre-fetching is a technique used to improve the performance of the buffer manager by loading pages into the buffer pool before they are actually requested. This can be done based on access patterns, such as sequential access or random access. For example, if a page is accessed, we can pre-fetch the next few pages in the same file, as they are likely to be accessed soon. This can help reduce the number of page faults and improve the performance of the database system. However, pre-fetching can also lead to increased memory usage and may not always be effective, especially if the access patterns are not predictable.

