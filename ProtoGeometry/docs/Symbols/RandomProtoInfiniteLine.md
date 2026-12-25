---
Template: Symbol
Name: RandomProtoInfiniteLine
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/RandomProtoInfiniteLine
Keywords: [line, inextensible shortest path, Euclid Postulate 2, parallel postulate]
SeeAlso: [ProtoInfiniteLine, ProtoInfiniteLineQ, BeamGraph, RandomProtoHalfLine, RandomProtoSegment, LineCount]
RelatedGuides: [EuclideanProtoGeometry]
---

## Usage

<code>[RandomProtoInfiniteLine]()[*g*, *p*, *q*]</code> gives a random line through *p* and *q* in *g*, as a vertex list.

<code>[RandomProtoInfiniteLine]()[*g*, *path*]</code> gives a random line that contains the shortest path *path*.

<code>[RandomProtoInfiniteLine]()[*g*, *p*, *q*, *n*]</code> and <code>[RandomProtoInfiniteLine]()[*g*, *path*, *n*]</code> give lists of *n* distinct lines.

<code>[RandomProtoInfiniteLine]()[*g*, *path*, UpTo[*k*], *n*]</code> and <code>[RandomProtoInfiniteLine]()[*g*, *p*, *q*, UpTo[*k*], *n*]</code> add at most *k* vertices on each side.

<code>[RandomProtoInfiniteLine]()[*g*, [ProtoInfiniteLine]()[*p*, *q*]]</code> gives a member of the line, every line with the same probability; a count *n* gives *n* distinct members.

## Details & Options

A line is an inextensible shortest path: a shortest path *a = v₀, …, vₖ = b*, *k = d(a, b)*, such that no neighbour of *a* or of *b* lies farther from the other end. The predicate is [ProtoInfiniteLineQ]().

A line need not reach the rim: on the mesh it can end at an inner vertex none of whose neighbours is farther from the other end. A line through *p* and *q* passes *p* before *q*.

A shortest path has no unique line through it: <code>[RandomProtoInfiniteLine]()[*g*, *path*, All]</code> is a family. Its ends are admissible only as a pair: an end that is admissible on its own side can fail together with the other end, so the family is smaller than the product of the two extension sets.

In the plane two points lie on one line. On a graph they lie on many: two vertices at distance 2 lie on 9800 lines of the small square grid and on 210 of the small square mesh.

The lines through *p* and *q* are the lines through the shortest paths from *p* to *q*, each line through exactly one of them.

For a symbolic [ProtoInfiniteLine]() with no side budget, group the lines by their ordered pair of ends.
Each group is represented by a directed acyclic graph called an atom.
A draw with `"NextVertexFunction" -> RandomChoice` chooses uniformly among eligible atoms, then sources, then onward vertices.
In a sample without replacement each choice must lead to an unused line.
With `Automatic` each remaining whole line has the same probability.

For example, take the graph with edges 1–2, 2–3, 2–4, 3–5, 4–5 and 2–6.
Both `ProtoInfiniteLine[1, 2]` and `ProtoInfiniteLine[{1, 2}]` give two lines ending at 5 and one ending at 6.
The probability of ending at 6 is 1/2 under `RandomChoice` and 1/3 under `Automatic`.

Passing a path or two points directly requests extension of a shortest path.
It grows on both sides in turn, the shorter side first.
A side that cannot continue stays stopped, and the other side continues alone.

With `UpTo[k]` before the count, each side stops after *k* added vertices; a side ends earlier only where the stretch cannot continue. Without it there is no limit. A token with `UpTo[k]` is grown from its shortest paths, not drawn uniformly from its lines.

The count *n* can be `n`, `UpTo[n]` or `All`. A count above the number of lines gives `{}`.

Options:

| Option | Default | Values |
|---|---|---|
| `"NextVertexFunction"` | `Automatic` | `Automatic` uniform on lines for a symbolic object, `RandomChoice` uniform at each eligible choice, `Identity` the first lines in traversal order |
| [RandomSeeding]() | `Automatic` | an integer or a string for a reproducible draw; `Inherited` to draw from the current random state |

Corresponding notions in the classical axiom systems:

