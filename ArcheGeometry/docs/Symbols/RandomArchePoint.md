---
Template: Symbol
Name: RandomArchePoint
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/RandomArchePoint
Keywords: [point, random point, region, ball, shell, pairwise distance, centre, periphery]
SeeAlso: [ArchePoint, ArcheBall, ArcheShell, ArcheMeasurement, FindClosestArchePoint, GraphCenter]
RelatedGuides: [EuclideanArcheGeometry]
---

## Usage

<code>[RandomArchePoint]()[*g*]</code> gives a random vertex of the graph *g*.

<code>[RandomArchePoint]()[*g*, *n*]</code> gives a list of *n* distinct random vertices of *g*.

<code>[RandomArchePoint]()[*g*, *reg*]</code> gives a random vertex of the region *reg*.

<code>[RandomArchePoint]()[*g*, *reg*, *n*]</code> gives a list of *n* distinct random vertices of *reg*.

## Details & Options

[RandomArchePoint]() is the graph analogue of [RandomPoint](). Its points are vertices, drawn uniformly from the region when no condition is given.

A region is a set of vertices, given as:

| Region | Vertices |
|---|---|
| `{v1, v2, …}` | the listed vertices |
| `<\|v -> m, …\|>` | the support of the density |
| <code>[ArcheBall]()[*c*, *r*]</code>, <code>[ArcheShell]()[*c*, *r*]</code>, <code>[ArcheSegment]()[*a*, *b*]</code>, … | the vertices of the object |
| <code>[ArcheUnion]()[*reg1*, *reg2*]</code>, <code>[ArcheIntersection]()[*reg1*, *reg2*]</code> | the union, the intersection |
| <code>[ArchePoint]()[*v*]</code>, <code>[ArchePoint]()[]</code> | the vertex *v*; every vertex |

A single vertex is the region `{v}`. A bare integer is a count.

The count *n* can be `n`, `UpTo[n]` or `All`. An empty region, or a region with fewer than *n* vertices, gives `{}`.

`"PairwiseDistance"` is a condition on the whole tuple, not on one point:

| Value | The *n* points are |
|---|---|
| *d* | pairwise at distance *d* |
| {*dMin*, *dMax*} | pairwise at distance between *dMin* and *dMax* |
| `"Max"` | pairwise as far apart as the region allows |
| `"Spread"` | pairwise at distances as equal as possible |

When no tuple meets the condition, the result is `{}`.

Options:

| Option | Default | Values |
|---|---|---|
| `"PairwiseDistance"` | `None` | *d*, {*dMin*, *dMax*}, `"Max"`, `"Spread"` |
| `"MaxCliques"` | `All` | the number of candidate tuples searched under `"PairwiseDistance"` |
| `"NextVertexFunction"` | `Automatic` | `Identity` takes the first vertices of the region instead of random ones |
| [RandomSeeding]() | `Automatic` | an integer or a string for a reproducible draw; `Inherited` or `None` to draw from the current random state |

With the default `RandomSeeding -> Automatic` every call draws afresh, and [SeedRandom]() does not fix the result.

## Basic Examples

Five random points on the square grid and on the square mesh:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]},
    ArcheSubstrateHighlight[g, {RandomArchePoint[g, 5, RandomSeeding -> 1]}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

A region says where the points may lie. Three points at distance 4 from the centre:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    ArcheSubstrateHighlight[g, {ArcheShell[c, 4], RandomArchePoint[g, ArcheShell[c, 4], 3, RandomSeeding -> 1], c}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

Three points on the circle of radius 4, pairwise as far apart as possible. On the grid they are 8 apart, twice the radius; in the plane the side of such a triangle is √3 times the radius:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {corners = RandomArchePoint[g, ArcheShell[c, 4], 3, "PairwiseDistance" -> "Max", RandomSeeding -> 1]},
  ArcheSubstrateHighlight[g, {ArcheShell[c, 4], corners}, PlotLabel -> (GraphDistance[g, ##] & @@@ Subsets[corners, {2}]), ImageSize -> Medium]]
```

## Scope

Points from a ball, a band and a segment:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[c, 6], RandomSeeding -> 1]},
  GraphicsRow @ Table[
    ArcheSubstrateHighlight[g, {region, RandomArchePoint[g, region, 4, RandomSeeding -> 1]}],
    {region, {ArcheBall[c, 2], ArcheShell[c, {3, 4}], ArcheSegment[c, b]}}]]
```

The points at distance 4 from both *a* and *b*, the intersection of two circles. They are the apexes of the equilateral triangles on *ab*, as in Euclid I.1:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
    {b = RandomArchePoint[g, ArcheShell[a, 4], RandomSeeding -> 1]},
    {apex = RandomArchePoint[g, ArcheIntersection[ArcheShell[a, 4], ArcheShell[b, 4]], All]},
    ArcheSubstrateHighlight[g, {ArcheShell[a, 4], ArcheShell[b, 4], apex}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

A vertex list is a region. Points outside the ball of radius 4:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {outside = Complement[VertexList[g], Keys @ ArcheMeasurement[g, ArcheBall[c, 4], "VertexDensity"]]},
  ArcheSubstrateHighlight[g, {outside, RandomArchePoint[g, outside, 5, RandomSeeding -> 1]}, ImageSize -> Medium]]
```

## Options

### PairwiseDistance

Three points pairwise at distance 4, joined by segments into an equilateral triangle:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]},
    {triple = RandomArchePoint[g, 3, "PairwiseDistance" -> 4, RandomSeeding -> 1]},
    ArcheSubstrateHighlight[g, {ArcheSegment @@ Append[triple, First @ triple], triple}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

`"Spread"` makes the pairwise distances as equal as possible. Three points of the circle of radius 3 on the mesh:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {triple = RandomArchePoint[g, ArcheShell[c, 3], 3, "PairwiseDistance" -> "Spread", RandomSeeding -> 1]},
  ArcheSubstrateHighlight[g, {ArcheShell[c, 3], triple}, PlotLabel -> (GraphDistance[g, ##] & @@@ Subsets[triple, {2}]), ImageSize -> Medium]]
```

### RandomSeeding

A fixed seed gives the same draw whatever [SeedRandom]() has set:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]},
  Table[SeedRandom[k]; RandomArchePoint[g, 3, RandomSeeding -> 7], {k, 3}]]
```

## Properties and Relations

<code>[RandomArchePoint]()[*g*, *reg*, All]</code> is the vertex set of the region:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small"]}, {c = First @ GraphCenter[g]},
  Sort @ RandomArchePoint[g, ArcheShell[c, 3], All] === Keys @ ArcheMeasurement[g, ArcheShell[c, 3], "VertexDensity"]]
```

## Possible Issues

A bare integer is a count, not a vertex. The vertex 5 is the region `{5}`:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]},
  {RandomArchePoint[g, 5, RandomSeeding -> 1], RandomArchePoint[g, {5}]}]
```

Without a fixed seed every call draws afresh, even after [SeedRandom]():

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]},
  Table[SeedRandom[1]; RandomArchePoint[g, 3], {2}]]
```

A region with fewer vertices than the count gives `{}`; `UpTo` gives what there is:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]},
  {RandomArchePoint[g, {}], RandomArchePoint[g, {2, 3}, 3], RandomArchePoint[g, {2, 3}, UpTo[3]]}]
```
