---
Template: Symbol
Name: ProtoIntersectQ
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoIntersectQ
Keywords: [intersect, meet, incidence, assertion, scene]
SeeAlso: [ProtoScene, ProtoIntersection, RandomProtoSceneInstance, IntersectingQ]
---

## Usage

<code>[ProtoIntersectQ]()[*x*, *y*]</code> is, in an [ProtoScene](), the assertion that the objects *x* and *y* share a vertex.

## Details & Options

The assertion holds on a branch when the realisations of *x* and *y* have a common vertex: on vertex lists it is [IntersectingQ](). It waits until *x* and *y* are realised, which is why it is written instead of [IntersectingQ]() itself.

The meeting point is <code>[ProtoIntersection]()[*x*, *y*]</code>; the assertion only asks that it is not empty.

## Basic Examples

The points whose shell of radius 2 meets the shell of radius 2 about the centre. On the mesh they are the ball of radius 4; on the grid, which is bipartite, only the points at even distance up to 4, 25 of them:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {scene = ProtoScene[{pA, pB, sA, sB},
       {pA == ProtoPoint[c], pB == ProtoPoint[], sA == ProtoShell[pA, 2], sB == ProtoShell[pB, 2],
        ProtoIntersectQ[sA, sB]}]},
    {ends = ProtoSceneInstance[#, pB] & /@ RandomProtoSceneInstance[scene, g, All]},
    ProtoSubstrateHighlight[g, {ends, c}, PlotLabel -> Length[ends]]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

## Properties and Relations

On the mesh the points found are the ball of radius 4:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {scene = ProtoScene[{pA, pB, sA, sB},
     {pA == ProtoPoint[c], pB == ProtoPoint[], sA == ProtoShell[pA, 2], sB == ProtoShell[pB, 2],
      ProtoIntersectQ[sA, sB]}]},
  Sort[ProtoSceneInstance[#, pB] & /@ RandomProtoSceneInstance[scene, g, All]] ===
    Keys @ ProtoMeasurement[g, ProtoBall[c, 4], "VertexDensity"]]
```
