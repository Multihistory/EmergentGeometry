---
Template: Symbol
Name: ArcheMeasurement
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheMeasurement
Keywords: [measurement, density, occupation, cardinality, length, faithful, counting measure, Riemannian measure, volume]
SeeAlso: [ArcheMemberQ, ArcheDeformation, ArcheSegment, ArcheBall, ArcheShell, ArcheTube, ArcheInterior, ArcheBoundary, ArcheSubstrateHighlight]
RelatedGuides: [EuclideanArcheGeometry, ArcheTopology]
---

## Usage

<code>[ArcheMeasurement]()[*g*, *obj*, *prop*]</code> gives the property *prop* of the object *obj* on the graph *g*.

<code>[ArcheMeasurement]()[*g*, *obj*, {*prop1*, *prop2*, …}]</code> gives an [Association]() of several properties; `All` in place of the list gives every property *obj* has.

<code>[ArcheMeasurement]()[*g*, {*obj1*, *obj2*, …}, *prop*]</code> gives the property of each object.

<code>[ArcheMeasurement]()[*g*, {*v1*, *v2*, …}, *prop*]</code> gives the property of the vertex set {*v1*, *v2*, …}.

## Details & Options

An object is a family or a region. A family — [ArcheSegment](), [ArcheHalfLine](), [ArcheInfiniteLine](), [ArcheCircle](), [ArcheArc]() — has many members, walks on *g*. A region — [ArcheBall](), [ArcheShell](), [ArcheTube](), [ArcheCylinder](), [ArcheCone]() — has one member, its vertex set.

The support *A* is the set of vertices the members pass through; *occ(v)* is the number of members through *v*.

| Property | Value |
|---|---|
| `"Graph"` | a directed acyclic graph whose source-to-sink paths are the members, or a list of them |
| `"Cardinality"` | the number of members |
| `"Length"` | the length of the members, or the list of lengths when they differ |
| `"VertexDensity"` | `<\|v -> occ(v), …\|>` over the support |
| `"EdgeDensity"` | the number of members through each directed edge |
| `"Subgraph"` | the subgraph of *g* induced on the support |
| `"Faithful"` | `True` when the paths of `"Graph"` are exactly the members |
| `"Midpoint"` | on a segment, the number of members through each central vertex |
| `"CountingMeasure"` | *\|A\|* |
| `"RiemannianMeasure"` | *\|A°\|*, with *A° = {v ∈ A : every neighbour of v lies in A}* |

A region has no `"Graph"` and no `"Length"`; its density is 1 on the support. The density of an [ArcheIntersection]() is the product of the densities of its parts, that of an [ArcheUnion]() the sum. Vertices of weight zero are excluded from the support subgraph and both support measures.

*A°* is the [ArcheInterior]() of *A*. The two measures differ by the number of vertices with a neighbour outside *A*. In the square-grid example below, the relative difference is of order *1/r*. On a general graph it depends on the growth of the outer layer. The rim of a finite graph is not a boundary.

For the *s*-neighbourhood *Tₛ(X)* of a vertex set *X* and *s ≥ 1*, *Tₛ(X)° = Tₛ₋₁(X) ∪ {w : d(w, X) = s, no neighbour of w at distance s + 1}*: the Riemannian measure of a ball or tube is the counting measure one step thinner, plus the dead ends of the outer layer.

On the square grid, away from the rim, with a segment whose interval is an (*a* + 1) × (*b* + 1) rectangle:

| Region | `"CountingMeasure"` | `"RiemannianMeasure"` |
|---|---|---|
| ball of radius *r* | *2r² + 2r + 1* | *2r² − 2r + 1* for *r ≥ 1* |
| shell of radius *r ≥ 1* | *4r* | 0 |
| tube of radius *s* about the segment | *(a + 1)(b + 1) + 2s(a + b + 2) + 2s(s − 1)* | the count at *s − 1*, for *s ≥ 1* |

A vertex, an association of masses and a walk graph also have a `"VertexDensity"`, and so do the tokens [ArcheWalk](), its number of visits to each vertex, and [ArchePoint](), 1 on the vertices it can be. A list of vertex lists or walk graphs has the sum of their densities.

A list of vertices is one vertex set for every property: its density counts repeated vertices, and its `"CountingMeasure"`, `"RiemannianMeasure"` and `"Subgraph"` are those of the set, as for a density. Any other list is measured object by object.

The members of <code>[ArcheGeodesic]()[*germ*, *s*]</code> at a finite scale *s* are listed to read its `"Cardinality"`, `"Length"` and densities; its `"Graph"` is a window graph, not a graph of the members. At scale [Infinity]() the family is <code>[ArcheInfiniteLine]()[*germ*]</code> and is read as such.

The simple-path family [ArcheDeformation]() also has a `"CountsByExcess"` reading, an association giving the exact count at each requested excess, including zeros. Its `"Graph"` is a single directed acyclic graph of elapsed-step and path-history states with a terminal state. Source-to-terminal paths encode members; counts and projected substrate densities do not require listing them. `All` returns the graph, cardinality, counts by excess, lengths, both densities, support subgraph and two support measures. Reaching the family's `"MaxStates"` leaves these measurements unevaluated, without returning a partial count.

The forward-walk family [ArcheForwardDeformation]() has graph, cardinality, length and density readings. Its graphs use position states {*step*, *vertex*}; dynamic programming counts their paths without enumerating walks. The densities project to substrate vertices and directed edges, counting every visit and traversal over all members, including repetitions. The length reading is a scalar for one attainable length, otherwise a list. Support and region measures are read from these projected densities.

