---
Template: Symbol
Name: FindProtoPerpendicular
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/FindProtoPerpendicular
Keywords: [perpendicular, Euclid I.12, foot, right angle, isosceles, radius]
SeeAlso: [ProtoPerpendicularQ, RandomProtoParallel, RandomProtoInfiniteLine, FindClosestProtoPoint, ProtoAngle]
RelatedGuides: [Experimental]
---

## Usage

<code>[FindProtoPerpendicular]()[*g*, *line*, *p*]</code> gives the lines through the vertex *p* perpendicular to *line*, as a list of directed path graphs.

<code>[FindProtoPerpendicular]()[*g*, *line*, *p*, *n*]</code> gives *n* of them.

## Details & Options

The default construction is Euclid I.12. Two vertices *a*, *b* of the line at the same distance from *p* are the base of an isosceles triangle; the centre vertex of the base along the line is a foot *f*, and a base with an even number of vertices has two. When one vertex of the line is nearest to *p* it is a foot too: the circle about *p* through it touches the line there. The perpendiculars are the longest lines through a foot *f* and *p*; a shorter line through *f* and *p* is not returned.

When *p* lies on the line there is no foot apart from *p*, and the result is `{}`. Erecting a perpendicular at a point of the line is Euclid I.11.

A point off a line has many perpendiculars. They need not satisfy [ProtoPerpendicularQ](), which tests a projection condition instead.

| Option | Default | Values |
|---|---|---|
| [Method]() | `"Metric"` | `"Metric"`, Euclid's construction; `"Projection"`, `"Coordinate"`, `"Arclength"`, `"Alexandrov"`, the lines through *p* that [ProtoPerpendicularQ]() accepts with that method |
| `"Radius"` | `All` | *r*: find the feet and the longest lines inside the ball of radius *r* about *p* |

The count *n* can be `n`, `UpTo[n]` or `All`, the default. Fewer than *n* perpendiculars give `{}`, and `All` with a single perpendicular gives that graph rather than a list.

Corresponding notions in the classical axiom systems:

| System | Name | Statement |
|---|---|---|
| Euclid | Proposition I.12 | To draw a perpendicular to a given line from a point not on it. |
| Euclid | Postulate 4 | All right angles are equal to one another. |
| Hilbert | Group III | Right angles come from angle congruence. |
| Tarski | (derived) | Perpendicularity is defined from equidistance. |

## Basic Examples

The perpendiculars to a line through the centre of the square mesh from a vertex at distance 2 from it:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {q = RandomProtoPoint[g, ProtoShell[c, 2], RandomSeeding -> 1]},
  {line = RandomProtoInfiniteLine[g, c, q, RandomSeeding -> 1]},
  {p = RandomProtoPoint[g, ProtoShell[line, 2], RandomSeeding -> 1]},
  {perpendiculars = FindProtoPerpendicular[g, line, p]},
  ProtoSubstrateHighlight[g, {line, perpendiculars, p}, PlotLabel -> Length[perpendiculars], ImageSize -> Medium]]
```

A point on the line has no perpendicular from it:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {q = RandomProtoPoint[g, ProtoShell[c, 2], RandomSeeding -> 1]},
  {line = RandomProtoInfiniteLine[g, c, q, RandomSeeding -> 1]},
  FindProtoPerpendicular[g, line, c]]
```

## Options

### Radius

On the square grid a point at distance 2 from a line has 548 perpendiculars. Built inside the balls of radius 2, 3 and 4 about the point, there are 0, 6 and 12. The ball of radius 2 holds the two nearest vertices of the line but not the centre of the base they span, so it holds no foot:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {q = RandomProtoPoint[g, ProtoShell[c, 2], RandomSeeding -> 1]},
  {line = RandomProtoInfiniteLine[g, c, q, RandomSeeding -> 1]},
  {p = RandomProtoPoint[g, ProtoShell[line, 2], RandomSeeding -> 1]},
  Append[Table[r -> Length @ FindProtoPerpendicular[g, line, p, UpTo[1000], "Radius" -> r], {r, 2, 4}],
    All -> Length @ FindProtoPerpendicular[g, line, p]]]
```

When the ball meets the line only in its nearest vertex, that vertex is the foot. On the 5 × 5 grid the ball of radius 2 about the centre 13 meets the side 1, …, 5 only in 3, and every perpendicular passes through 3:

```wl
With[{g = GridGraph[{5, 5}]}, {perpendiculars = FindProtoPerpendicular[g, Range[5], 13, UpTo[10], "Radius" -> 2]},
  ProtoSubstrateHighlight[g, {Range[5], perpendiculars, 13}, PlotLabel -> Length[perpendiculars], ImageSize -> Medium]]
```

## Properties and Relations

Every perpendicular is a line, an inextensible shortest path ([ProtoInfiniteLineQ]()):

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {q = RandomProtoPoint[g, ProtoShell[c, 2], RandomSeeding -> 1]},
  {line = RandomProtoInfiniteLine[g, c, q, RandomSeeding -> 1]},
  {p = RandomProtoPoint[g, ProtoShell[line, 2], RandomSeeding -> 1]},
  ProtoInfiniteLineQ[g, FindProtoPerpendicular[g, line, p]]]
```

## Possible Issues

A perpendicular can run along the line. On the square grid one of the 548 perpendiculars above shares 8 vertices with the line:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {q = RandomProtoPoint[g, ProtoShell[c, 2], RandomSeeding -> 1]},
  {line = RandomProtoInfiniteLine[g, c, q, RandomSeeding -> 1]},
  {p = RandomProtoPoint[g, ProtoShell[line, 2], RandomSeeding -> 1]},
  {shared = Length @ Intersection[VertexList[#], line] &},
  {widest = First @ MaximalBy[FindProtoPerpendicular[g, line, p], shared]},
  ProtoSubstrateHighlight[g, {line, widest, p}, PlotLabel -> shared[widest], ImageSize -> Medium]]
```
