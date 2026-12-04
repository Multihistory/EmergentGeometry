---
Template: Symbol
Name: ArcheEllipse
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheEllipse
Keywords: [ellipse, foci, distance sum, separating cycle, conic, symbolic object]
SeeAlso: [RandomArcheEllipse, ArcheEllipseQ, ArcheMeasurement, ArcheCircle, ArcheQuadric, RandomArchePoint]
---

## Usage

<code>[ArcheEllipse]()[{*p*, *q*}, *s*]</code> is the ellipse with foci *p* and *q* and distance sum *s*: the shortest cycles on the level set *d(p, v) + d(q, v) = s* that separate its inside from its outside.

<code>[ArcheEllipse]()[{*p*, *q*}, {*s1*, *s2*}]</code> is the ellipse on the band *s1 ≤ d(p, v) + d(q, v) ≤ s2*.

## Details & Options

The band is *E = {v : s₁ ≤ d(p, v) + d(q, v) ≤ s₂}*. A member of the ellipse is a cycle of the subgraph induced on *E*. By default it must separate a vertex with sum below *s₁* from a vertex with sum above *s₂*, and only the shortest such cycles count.

[ArcheEllipse]() is a symbolic object: [RandomArcheEllipse]() draws its members as directed cycle graphs, [ArcheMeasurement]() reads `"VertexDensity"` and `"EdgeDensity"`, the number of members through each vertex and each edge, and `"Cardinality"`, their number, and [RandomArchePoint]() reads it as the region of their vertices.

In the plane every level is a closed curve. On a graph an exact level often carries no separating cycle, and a band of width 1 or 2 does.

With equal foci, <code>[ArcheEllipse]()[{*c*, *c*}, 2*r*]</code> is the circle <code>[ArcheCircle]()[*c*, *r*]</code>.

Options, given inside the head:

| Option | Default | Values |
|---|---|---|
| [Properties]() | `{"Separating", "Shortest"}` | any subset; `{}` keeps every cycle of the band |

## Basic Examples

The ellipse on the band of sums 6 to 8, with the centre and a point at distance 2 as foci, drawn with all its members:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {q = RandomArchePoint[g, ArcheShell[c, 2], RandomSeeding -> 1]},
    ArcheSubstrateHighlight[g, {ArcheEllipse[{c, q}, {6, 8}], c, q}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

The number of members for the level 6 and the bands {6, 7} and {6, 8}. The exact level carries none:

```wl
Table[
  With[{g = ArcheSubstrate[name, "Small"]}, {c = First @ GraphCenter[g]},
    {q = RandomArchePoint[g, ArcheShell[c, 2], RandomSeeding -> 1]},
    Table[ArcheMeasurement[g, ArcheEllipse[{c, q}, s], "Cardinality"], {s, {6, {6, 7}, {6, 8}}}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

## Properties and Relations

With equal foci and sum *2r* the ellipse is the circle of radius *r*:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small"]}, {c = First @ GraphCenter[g]},
  Sort[Sort @* VertexList /@ RandomArcheEllipse[g, ArcheEllipse[{c, c}, 6], All]] ==
    Sort[Sort /@ RandomArcheCircle[g, ArcheCircle[c, 3], All]]]
```

Without the separating condition the whole cycle graph is an ellipse for antipodal foci, every vertex having sum 3:

```wl
RandomArcheEllipse[CycleGraph[6], ArcheEllipse[{1, 4}, 3, Properties -> {}], All]
```