## Basic Examples

A segment from the centre to a vertex at distance 4: its cardinality, length and two measures:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
    {seg = ArcheSegment[a, RandomArchePoint[g, ArcheShell[a, 4], RandomSeeding -> 1]]},
    {props = {"Cardinality", "Length", "CountingMeasure", "RiemannianMeasure"}},
    ArcheSubstrateHighlight[g, {seg}, PlotLabel -> Values @ ArcheMeasurement[g, seg, props]]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

A ball, a band and a tube, each with its interior drawn over it. The counting measure counts the region, the Riemannian measure its interior:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {seg = ArcheSegment[c, RandomArchePoint[g, ArcheShell[c, 4], RandomSeeding -> 1]]},
  GraphicsRow @ Table[
    ArcheSubstrateHighlight[g, {region, ArcheInterior[g, region]},
      PlotLabel -> Values @ ArcheMeasurement[g, region, {"CountingMeasure", "RiemannianMeasure"}]],
    {region, {ArcheBall[c, 3], ArcheShell[c, {2, 3}], ArcheTube[seg, 1]}}]]
```

The vertex density and the edge density of a segment:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {seg = ArcheSegment[a, RandomArchePoint[g, ArcheShell[a, 5], RandomSeeding -> 1]]},
  GraphicsRow[{ArcheSubstrateHighlight[g, {ArcheMeasurement[g, seg, "VertexDensity"]}],
    ArcheSubstrateHighlight[g, {ArcheMeasurement[g, seg, "EdgeDensity"]}]}]]
```

## Scope

`All` gives every property the object has. A segment has a graph and a length, a ball does not:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  Keys @ ArcheMeasurement[g, #, All] & /@ {ArcheSegment[c, 49], ArcheBall[c, 3]}]
```

A list of objects is measured object by object. The volume profile of the ball on the square grid, *2r² + 2r + 1*:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Medium"]}, {c = First @ GraphCenter[g]},
  ArcheMeasurement[g, Table[ArcheBall[c, r], {r, 0, 6}], "CountingMeasure"]]
```

A segment cut by a ball. The density of the intersection is the product of the densities:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {seg = ArcheSegment[a, RandomArchePoint[g, ArcheShell[a, 5], RandomSeeding -> 1]]},
  {cut = ArcheMeasurement[g, ArcheIntersection[seg, ArcheBall[a, 2]], "VertexDensity"]},
  GraphicsRow[{ArcheSubstrateHighlight[g, {ArcheBall[a, 2], seg}], ArcheSubstrateHighlight[g, {cut}]}]]
```

Five shortest paths and the sum of their densities:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 6], RandomSeeding -> 1]},
  {walks = RandomArcheSegment[g, a, b, 5, RandomSeeding -> 1]},
  ArcheSubstrateHighlight[g, {ArcheMeasurement[g, walks, "VertexDensity"]}, ImageSize -> Medium]]
```

## Properties and Relations

The tube about a segment on the square grid, against *(a + 1)(b + 1) + 2s(a + b + 2) + 2s(s − 1)* with *a* = 3, *b* = 2:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Medium", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {xy = AssociationThread[VertexList[g], GraphEmbedding[g]]},
  {b = First @ Keys @ Select[xy, # - xy[c] == {3, 2} &]},
  ArcheMeasurement[g, Table[ArcheTube[ArcheSegment[c, b], s], {s, 0, 5}], "CountingMeasure"] ==
    Table[12 + 14 s + 2 s (s - 1), {s, 0, 5}]]
```

The Riemannian measure of the ball of radius *r* minus the counting measure of the ball of radius *r − 1*. It is 0 on the grid; on the mesh the dead ends of the outer layer add to the interior:

```wl
ListLinePlot[
  Table[With[{g = ArcheSubstrate[name, "Medium"]}, {c = First @ GraphCenter[g]},
    Table[ArcheMeasurement[g, ArcheBall[c, r], "RiemannianMeasure"] - ArcheMeasurement[g, ArcheBall[c, r - 1], "CountingMeasure"],
      {r, 7}]],
    {name, {"SquareGridGraph", "SquareMeshGraph"}}],
  PlotMarkers -> Automatic, PlotLegends -> {"SquareGridGraph", "SquareMeshGraph"}]
```

The two measures are the sizes of the support and of its interior:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small"]}, {ball = ArcheBall[First @ GraphCenter[g], 3]},
  {support = Keys @ ArcheMeasurement[g, ball, "VertexDensity"]},
  {Length @ support, Length @ ArcheInterior[g, support]} ==
    Values @ ArcheMeasurement[g, ball, {"CountingMeasure", "RiemannianMeasure"}]]
```

A vertex list is one set. The ball of radius 2 given as its vertex list has the measures of the ball:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {support = Keys @ ArcheMeasurement[g, ArcheBall[c, 2], "VertexDensity"]},
  ArcheMeasurement[g, support, {"CountingMeasure", "RiemannianMeasure"}] ===
    ArcheMeasurement[g, ArcheBall[c, 2], {"CountingMeasure", "RiemannianMeasure"}]]
```

## Possible Issues

A shell of the square grid has no two adjacent vertices, so it carries no circle. The band of radii 3 and 4 carries one:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    ArcheSubstrateHighlight[g, {ArcheShell[c, band], ArcheCircle[c, band]},
      PlotLabel -> ArcheMeasurement[g, ArcheCircle[c, band], "Cardinality"]]],
  {band, {3, {3, 4}}}]
```
