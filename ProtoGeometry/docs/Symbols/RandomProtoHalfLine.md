---
Template: Symbol
Name: RandomProtoHalfLine
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/RandomProtoHalfLine
Keywords: [ray, half-line, direction, pencil, Euclid Postulate 2]
SeeAlso: [ProtoHalfLine, ProtoHalfLineQ, RayGraph, RandomProtoInfiniteLine, RandomProtoSegment]
RelatedGuides: [EuclideanProtoGeometry]
---

## Usage

<code>[RandomProtoHalfLine]()[*g*, *p*, *q*]</code> gives a random ray from *p* through *q* in *g*, as a vertex list.

<code>[RandomProtoHalfLine]()[*g*, *p*, *q*, *n*]</code> gives a list of *n* distinct rays from *p* through *q*.

<code>[RandomProtoHalfLine]()[*g*, [ProtoHalfLine]()[*p*, *q*]]</code> gives a member of the half-line, every ray with the same probability.

<code>[RandomProtoHalfLine]()[*g*, [ProtoHalfLine]()[*p*, *q*], *n*]</code> gives a list of *n* distinct members.

## Details & Options

A ray from *p* through *q* is a shortest path *p = v₀, …, q, …, vₖ = e* with *d(p, e) = k* that no edge prolongs: no neighbour of *e* is farther from *p* than *e*. The predicate is [ProtoHalfLineQ]().

The rays of a direction end at different distances. On a finite substrate they end on the rim.

<code>[RandomProtoHalfLine]()[*g*, *p*, *p*, All]</code> is the pencil at *p*: all maximal shortest paths from *p*, the graph analogue of the sphere of directions.

With vertex arguments the ray is a random shortest path to *q*, prolonged one random outward step at a time. This draw is not uniform over the rays. The [ProtoHalfLine]() form draws uniformly.

The count *n* can be `n`, `UpTo[n]` or `All`. A count above the number of rays gives `{}`.

Options:

| Option | Default | Values |
|---|---|---|
| `"NextVertexFunction"` | `Automatic` | `Automatic` random; `Identity` the first rays in vertex order |
| [RandomSeeding]() | `Automatic` | an integer or a string for a reproducible draw; `Inherited` to draw from the current random state |

Corresponding notions in the classical axiom systems:

| System | Name | Statement |
|---|---|---|
| Euclid | Postulate 2 | To produce a finite straight line continuously; the ray is the one-sided production. |
| Hilbert | Group II | Rays are defined from betweenness on a line. |
| Tarski | A4, segment construction | A segment can be laid off from a point in a given direction. |
| Birkhoff | Ruler postulate | A ray is a half-open coordinate interval on a line. |

## Basic Examples

A random ray from the centre through a vertex at distance 2, on the square grid and on the square mesh:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {p = First @ GraphCenter[g]},
    {q = RandomProtoPoint[g, ProtoShell[p, 2], RandomSeeding -> 1]},
    ProtoSubstrateHighlight[g, {ProtoWalk[RandomProtoHalfLine[g, p, q, RandomSeeding -> 1]], p, q}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

Three rays of the same direction. They end at different distances from *p*:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {p = First @ GraphCenter[g]},
  {q = RandomProtoPoint[g, ProtoShell[p, 2], RandomSeeding -> 1]},
  GraphicsRow @ Table[ProtoSubstrateHighlight[g, {ProtoWalk[ray], p, q}, PlotLabel -> Length[ray] - 1],
    {ray, RandomProtoHalfLine[g, ProtoHalfLine[p, q], 3, RandomSeeding -> 2]}]]
```

`All` gives every ray. There are 140 on the grid, the cardinality of the half-line:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {p = First @ GraphCenter[g]},
  {q = RandomProtoPoint[g, ProtoShell[p, 2], RandomSeeding -> 1]},
  {Length @ RandomProtoHalfLine[g, p, q, All], ProtoMeasurement[g, ProtoHalfLine[p, q], "Cardinality"]}]
```

## Scope

The pencil at the centre of the mesh: the ends of all its rays, and their number:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {p = First @ GraphCenter[g]},
  {rays = RandomProtoHalfLine[g, p, p, All]},
  ProtoSubstrateHighlight[g, {Union[Last /@ rays], p}, PlotLabel -> Length[rays], ImageSize -> Medium]]
```

## Options

### NextVertexFunction

`Identity` gives the rays in a fixed order:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {p = First @ GraphCenter[g]},
  {q = RandomProtoPoint[g, ProtoShell[p, 2], RandomSeeding -> 1]},
  RandomProtoHalfLine[g, p, q, 2, "NextVertexFunction" -> Identity]]
```

## Properties and Relations

Every ray satisfies [ProtoHalfLineQ](), and the distance from *p* grows by one at each step:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small"]}, {p = First @ GraphCenter[g]},
  {q = RandomProtoPoint[g, ProtoShell[p, 2], RandomSeeding -> 2]}, {rays = RandomProtoHalfLine[g, p, q, All]},
  {ProtoHalfLineQ[g, rays], AllTrue[rays, GraphDistance[g, p, #] & /@ # == Range[0, Length[#] - 1] &]}]
```

The rays are the paths of the [RayGraph]() from *p* to a sink:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small"]}, {p = First @ GraphCenter[g]},
  {q = RandomProtoPoint[g, ProtoShell[p, 2], RandomSeeding -> 2]}, {dag = RayGraph[g, p, q]},
  Sort @ RandomProtoHalfLine[g, p, q, All] ===
    Sort @ Catenate[FindPath[dag, p, #, Infinity, All] & /@ Select[VertexList[dag], VertexOutDegree[dag, #] == 0 &]]]
```

## Possible Issues

The vertex form is not a uniform draw. The frequencies of the 12 rays in 1200 draws, with vertex arguments and with the [ProtoHalfLine]() token:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small"]}, {p = First @ GraphCenter[g]},
  {q = RandomProtoPoint[g, ProtoShell[p, 2], RandomSeeding -> 2]}, {rays = RandomProtoHalfLine[g, p, q, All]},
  ListPlot[{Lookup[Counts @ Table[RandomProtoHalfLine[g, p, q, RandomSeeding -> k], {k, 1200}], rays, 0],
    Lookup[Counts @ Table[RandomProtoHalfLine[g, ProtoHalfLine[p, q], RandomSeeding -> k], {k, 1200}], rays, 0]},
    Filling -> Axis, PlotRange -> {0, All}, PlotLegends -> {"vertices", "ProtoHalfLine"}]]
```