| System | Name | Statement |
|---|---|---|
| Euclid | Postulate 2 | To produce a finite straight line continuously in a straight line. |
| Euclid | Postulate 5 | The parallel postulate quantifies over lines. |
| Hilbert | I.1, I.2 | Two points determine one and only one line. Here they determine a family. |
| Tarski | (derived) | Lines are not primitive; collinearity is defined from betweenness. |
| Birkhoff | Ruler postulate | A line is in bijection with the reals; here every line is a finite path. |

## Basic Examples

A random line through the centre and a vertex at distance 2, on the square grid and on the square mesh:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {p = First @ GraphCenter[g]},
    {q = RandomProtoPoint[g, ProtoShell[p, 2], RandomSeeding -> 1]},
    ProtoSubstrateHighlight[g, {ProtoWalk[RandomProtoInfiniteLine[g, p, q, RandomSeeding -> 1]], p, q}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

The number of lines through the two points, on the grid and on the mesh:

```wl
Table[
  With[{g = ProtoSubstrate[name, "Small"]}, {p = First @ GraphCenter[g]},
    {q = RandomProtoPoint[g, ProtoShell[p, 2], RandomSeeding -> 1]},
    ProtoMeasurement[g, ProtoInfiniteLine[p, q], "Cardinality"]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

Three lines through the same two points of the triangular tiling:

```wl
With[{g = ProtoSubstrate["TriangularTilingGraph", "Small", "KeepCoordinates" -> True]}, {p = First @ GraphCenter[g]},
  {q = RandomProtoPoint[g, ProtoShell[p, 2], RandomSeeding -> 1]},
  GraphicsRow @ Table[ProtoSubstrateHighlight[g, {ProtoWalk[line], p, q}],
    {line, RandomProtoInfiniteLine[g, ProtoInfiniteLine[p, q], 3, RandomSeeding -> 1]}]]
```

## Scope

A line through a given shortest path contains it:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {p = First @ GraphCenter[g]},
  {path = RandomProtoSegment[g, p, RandomProtoPoint[g, ProtoShell[p, 3], RandomSeeding -> 1], RandomSeeding -> 1]},
  ProtoSubstrateHighlight[g, {ProtoWalk[RandomProtoInfiniteLine[g, path, RandomSeeding -> 1]], path}, ImageSize -> Medium]]
```

At most two vertices on each side of the shortest path:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {p = First @ GraphCenter[g]},
  {path = RandomProtoSegment[g, p, RandomProtoPoint[g, ProtoShell[p, 3], RandomSeeding -> 1], RandomSeeding -> 1]},
  ProtoSubstrateHighlight[g, {ProtoWalk[RandomProtoInfiniteLine[g, path, UpTo[2], Automatic, RandomSeeding -> 1]], path}, ImageSize -> Medium]]
```

On the 12-cycle the line through the edge 1, 2 grows three vertices back and two forward; with `UpTo[1]` one on each side:

```wl
{RandomProtoInfiniteLine[CycleGraph[12], {1, 2}], RandomProtoInfiniteLine[CycleGraph[12], {1, 2}, UpTo[1], All]}
```

## Properties and Relations

Every line satisfies [ProtoInfiniteLineQ]():

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small"]}, {p = First @ GraphCenter[g]},
  {q = RandomProtoPoint[g, ProtoShell[p, 2], RandomSeeding -> 1]},
  ProtoInfiniteLineQ[g, RandomProtoInfiniteLine[g, p, q, All]]]
```

The lines through *p* and *q* split by the shortest path from *p* to *q* they contain. On the mesh there are two such paths:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small"]}, {p = First @ GraphCenter[g]},
  {q = RandomProtoPoint[g, ProtoShell[p, 2], RandomSeeding -> 1]},
  {Length @ RandomProtoInfiniteLine[g, #, All] & /@ RandomProtoSegment[g, p, q, All],
   Length @ RandomProtoInfiniteLine[g, p, q, All]}]
```

## Possible Issues

On the 4-cycle the edge 1, 2 extends to 4, 1, 2 and to 1, 2, 3, but not to 4, 1, 2, 3: two lines through one shortest path, and neither contains the other:

```wl
RandomProtoInfiniteLine[CycleGraph[4], {1, 2}, All]
```

On the hexagon three lines pass through the edge from 1 to 2, not four. The line can end at 5 on one side and at 4 on the other, but not at both: 5, 6, 1, 2, 3, 4 is not a shortest path:

```wl
RandomProtoInfiniteLine[CycleGraph[6], {1, 2}, All]
```
