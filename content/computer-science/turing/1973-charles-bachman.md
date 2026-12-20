---
title: "1973 — Charles W. Bachman: Integrated Data Store and Navigational Databases"
linkTitle: "(1973) Charles W. Bachman — Navigational Databases"
weight: 1973
date: 2026-12-20
description: "1973 ACM A.M. Turing Award: Charles W. Bachman's creation of the Integrated Data Store (IDS), data-structure diagrams, and the database management system paradigm."
domains: ["Computer Science"]
tags: ["turing-award", "databases", "data-modeling", "systems"]
timeline:
  id: "turing-1973"
  timelines: ["turing"]
  date: "1973"
  display_date: "1973"
  era: "Foundations of Programming, Compilers & Theory (1966–1975)"
  milestone: "Charles W. Bachman: Navigational Databases & IDS"
  builds_on: ["turing-1966", "turing-1967"]
---

## Executive Summary

**Charles W. Bachman** received the 1973 **A.M. Turing Award** for his outstanding contributions to **database technology**—becoming the first laureate recognized primarily for industrial software engineering rather than academic research. In the early 1960s at General Electric, Bachman designed and built the **Integrated Data Store (IDS)**, widely recognized as the world's first general-purpose **Database Management System (DBMS)**.

Before IDS, enterprise data lived in isolated, sequential magnetic-tape files owned by individual batch programs; every new report required sorting, merging, and rewriting entire tape reels. Exploiting newly available random-access disk drives, Bachman flipped the prevailing mental model of computing. In his 1973 Turing Award lecture, *The Programmer as Navigator*, he likened this shift to the Copernican revolution: instead of data orbiting around a sequential program, **programs navigate through a persistent, shared, disk-resident database**.

## Conceptual Architecture

In Bachman's **network (CODASYL) data model**, records are linked into circular **owner–member chains** on random-access disk pages, allowing a programmer to navigate directly along named relationships without scanning entire files.

```mermaid
flowchart LR
    Dept["Owner Record: Department (Engineering)"] -->|"first_member"| E1["Member: Employee A"]
    E1 -->|"next_member"| E2["Member: Employee B"]
    E2 -->|"next_member"| E3["Member: Employee C"]
    E3 -->|"owner_ptr (Ring)"| Dept
    Proj["Owner Record: Project (Apollo)"] -->|"first_member"| E2
```

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the original paper ([local PDF](/pdfs/turing_1973_charles_bachman.pdf), [canonical PDF](https://raw.githubusercontent.com/sysu/mirror-turing-lectures/master/1973-The%20programmer%20as%20navigator.pdf)):

{{< pdf-slides src="/pdfs/turing_1973_charles_bachman.pdf" title="The Programmer as Navigator (Charles W. Bachman, 1973 Turing Award Lecture)" aspect="17/22" >}}

## Core Technical & Mathematical Contributions

### 1. The Integrated Data Store (IDS) and Direct-Access Storage

Designed at GE between 1961 and 1964 for manufacturing inventory control, **IDS** introduced the core architectural components still found in modern database engines:

- **Schema Separation:** Data definitions (record types, fields, and owner–member relationships) were declared centrally in a schema rather than duplicated inside every application program.
- **Page-Based Disk Buffering & Caching:** Records were grouped into fixed-size disk pages cached in main memory, minimizing expensive mechanical disk seeks.
- **Database Keys (`db-key`) and Hashing:** Primary records could be located directly via hash-based calculation (`CALC` keys) in \(O(1)\) expected disk I/O operations rather than \(O(N)\) sequential tape scans.
- **Recovery & Concurrency:** IDS pioneered write-ahead/journal logging and record-level locking so multiple concurrent users could update shared records safely.

### 2. The Network Data Model and CODASYL DBTG

Bachman's IDS architecture became the blueprint for the **CODASYL Data Base Task Group (DBTG)** specification (1969/1971). Formally, a network database schema is a directed graph \(G = (R, S)\) where:

- Each vertex \(r \in R\) is a **record type** (analogous to an entity or table).
- Each directed edge \(s \in S\) is a **set type** representing a \(1 : N\) relationship from an **owner** record type to a **member** record type.

Unlike strict hierarchical databases (which restrict \(G\) to trees), a member record type in a network database can participate in multiple owner sets simultaneously—enabling \(M : N\) relationships via junction records. Each set instance is physically stored as a circular linked list (chain) connecting the owner to its members, so traversing \(k\) members of an owner takes \(O(k)\) pointer hops regardless of total database size \(N\).

### 3. Bachman Diagrams (Data Structure Diagrams)

To help engineers design complex schemas, Bachman invented **Data Structure Diagrams** (1969)—commonly called **Bachman diagrams**—representing record types as rectangular boxes and \(1 : N\) owner–member set relationships as directed arrows. Bachman diagrams were the direct precursor to Peter Chen's **Entity-Relationship (ER) diagrams** (1976) and modern UML class diagrams.

### 4. The Programmer as Navigator vs. Declarative Queries

In his 1973 Turing lecture, Bachman introduced the metaphor of **navigation**: a programmer maintains a set of "currency indicators" (cursors) pointing to current records and issues explicit traversal commands (`FIND FIRST`, `FIND NEXT`, `FIND OWNER`) across an \(n\)-dimensional data space. Shortly afterward, Edgar F. Codd's **relational model** (1970, Turing Award 1981) sparked the famous "Great Debate" (1974) between Bachman's procedural navigation and Codd's declarative, set-oriented relational algebra. While relational SQL ultimately won for ad-hoc querying and physical data independence, Bachman's navigational pointer-chasing ideas re-emerged decades later in **graph databases** (such as Neo4j) and object-relational mapping layers.

## Lasting Impact

- **Birth of the DBMS Industry:** IDS proved that shared, persistent, transactional databases were practical on commercial hardware, inaugurating the multi-billion-dollar database industry.
- **Schema & Visual Data Modeling:** Central metadata catalogs and Bachman diagrams shaped decades of enterprise data modeling and software engineering.
- **Networking Standards:** Later in his career, Bachman chaired the ISO subcommittee that developed the **OSI 7-Layer Reference Model** for computer networking, extending his systems-architecture influence into telecommunications.

## Primary References

- Bachman, Charles W. (1973). *The Programmer as Navigator* (1973 ACM Turing Award Lecture). *Communications of the ACM*, 16(11), 653–658. [DOI: 10.1145/355613.362734](https://doi.org/10.1145/355613.362734) · [MIT CSAIL PDF](https://people.csail.mit.edu/ashaeffer/6.033/p127-bachman.pdf)
- Bachman, Charles W., & Williams, S. B. (1964). *A General Purpose Programming System for Random Access Memories*. *Proceedings of the Fall Joint Computer Conference (AFIPS)*, pp. 411–422.
- Bachman, Charles W. (1969). *Data Structure Diagrams*. *Data Base (ACM SIGBDP)*, 1(2), 4–10.
