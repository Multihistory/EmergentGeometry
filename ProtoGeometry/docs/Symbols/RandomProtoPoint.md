---
Template: Symbol
Name: RandomProtoPoint
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/RandomProtoPoint
Keywords: [point, random point, region, ball, shell, pairwise distance, centre, periphery]
SeeAlso: [ProtoPoint, ProtoBall, ProtoShell, ProtoMeasurement, FindClosestProtoPoint, GraphCenter]
RelatedGuides: [EuclideanProtoGeometry]
---

## Usage

<code>[RandomProtoPoint]()[*g*]</code> gives a random vertex of the graph *g*.

<code>[RandomProtoPoint]()[*g*, *n*]</code> gives a list of *n* distinct random vertices of *g*.

<code>[RandomProtoPoint]()[*g*, *reg*]</code> gives a random vertex of the region *reg*.

<code>[RandomProtoPoint]()[*g*, *reg*, *n*]</code> gives a list of *n* distinct random vertices of *reg*.

## Details & Options

[RandomProtoPoint]() is the graph analogue of [RandomPoint](). Its points are vertices, drawn uniformly from the region when no condition is given.

A region is a set of vertices, given as:

| Region | Vertices |
|---|---|
| `{v1, v2, …}` | the listed vertices |
| `<\|v -> m, …\|>` | the support of the density |
| <code>[ProtoBall]()[*c*, *r*]</code>, <code>[ProtoShell]()[*c*, *r*]</code>, <code>[ProtoSegment]()[*a*, *b*]</code>, … | the vertices of the object |
| <code>[ProtoUnion]()[*reg1*, *reg2*]</code>, <code>[ProtoIntersection]()[*reg1*, *reg2*]</code> | the union, the intersection |
| <code>[ProtoPoint]()[*v*]</code>, <code>[ProtoPoint]()[]</code> | the vertex *v*; every vertex |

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
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]},
    ProtoSubstrateHighlight[g, {RandomProtoPoint[g, 5, RandomSeeding -> 1]}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

A region says where the points may lie. Three points at distance 4 from the centre:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    ProtoSubstrateHighlight[g, {ProtoShell[c, 4], RandomProtoPoint[g, ProtoShell[c, 4], 3, RandomSeeding -> 1], c}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

Three points on the circle of radius 4, pairwise as far apart as possible. On the grid they are 8 apart, twice the radius; in the plane the side of such a triangle is √3 times the radius:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {corners = RandomProtoPoint[g, ProtoShell[c, 4], 3, "PairwiseDistance" -> "Max", RandomSeeding -> 1]},
  ProtoSubstrateHighlight[g, {ProtoShell[c, 4], corners}, PlotLabel -> (GraphDistance[g, ##] & @@@ Subsets[corners, {2}]), ImageSize -> Medium]]
```

## Scope

Points from a ball, a band and a segment:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[c, 6], RandomSeeding -> 1]},
  GraphicsRow @ Table[
    ProtoSubstrateHighlight[g, {region, RandomProtoPoint[g, region, 4, RandomSeeding -> 1]}],
    {region, {ProtoBall[c, 2], ProtoShell[c, {3, 4}], ProtoSegment[c, b]}}]]
```

The points at distance 4 from both *a* and *b*, the intersection of two circles. They are the apexes of the equilateral triangles on *ab*, as in Euclid I.1:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
    {b = RandomProtoPoint[g, ProtoShell[a, 4], RandomSeeding -> 1]},
    {apex = RandomProtoPoint[g, ProtoIntersection[ProtoShell[a, 4], ProtoShell[b, 4]], All]},
    ProtoSubstrateHighlight[g, {ProtoShell[a, 4], ProtoShell[b, 4], apex}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

A vertex list is a region. Points outside the ball of radius 4:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {outside = Complement[VertexList[g], Keys @ ProtoMeasurement[g, ProtoBall[c, 4], "VertexDensity"]]},
  ProtoSubstrateHighlight[g, {outside, RandomProtoPoint[g, outside, 5, RandomSeeding -> 1]}, ImageSize -> Medium]]
```

## Options

### PairwiseDistance

Three points pairwise at distance 4, joined by segments into an equilateral triangle:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]},
    {triple = RandomProtoPoint[g, 3, "PairwiseDistance" -> 4, RandomSeeding -> 1]},
    ProtoSubstrateHighlight[g, {ProtoSegment @@ Append[triple, First @ triple], triple}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

`"Spread"` makes the pairwise distances as equal as possible. Three points of the circle of radius 3 on the mesh:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {triple = RandomProtoPoint[g, ProtoShell[c, 3], 3, "PairwiseDistance" -> "Spread", RandomSeeding -> 1]},
  ProtoSubstrateHighlight[g, {ProtoShell[c, 3], triple}, PlotLabel -> (GraphDistance[g, ##] & @@@ Subsets[triple, {2}]), ImageSize -> Medium]]
```

### RandomSeeding

A fixed seed gives the same draw whatever [SeedRandom]() has set:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]},
  Table[SeedRandom[k]; RandomProtoPoint[g, 3, RandomSeeding -> 7], {k, 3}]]
```

## Properties and Relations

<code>[RandomProtoPoint]()[*g*, *reg*, All]</code> is the vertex set of the region:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small"]}, {c = First @ GraphCenter[g]},
  Sort @ RandomProtoPoint[g, ProtoShell[c, 3], All] === Keys @ ProtoMeasurement[g, ProtoShell[c, 3], "VertexDensity"]]
```

## Possible Issues

A bare integer is a count, not a vertex. The vertex 5 is the region `{5}`:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]},
  {RandomProtoPoint[g, 5, RandomSeeding -> 1], RandomProtoPoint[g, {5}]}]
```

Without a fixed seed every call draws afresh, even after [SeedRandom]():

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]},
  Table[SeedRandom[1]; RandomProtoPoint[g, 3], {2}]]
```

A region with fewer vertices than the count gives `{}`; `UpTo` gives what there is:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]},
  {RandomProtoPoint[g, {}], RandomProtoPoint[g, {2, 3}, 3], RandomProtoPoint[g, {2, 3}, UpTo[3]]}]
```
