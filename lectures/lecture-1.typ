= Introduction
== What is a Database?
A *Database* is an organized collection of data, generally stored and accessed electronically from a computer system. Databases are designed to manage large amounts of information by allowing users to easily store, retrieve, and manipulate data.

In databases, some aspects to consider are:
#grid(
  columns: 2,
  row-gutter: 2em,
  column-gutter: 8em,
  [
    - Dealing with large volumes of data
    - Retaining data integrity
    - Supporting multiple users
  ],
  [
    - Consistency
    - Ease of use
    - Efficiency
  ]
)

== Database System Approach: Abstraction
There are many situations where multiple devices need to access the same data. For example, in a banking system, multiple ATMs and bank branches need to access and update customer account information stored in a central database. This means that we would need to abstract away the details of how data is stored and accessed, allowing users to interact with the database without needing to understand its internal workings.

== Database vs DBMS
A *Database* is a structured collection of data, while a *Database Management System (DBMS)* is the software that interacts with the database, users, and applications to capture and analyze data. The DBMS provides tools for data storage, retrieval, and management.

== Course Roadmap
The class will cover the following topics:
#grid(
  columns: 2,
  row-gutter: 2em,
  column-gutter: 6em,
  [
    - Transactions
    - Storage, indexing
    - Concurrency, Consistency, Recovery
    - Distributed query processing
  ],
  [
    - Data Oriented Programming with SQL
    - Foundations of Data System Design
    - Running queries across multiple machines
    - Query processing and optimization
  ]
)

= Relational Terminology
A database can be though of as a collection of *relations* (or *tables*).
#grid(
  columns: 2,
  row-gutter: 2em,
  column-gutter: 6em,
  [
    - Database: Set of named Relations
    - Relation (aka Table):
    - Schema: description (“metadata”)
    - Instance: set of data satisfying the schema
  ],
  [
    - Attribute (aka Column, Field)
    - Tuple (aka Record, Row)
    - Cardinality:
    - \# of tuples in a relation
  ]
)

== Table Implementation
Tables are stored on the disks as columns of data. The logical definition of the data remains
unchanged, even when we make changes to the actual implementation.

All relations must be flat, this means the relations is in first normal form (1NF). This means that each attribute value is atomic, meaning it cannot be further subdivided.

= SQL
SQL (Structured Query Language) is a declarative language, meaning that users specify *what* they want to do with the data, rather than *how* to do it. It is used for relational database management systems. SQL is used to communicate with a database to perform various operations such as querying, updating, and managing data.

SQL was developed in the early 1970s at IBM and commercialized in the late 1980s. It has since become the most widely used database language.

== SQL language
SQL can be divided into several sublanguages:
- Data Definition Language (DDL): Used to define and modify the structure of database objects such as tables, indexes, and views. Examples include `CREATE`, `ALTER`, and `DROP`.
- Data Manipulation Language (DML): Used to retrieve, insert, update, and delete data in the database. Examples include `SELECT`, `INSERT`, `UPDATE`, and `DELETE`.
`    SELECT [DISTINCT] column1, column2, ...
    FROM table_name [AS] alias
    WHERE condition;
    ORDER BY column1 [ASC|DESC], column2 [ASC|DESC], ...;
    LIMIT number;
`

== Properties of Relations
Tables have the following properties:
- *Primary Key:* A set of attributes that uniquely identifies each tuple in a relation.
- *Foreign Key:* An attribute in one relation that refers to the primary key of another relation, establishing a link between the two relations.
\
#image("../images/join-diagram.png")
