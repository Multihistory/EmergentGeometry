---
Template: Symbol
Name: FindProtoOrthogonalRays
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/FindProtoOrthogonalRays
Keywords: [orthogonal frame, perpendicular rays, projection test, clique, vertex list]
SeeAlso: [FindProtoOrthogonalAxes, OrthogonalCoordinates, RandomProtoHalfLine, RandomProtoInfiniteLine, ProtoPerpendicularQ, FindProtoSpanningAxes]
RelatedGuides: [RiemannianProtoGeometry]
---

## Usage

<code>[FindProtoOrthogonalRays]()[*g*, *c*, *len*]</code> gives a maximal set of mutually perpendicular rays from the vertex *c*, each a vertex list starting at *c*, the straightest set first.

<code>[FindProtoOrthogonalRays]()[*g*, *c*, *len*, *n*]</code> gives a list of *n* such sets.

## Details & Options

A ray at *c* is a shortest path from *c* with a length in *len*, maximal: its last vertex has no neighbour that prolongs it to a longer shortest path from *c* within *len*.

Two rays are perpendicular by the test of [FindProtoOrthogonalAxes](): *d(v, w) > max(d(c, v), d(c, w))* for all *v* on one and *w* on the other, both different from *c*.

The test cannot tell a right angle from a straight one, so a ray and its opposite pass it. The frame of the *d*-dimensional grid is *2d* rays, each direction with its negative.

At a path endpoint there is a ray and no axis. Two edges at *c* are perpendicular rays of length 1 exactly when their ends are not adjacent; at the centre of a star all edges are.

*len* is `All`, *k*, `UpTo[k]` or {*min*, *max*}. The count *n* can be `n`, `UpTo[n]` or `All`. *c* can be an association of vertices, as in [FindProtoOrthogonalAxes]().

Options:

| Option | Default | Values |
|---|---|---|
| [Properties]() | `Automatic` | as in [FindProtoOrthogonalAxes]() |
| `"NextVertexFunction"` | `Identity` | as in [FindProtoOrthogonalAxes]() |
| `"RayCount"` | `Automatic` | `Automatic` (maximal sets), *k* (sets of exactly *k* rays), `UpTo[k]`, `All` |

## Basic Examples

The rays of 3 steps from the centre. On the grid, the four rays of the straight frame; on the mesh, two rays:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {rays = FindProtoOrthogonalRays[g, c, 3]},
    ProtoSubstrateHighlight[g, Append[ProtoWalk /@ rays, c], PlotLabel -> Length[rays]]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

The frame of the grid of dimension *d* has *2d* rays:

```wl
Table[Length @ FindProtoOrthogonalRays[GridGraph[Table[5, d]], Ceiling[5^d/2], 2], {d, 2, 4}]
```

## Scope

At the endpoint of a path there is one ray and no axis; at an interior vertex the two rays are the halves of the one axis:

```wl
{FindProtoOrthogonalRays[PathGraph[Range[5]], 1, All], FindProtoOrthogonalAxes[PathGraph[Range[5]], 1, All],
 FindProtoOrthogonalRays[PathGraph[Range[5]], 3, All]}
```

At the centre of a star with 5 leaves, the 5 edges are perpendicular rays, and the axes are 2 pairs of them:

```wl
{FindProtoOrthogonalRays[StarGraph[6], 1, All], FindProtoOrthogonalAxes[StarGraph[6], 1, All]}
```

## Options

### RayCount

Sets of exactly two rays of length 2 at the centre of the grid, the first three:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]},
  {sets = FindProtoOrthogonalRays[g, 45, 2, 3, "RayCount" -> 2]},
  GraphicsRow @ Table[ProtoSubstrateHighlight[g, Append[ProtoWalk /@ set, 45]], {set, sets}]]
```

## Properties and Relations

The rays of the straight frame are the axes cut at *c*:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]},
  {axes = FindProtoOrthogonalAxes[g, 45, 3], rays = FindProtoOrthogonalRays[g, 45, 3]},
  GraphicsRow[{ProtoSubstrateHighlight[g, Append[ProtoWalk /@ axes, 45], PlotLabel -> Length[axes]],
    ProtoSubstrateHighlight[g, Append[ProtoWalk /@ rays, 45], PlotLabel -> Length[rays]]}]]
```

The frame gives [OrthogonalCoordinates]() one coordinate per ray. The vertex 67, two steps along each axis from the centre, reads 2 on two rays and 0 on their opposites:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]},
  OrthogonalCoordinates[g, 45, FindProtoOrthogonalRays[g, 45, 2], 67]]
```

## Possible Issues

The frame is not a basis: opposite rays are both members. The grid frame has 4 rays for 2 directions.
