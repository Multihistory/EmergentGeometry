---
Template: Symbol
Name: ArcheIntersectQ
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheIntersectQ
Keywords: [intersect, meet, incidence, assertion, scene]
SeeAlso: [ArcheScene, ArcheIntersection, RandomArcheSceneInstance, IntersectingQ]
---

## Usage

<code>[ArcheIntersectQ]()[*x*, *y*]</code> is, in an [ArcheScene](), the assertion that the objects *x* and *y* share a vertex.

## Details & Options

The assertion holds on a branch when the realisations of *x* and *y* have a common vertex: on vertex lists it is [IntersectingQ](). It waits until *x* and *y* are realised, which is why it is written instead of [IntersectingQ]() itself.

The meeting point is <code>[ArcheIntersection]()[*x*, *y*]</code>; the assertion only asks that it is not empty.

## Basic Examples

The points whose shell of radius 2 meets the shell of radius 2 about the centre. On the mesh they are the ball of radius 4; on the grid, which is bipartite, only the points at even distance up to 4, 25 of them:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {scene = ArcheScene[{pA, pB, sA, sB},
       {pA == ArchePoint[c], pB == ArchePoint[], sA == ArcheShell[pA, 2], sB == ArcheShell[pB, 2],
        ArcheIntersectQ[sA, sB]}]},
    {ends = ArcheSceneInstance[#, pB] & /@ RandomArcheSceneInstance[scene, g, All]},
    ArcheSubstrateHighlight[g, {ends, c}, PlotLabel -> Length[ends]]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

## Properties and Relations

On the mesh the points found are the ball of radius 4:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {scene = ArcheScene[{pA, pB, sA, sB},
     {pA == ArchePoint[c], pB == ArchePoint[], sA == ArcheShell[pA, 2], sB == ArcheShell[pB, 2],
      ArcheIntersectQ[sA, sB]}]},
  Sort[ArcheSceneInstance[#, pB] & /@ RandomArcheSceneInstance[scene, g, All]] ===
    Keys @ ArcheMeasurement[g, ArcheBall[c, 4], "VertexDensity"]]
```
