---
Template: Symbol
Name: ArcheConnectionQ
Context: ArcheGeometry`
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheConnectionQ
Keywords: [connection, perfect matching, lift, predicate]
SeeAlso: [ArcheConnection, RandomArcheConnection, ArcheHorizontalLift, ArcheTrivialMonodromyQ, FindArcheLeviCivitaConnection]
RelatedGuides: [ArcheFiberBundles]
RelatedTutorials: [ArcheBundles]
---

## Usage

<code>[ArcheConnectionQ]()[*fib*, *conn*]</code> gives [True]() if *conn* is a connection of the fibered graph *fib*: over every base edge its edges match the two fibers one to one.

<code>[ArcheConnectionQ]()[*fib*, {*conn1*, *conn2*, …}]</code> gives [True]() if every *connᵢ* is a connection of *fib*.

## Details & Options

<code>[ArcheConnection]()[*H*]</code> is a connection of *fib* when every edge of *H* is a total edge between two different fibers, and every total vertex over *p* has exactly one *H*-neighbour over each base neighbour of *p*.

The matching must cover the whole fibers. Matching only the total vertices that have a lift is not enough, and adjacent fibers of different sizes admit no connection.

The empty list gives [False](). <code>[ArcheConnection]()[{}]</code> is a connection exactly when the base has no edges.

## Basic Examples

A random connection over the square grid, and the same edges without the two over the base edge 45 – 46 at the centre. Then four total vertices have no lift over that edge:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]},
  {xy = AssociationThread[VertexList[g], GraphEmbedding[g]]},
  {fib = RandomArcheFiberedGraph[g, "VerticalVertexCount" -> {2}, "HorizontalEdgeCount" -> All, RandomSeeding -> 1]},
  {conn = RandomArcheConnection[fib, RandomSeeding -> 1]},
  GraphicsRow @ Table[
    ArcheFiberedGraphHighlight[fib, {h}, "BaseVertexCoordinates" -> xy, PlotLabel -> ArcheConnectionQ[fib, h]],
    {h, {conn, ArcheConnection @ Select[First @ conn, Sort[First /@ List @@ #] =!= {45, 46} &]}}]]
```

The Levi-Civita connection of the displacement bundle is not a connection on the square grid, where the fibers at the rim have one vertex and the others four. On the square torus, with no rim, it is:

```wl
Table[
  With[{fib = ArcheDisplacementBundle[ArcheSubstrate[name, "Small"], 1]},
    ArcheConnectionQ[fib, FindArcheLeviCivitaConnection[fib]]],
  {name, {"SquareGridGraph", "SquareTorusGraph"}}]
```

## Scope

A list of connections is tested member by member:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]},
  {fib = RandomArcheFiberedGraph[g, "VerticalVertexCount" -> {2}, "HorizontalEdgeCount" -> All, RandomSeeding -> 1]},
  {ArcheConnectionQ[fib, RandomArcheConnection[fib, 3, RandomSeeding -> 1]], ArcheConnectionQ[fib, {}]}]
```

## Possible Issues

Two fibers of two vertices joined by a single edge. The edge is a matching that covers every total vertex with a lift, but not the whole fibers, so it is not a connection, and no connection exists:

```wl
With[{fib = ArcheFiberedGraph[Graph[Range[4], {1 <-> 3}], <|1 -> "p", 2 -> "p", 3 -> "q", 4 -> "q"|>]},
  {ArcheConnectionQ[fib, ArcheConnection[{1 <-> 3}]], RandomArcheConnection[fib, All]}]
```
