---
Template: Symbol
Name: ProtoReachableQ
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoReachableQ
Keywords: [reachable, connected component, path, connectivity, test]
SeeAlso: [ProtoDistance, ProtoWalkQ, ConnectedComponents, VertexComponent, GraphDistance]
---

## Usage

<code>[ProtoReachableQ]()[*g*, *p*, *q*]</code> gives `True` if a walk in *g* joins a vertex of *p* to a vertex of *q*.

## Details & Options

*p* and *q* are vertices, vertex lists, regions such as <code>[ProtoBall]()[*c*, *r*]</code>, walks <code>[ProtoWalk]()[*path*]</code> or point tokens [ProtoPoint](). The test is whether some vertex of *p* and some vertex of *q* lie in one connected component of *g*, that is *d(u, v) < ∞* for some *u* in *p* and *v* in *q*.

On a connected graph every two vertices are reachable.

## Basic Examples

The square grid cut along the column of vertices 6, 16, …, 96 falls into two parts. The vertex 47 lies across the cut from the centre, 43 on the same side:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]},
  {cut = VertexDelete[g, Select[VertexList[g], Mod[#, 10] == 6 &]]},
  GraphicsRow @ Table[
    ProtoSubstrateHighlight[cut, {45, q}, PlotLabel -> ProtoReachableQ[cut, 45, q]], {q, {47, 43}}]]
```

## Scope

A vertex list is reachable when one of its vertices is:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]},
  {cut = VertexDelete[g, Select[VertexList[g], Mod[#, 10] == 6 &]]},
  {ProtoReachableQ[cut, 45, {47, 48}], ProtoReachableQ[cut, 45, {47, 43}]}]
```

A ball lies in one component, however large:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]},
  {cut = VertexDelete[g, Select[VertexList[g], Mod[#, 10] == 6 &]]},
  Table[ProtoReachableQ[cut, ProtoBall[45, r], 47], {r, {1, 5, 20}}]]
```

A walk and a point token across the cut, and on the same side:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]},
  {cut = VertexDelete[g, Select[VertexList[g], Mod[#, 10] == 6 &]]},
  {ProtoReachableQ[cut, ProtoWalk[{43, 44, 45}], ProtoPoint[47]], ProtoReachableQ[cut, ProtoWalk[{43, 44, 45}], ProtoPoint[42]]}]
```

## Properties and Relations

For two vertices the test is a finite distance:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]},
  {cut = VertexDelete[g, Select[VertexList[g], Mod[#, 10] == 6 &]]},
  {GraphDistance[cut, 45, 47], GraphDistance[cut, 45, 43]}]
```
