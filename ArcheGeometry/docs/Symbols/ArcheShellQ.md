---
Template: Symbol
Name: ArcheShellQ
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheShellQ
Keywords: [shell, sphere, circle, level set, metric sphere, test]
SeeAlso: [ArcheShell, ArcheBallQ, ArcheCircleQ, FindArcheShellCenter, ArcheSphere]
---

## Usage

<code>[ArcheShellQ]()[*g*, *vs*]</code> gives `True` if the vertex set *vs* is a shell of *g*: all the vertices at distance *r* from some vertex *c*.

## Details & Options

*vs* is a shell when *vs = {v : d(c, v) = r}* for a vertex *c* and a finite radius *r ≥ 0*. A single vertex is the shell of radius 0 about itself.

A shell is a whole level set: a part of one is not a shell. Being at one distance from a centre is not enough.

*vs* is a vertex list, a density `<|v -> m, …|>` read as its support, or a list of vertex lists, which passes when each one does.

In an [ArcheScene](), `ArcheShellQ[x]` is the assertion that *x* is a shell.

## Basic Examples

On the square grid the shell of radius 2 is a diamond. The square ring of side 4 about the same vertex is not a shell of any vertex:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {xy = AssociationThread[VertexList[g], GraphEmbedding[g]]},
  {diamond = ArcheMeasurement[g, ArcheShell[c, 2], "VertexDensity"]},
  {ring = AssociationThread[Select[VertexList[g], v |-> Max @ Abs[xy[v] - xy[c]] == 2], 1]},
  GraphicsRow @ Table[ArcheSubstrateHighlight[g, {vs, c}, PlotLabel -> ArcheShellQ[g, vs]], {vs, {diamond, ring}}]]
```

A shell with one vertex removed is not a shell, on the grid and on the mesh:

```wl
Table[
  With[{g = ArcheSubstrate[name, "Small"]}, {c = First @ GraphCenter[g]},
    {shell = Keys @ ArcheMeasurement[g, ArcheShell[c, 3], "VertexDensity"]},
    {ArcheShellQ[g, shell], ArcheShellQ[g, Rest @ shell]}],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

## Scope

A single vertex is a shell, of radius 0:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, ArcheShellQ[g, {45}]]
```

A shell cut by the rim of the graph is still a shell:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {shell = Keys @ ArcheMeasurement[g, ArcheShell[c, 7], "VertexDensity"]},
  ArcheSubstrateHighlight[g, {shell, c}, PlotLabel -> ArcheShellQ[g, shell], ImageSize -> Medium]]
```

## Possible Issues

Vertices at one distance from a centre need not form a shell. The two neighbours of 45 along one axis miss the other two:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]},
  {GraphDistance[g, 45, #] & /@ {44, 46}, ArcheShellQ[g, {44, 46}]}]
```
