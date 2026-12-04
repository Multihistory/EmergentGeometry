---
Template: Symbol
Name: ArcheCircleQ
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheCircleQ
Keywords: [circle, metric circle, shell, cycle, test, predicate, bipartite]
SeeAlso: [ArcheCircle, RandomArcheCircle, ArcheShell, ArcheShellQ, ArcheEllipseQ, ArcheBallQ]
---

## Usage

<code>[ArcheCircleQ]()[*g*, *cycle*]</code> gives `True` if the closed walk *cycle* is a circle of *g*, and `False` otherwise.

## Details & Options

A circle is a cycle whose vertex set is a shell *Sᵣ(c) = {v : d(c, v) = r}*: the vertices are distinct, each is adjacent to the next and the last to the first, and together they are all the vertices at distance *r* from some vertex *c*.

The cycle can be a vertex list, with or without the first vertex repeated at the end, or a cycle graph. A list of cycle graphs gives `True` when every one is a circle.

In the plane every sphere about a point is a circle. On a graph a shell need not be a cycle. On a bipartite graph such as the square grid, two vertices at the same distance from *c* are never adjacent, so no cycle is a circle.

In an [ArcheScene](), <code>[ArcheCircleQ]()[*cycle*]</code> tests *cycle* on the scene's graph.

## Basic Examples

On the mesh the shell of radius 3 is a cycle, and the cycle is a circle:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {cycle = First @ RandomArcheCircle[g, ArcheCircle[c, 3], All]},
  ArcheSubstrateHighlight[g, {ArcheWalk[Append[cycle, First @ cycle]], c}, PlotLabel -> ArcheCircleQ[g, cycle], ImageSize -> Medium]]
```

On the grid the shell has no edges, so it carries no cycle:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {shell = Keys @ ArcheMeasurement[g, ArcheShell[c, 3], "VertexDensity"]},
  {EdgeCount @ Subgraph[g, shell], ArcheCircleQ[g, shell]}]
```

## Scope

The cycle may be closed, with its first vertex repeated at the end:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {cycle = First @ RandomArcheCircle[g, ArcheCircle[c, 2], All]},
  {ArcheCircleQ[g, cycle], ArcheCircleQ[g, Append[cycle, First @ cycle]]}]
```

## Properties and Relations

A cycle on part of a shell is not a circle. The boundary of a square face of the grid is a cycle, but not a shell:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {square = First /@ First @ FindCycle[NeighborhoodGraph[g, c, 2], {4}]},
  {square, ArcheCircleQ[g, square]}]
```
