---
Template: Symbol
Name: ArchePerpendicularQ
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArchePerpendicularQ
Keywords: [perpendicular, right angle, projection, foot, tolerance]
SeeAlso: [FindArchePerpendicular, ArcheParallelQ, ArcheAngle, ArcheEqualQ, ArcheInfiniteLineQ]
RelatedGuides: [Experimental]
---

## Usage

<code>[ArchePerpendicularQ]()[*g*, *l1*, *l2*]</code> tests whether the lines *l1* and *l2* of *g* meet in exactly one vertex and are perpendicular there.

## Details & Options

With the default method, *l1* and *l2* are perpendicular at their common vertex when the feet of the perpendiculars from the vertices of each line onto the other lie in *l1 ∩ l2*. A foot of *x* on a line is a centre vertex, along the line, of two vertices of the line at equal distance from *x* (two when the piece between them has an even number of vertices), or the nearest vertex of the line to *x* when it is unique.

Perpendicular lines meet in exactly one vertex. Lines that do not meet, or share two or more vertices, are not perpendicular under any method; in particular a line is not perpendicular to itself.

There is no single right angle on a graph. The methods are not equivalent:

| Method | Perpendicular when |
|---|---|
| `"Projection"` (default) | the feet lie in the intersection |
| `"Coordinate"` | the feet are balanced about the meeting point, measured along each line |
| `"Arclength"` | the four angles at the meeting point are equal, each measured as a detour around a ball, infinite when the ball cuts every detour |
| `"Alexandrov"` | the four comparison angles at the meeting point are equal |

Sub-options go inside the method: `{"Projection", "Equality" -> e}` compares the feet with the intersection by [ArcheEqualQ](), with `e` one of `"Subset"` (default), `"Set"`, `"Multiset"`, `"Diffuse"`, `"Overlap"`; `{"Coordinate", "ZeroTest" -> z}`; `{"Arclength", "Tolerance" -> t}` and `{"Alexandrov", "Tolerance" -> t, "Curvature" -> k}`, with *t* in radians.

| Option | Default | Values |
|---|---|---|
| [Method]() | `"Projection"` | a method or `{method, subopts}` |
| `"Radius"` | `All` | *r*: test only within distance *r* of the meeting point |

The default test is strict: a perpendicular built by [FindArchePerpendicular]() as in Euclid I.12 generally fails it, and `"Equality" -> "Overlap"` accepts it when it meets the line in one vertex.

Corresponding notions in the classical axiom systems:

| System | Name | Statement |
|---|---|---|
| Euclid | Definition I.10 | A line standing on a line makes the adjacent angles equal; each is right. |
| Euclid | Postulate 4 | All right angles are equal. |

## Basic Examples

The row and the column through the centre of the square grid are perpendicular; the row and a staircase through the centre are not:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]},
  {vertexAt = AssociationThread[Round @ GraphEmbedding[g], VertexList[g]]},
  {row = vertexAt /@ Table[{x, 5}, {x, 10}], column = vertexAt /@ Table[{5, y}, {y, 10}],
   stairs = vertexAt /@ Catenate @ Table[{{k, k + 1}, {k + 1, k + 1}}, {k, 8}]},
  GraphicsRow @ Table[
    ArcheSubstrateHighlight[g, {ArcheWalk[row], ArcheWalk[l]}, PlotLabel -> ArchePerpendicularQ[g, row, l]],
    {l, {column, stairs}}]]
```

A perpendicular from a vertex to a line through the centre, constructed by [FindArchePerpendicular](). On the grid it shares two vertices with the line, and no test accepts it; on the mesh the default test rejects it and the `"Overlap"` equality accepts it:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {a = RandomArchePoint[g, ArcheShell[c, 3], RandomSeeding -> 1]},
    {l1 = RandomArcheInfiniteLine[g, c, a, RandomSeeding -> 1]},
    {p = RandomArchePoint[g, Complement[RandomArchePoint[g, ArcheShell[c, 2], All], l1], RandomSeeding -> 1]},
    {l2 = VertexList @ First @ FindArchePerpendicular[g, l1, p, 1, "Radius" -> 3]},
    ArcheSubstrateHighlight[g, {ArcheWalk[l1], ArcheWalk[l2], p},
      PlotLabel -> {ArchePerpendicularQ[g, l1, l2],
        ArchePerpendicularQ[g, l1, l2, Method -> {"Projection", "Equality" -> "Overlap"}]}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

## Options

### Method

The four methods on the constructed perpendicular of the mesh. Only the `"Overlap"` equality accepts it:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {a = RandomArchePoint[g, ArcheShell[c, 3], RandomSeeding -> 1]},
  {l1 = RandomArcheInfiniteLine[g, c, a, RandomSeeding -> 1]},
  {p = RandomArchePoint[g, Complement[RandomArchePoint[g, ArcheShell[c, 2], All], l1], RandomSeeding -> 1]},
  {l2 = VertexList @ First @ FindArchePerpendicular[g, l1, p, 1, "Radius" -> 3]},
  AssociationMap[ArchePerpendicularQ[g, l1, l2, Method -> #] &,
    {"Projection", {"Projection", "Equality" -> "Overlap"}, "Coordinate", "Arclength", "Alexandrov"}]]
```

## Properties and Relations

Of all perpendiculars [FindArchePerpendicular]() constructs within distance 3 of the vertex, the number constructed, the number the default test accepts, the number `"Overlap"` accepts and the number that meet the line in one vertex:

```wl
Table[
  With[{g = ArcheSubstrate[name, "Small"]}, {c = First @ GraphCenter[g]},
    {a = RandomArchePoint[g, ArcheShell[c, 3], RandomSeeding -> 1]},
    {l1 = RandomArcheInfiniteLine[g, c, a, RandomSeeding -> 1]},
    {p = RandomArchePoint[g, Complement[RandomArchePoint[g, ArcheShell[c, 2], All], l1], RandomSeeding -> 1]},
    {perps = VertexList /@ FindArchePerpendicular[g, l1, p, All, "Radius" -> 3]},
    {Length[perps], Count[ArchePerpendicularQ[g, l1, #] & /@ perps, True],
     Count[ArchePerpendicularQ[g, l1, #, Method -> {"Projection", "Equality" -> "Overlap"}] & /@ perps, True],
     Count[perps, l_ /; Length[Intersection[l1, l]] == 1]}],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

A line is not perpendicular to itself, and lines that do not meet are never perpendicular:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]},
  {vertexAt = AssociationThread[Round @ GraphEmbedding[g], VertexList[g]]},
  {row = vertexAt /@ Table[{x, 5}, {x, 10}], other = vertexAt /@ Table[{x, 7}, {x, 10}]},
  {ArchePerpendicularQ[g, row, row], ArchePerpendicularQ[g, row, other]}]
```
