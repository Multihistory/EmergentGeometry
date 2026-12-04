---
Template: Symbol
Name: ArcheDifferential
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheDifferential
Keywords: [differential, 1-form, gradient, coboundary, exact form, Leibniz rule, directed acyclic graph, link]
SeeAlso: [ArcheCodifferential, ArcheIntegral, ArcheAntiderivative, ArcheDerivative, ArcheMeasurement, SprayGraph]
RelatedGuides: [ArcheAnalysis]
---

## Usage

<code>[ArcheDifferential]()[*f*]</code> is the differential of the vertex function *f*: the 1-form that gives each edge *u → v* the increment *f(v) − f(u)*.

## Details & Options

The differential is *df(u → v) = f(v) − f(u)*.

*f* is a 0-form: an [Association]() *v* -> *x*, in which a missing vertex counts as 0, or a function applied to each vertex. [ArcheCodifferential](), [ArcheAntiderivative]() and [ArcheDerivative]() are read as their 0-forms.

The edges that carry *df*:

| Substrate | Edges of *df* |
|---|---|
| undirected graph | every edge, oriented as in [EdgeList]() |
| directed acyclic graph | the links *u ⋖ v* of the reachability order, the edges of [TransitiveReductionGraph]() |

On a directed acyclic graph an implied edge *u → w*, which a longer chain also joins, carries no value. Adding or removing implied edges leaves *df* unchanged.

A 1-form is read antisymmetrically, *ω(v → u) = −ω(u → v)*, so an edge may be named in either orientation.

[ArcheDifferential]() is a symbolic object. [ArcheMeasurement]() reads it on a graph:

| Reading | Value |
|---|---|
| `"Function"` | the 1-form, an [Association]() `DirectedEdge[u, v] -> f(v) - f(u)` |

`All` gives the readings as an [Association](). On a directed graph with a cycle the reading stays unevaluated.

The integral of *df* along every shortest path from *p* to *q* is *f(q) − f(p)*, and the codifferential of *df* is the graph Laplacian of *f*.

## Basic Examples

The differential of the distance from the centre is 1 on an edge leading away from the centre, −1 against it and 0 across. The edges where it is not 0, oriented the way the distance grows, drawn by the number of shortest paths from the centre through each edge. On the mesh the grey edges join vertices at the same distance:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {df = ArcheMeasurement[g, ArcheDifferential[GraphDistance[g, c, #] &], "Function"]},
    {uphill = Graph[Join[Keys @ Select[df, Positive], Reverse /@ Keys @ Select[df, Negative]]]},
    ArcheSubstrateHighlight[g, {uphill, c}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

On the diamond *1 < 2, 3 < 4* the differential lives on the four links:

```wl
ArcheMeasurement[Graph[{1 -> 2, 1 -> 3, 2 -> 4, 3 -> 4}],
  ArcheDifferential[<|1 -> 10, 2 -> 3, 3 -> -2, 4 -> 7|>], "Function"]
```

## Properties and Relations

The fundamental theorem. Along each of the shortest paths from *p* to *q* the integral of *df* is *f(q) − f(p)*, so the value density of the integral is one atom:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {p = First @ GraphCenter[g]},
  {q = RandomArchePoint[g, ArcheShell[p, 5], RandomSeeding -> 1], f = Mod[#^2, 11] &},
  {ArcheMeasurement[g, ArcheIntegral[ArcheDifferential[f], ArcheSegment[p, q]], "ValueDensity"], f[q] - f[p],
   ArcheMeasurement[g, ArcheSegment[p, q], "Cardinality"]}]
```

The Leibniz rule *d(fh) = f dh + h df + df dh*, with *f* and *h* read at the tail of each edge. The last term has no continuum counterpart:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small"]}, {f = Mod[#, 5] &, h = Mod[#, 3] - 1 &},
  {df = ArcheMeasurement[g, ArcheDifferential[f], "Function"],
   dh = ArcheMeasurement[g, ArcheDifferential[h], "Function"],
   dfh = ArcheMeasurement[g, ArcheDifferential[f[#] h[#] &], "Function"]},
  AllTrue[Keys[dfh], dfh[#] == f[First @ #] dh[#] + h[First @ #] df[#] + df[#] dh[#] &]]
```

The codifferential of the differential is the Laplacian, the [KirchhoffMatrix]() applied to *f*:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {f = AssociationMap[Mod[#^2, 11] &, VertexList[g]]},
  Values @ ArcheMeasurement[g, ArcheCodifferential[ArcheDifferential[f]], "Function"] ===
    KirchhoffMatrix[g] . Values[f]]
```

The edges on which the differential of the distance from *c* is not 0, oriented the way it grows, are the edges of the [SprayGraph]() of *c*:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {df = ArcheMeasurement[g, ArcheDifferential[GraphDistance[g, c, #] &], "Function"]},
  Sort @ Join[Keys @ Select[df, Positive], Reverse /@ Keys @ Select[df, Negative]] ===
    Sort @ EdgeList @ SprayGraph[g, c]]
```

On a directed acyclic graph the differential sees the order, not the edges that encode it. The [TransitiveClosureGraph](), which adds every implied edge, gives the same 1-form on the same links:

```wl
With[{dag = Graph[{1 -> 2, 2 -> 3, 1 -> 3, 1 -> 4, 4 -> 5, 3 -> 5, 5 -> 6, 1 -> 6}]},
  {df = ArcheDifferential[<|1 -> 5, 2 -> -2, 3 -> 7, 4 -> 1, 5 -> 3, 6 -> -4|>]},
  {ArcheMeasurement[dag, df, "Function"],
   ArcheMeasurement[dag, df, "Function"] === ArcheMeasurement[TransitiveClosureGraph[dag], df, "Function"]}]
```

## Possible Issues

On a directed graph with a cycle there is no order, and the reading stays unevaluated:

```wl
Head @ ArcheMeasurement[CycleGraph[3, DirectedEdges -> True], ArcheDifferential[# &], "Function"]
```
