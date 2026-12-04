---
Template: Symbol
Name: ArcheHalfLineQ
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheHalfLineQ
Keywords: [ray, half-line, shortest path, inextensible, predicate]
SeeAlso: [ArcheHalfLine, RandomArcheHalfLine, ArcheSegmentQ, ArcheInfiniteLineQ]
RelatedGuides: [Experimental]
---

## Usage

<code>[ArcheHalfLineQ]()[*g*, *ray*]</code> tests whether the vertex list *ray* is a ray in *g*: a shortest path from its first vertex that cannot be prolonged past its last.

<code>[ArcheHalfLineQ]()[*g*, {*ray₁*, *ray₂*, …}]</code> tests every ray of a list.

## Details & Options

A ray *v₀, …, vₖ* is a shortest path, *k = d(v₀, vₖ)*, such that no neighbour of *vₖ* lies at distance *k* + 1 from *v₀*.

Only the far end must be inextensible. The origin is an end by choice, so a ray can start anywhere. A line ([ArcheInfiniteLineQ]()) is inextensible at both ends, and is a ray from either end.

A list of fewer than two vertices is not a ray. A walk graph, such as a directed path graph, is read as its walks.

## Basic Examples

A ray from the centre through a vertex at distance 2. Without its last vertex it can be prolonged, and read backwards it ends at the centre, which can be prolonged too:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {ray = RandomArcheHalfLine[g, c, RandomArchePoint[g, ArcheShell[c, 2], RandomSeeding -> 1], RandomSeeding -> 1]},
    ArcheSubstrateHighlight[g, {ray, c},
      PlotLabel -> {ArcheHalfLineQ[g, ray], ArcheHalfLineQ[g, Most @ ray], ArcheHalfLineQ[g, Reverse @ ray]}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

## Scope

A list of rays is tested as a whole. All 140 rays from the centre of the grid through a vertex at distance 2:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {rays = RandomArcheHalfLine[g, c, RandomArchePoint[g, ArcheShell[c, 2], RandomSeeding -> 1], All]},
  {Length[rays], ArcheHalfLineQ[g, rays]}]
```

## Properties and Relations

A line is a ray from either end; a ray need not be a line:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {q = RandomArchePoint[g, ArcheShell[c, 2], RandomSeeding -> 1]},
  {line = RandomArcheInfiniteLine[g, c, q, RandomSeeding -> 1], ray = RandomArcheHalfLine[g, c, q, RandomSeeding -> 1]},
  {ArcheHalfLineQ[g, line], ArcheHalfLineQ[g, Reverse @ line], ArcheInfiniteLineQ[g, ray]}]
```

## Possible Issues

A single vertex is not a ray, and a walk round a cycle is not a shortest path:

```wl
{ArcheHalfLineQ[PathGraph[Range[5]], {5}], ArcheHalfLineQ[CycleGraph[6], {1, 2, 3, 4, 5, 6}]}
```
