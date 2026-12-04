---
Template: Symbol
Name: ProtoPoint
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoPoint
Keywords: [point, vertex, scene, region]
SeeAlso: [RandomProtoPoint, ProtoScene, RandomProtoSceneInstance, ProtoDistance, ProtoMeasurement]
RelatedGuides: [Experimental]
---

## Usage

<code>[ProtoPoint]()[*v*]</code> is the point at the vertex *v*.

<code>[ProtoPoint]()[]</code> is a point to be found: any vertex of the graph.

<code>[ProtoPoint]()[*reg*]</code> is a point to be found in the region *reg*.

## Details & Options

A point is a vertex. The label of the vertex is the point; there is no separate point object.

[ProtoPoint]() is a symbolic object. In an [ProtoScene]() it constructs a point: <code>*p* == [ProtoPoint]()[]</code> lets *p* range over every vertex, and the assertions of the scene select the admissible ones. [RandomProtoSceneInstance]() solves the scene on a graph.

As a region of [RandomProtoPoint]() it is the vertex set it names, and its `"VertexDensity"` in [ProtoMeasurement]() is 1 on that set:

| Region | Vertices |
|---|---|
| <code>[ProtoPoint]()[*v*]</code> | {*v*} |
| <code>[ProtoPoint]()[]</code> | every vertex |
| <code>[ProtoPoint]()[*reg*]</code> | the vertices of *reg* |

Several candidate points are a vertex list, and a weighted set of points is a density `<|v -> m, …|>`.

## Basic Examples

A point at distance 3 from the centre, solved in a scene. All its instances on the square grid and on the square mesh form the circle of radius 3:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {scene = ProtoScene[{pA, pB}, {pA == ProtoPoint[c], pB == ProtoPoint[], ProtoDistance[pA, pB] == 3}]},
    ProtoSubstrateHighlight[g, {ProtoSceneInstance[#, pB] & /@ RandomProtoSceneInstance[scene, g, All], c}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

A point given by a region. The circle of radius 3 as the region gives the same points as the distance condition:

```wl
Table[
  With[{g = ProtoSubstrate[name, "Small"]}, {c = First @ GraphCenter[g]},
    {byDistance = ProtoScene[{pA, pB}, {pA == ProtoPoint[c], pB == ProtoPoint[], ProtoDistance[pA, pB] == 3}],
     byRegion = ProtoScene[{pA, pB}, {pA == ProtoPoint[c], pB == ProtoPoint[ProtoShell[c, 3]]}]},
    Sort[ProtoSceneInstance[#, pB] & /@ RandomProtoSceneInstance[byDistance, g, All]] ===
      Sort[ProtoSceneInstance[#, pB] & /@ RandomProtoSceneInstance[byRegion, g, All]]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

## Scope

As a region of [RandomProtoPoint](): one vertex, every vertex, the vertices of a ball:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {RandomProtoPoint[g, ProtoPoint[c], All], Length @ RandomProtoPoint[g, ProtoPoint[], All],
   Sort @ RandomProtoPoint[g, ProtoPoint[ProtoBall[c, 1]], All]}]
```

A point of a segment can be any vertex of its interval. The segment from the centre 45 to 67 counts the shortest paths through each vertex; the point weighs every vertex 1:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {seg = ProtoSegment[45, 67]},
  GraphicsRow[{ProtoSubstrateHighlight[g, {ProtoMeasurement[g, seg, "VertexDensity"]}],
    ProtoSubstrateHighlight[g, {ProtoMeasurement[g, ProtoPoint[seg], "VertexDensity"]}]}]]
```

Two points at distance 4 from each other and at distance 4 from the centre. The admissible second points on the mesh, for one first point:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {a = RandomProtoPoint[g, ProtoShell[c, 4], RandomSeeding -> 1]},
  {scene = ProtoScene[{pA, pB}, {pA == ProtoPoint[a], pB == ProtoPoint[ProtoShell[c, 4]], ProtoDistance[pA, pB] == 4}]},
  ProtoSubstrateHighlight[g, {ProtoShell[c, 4], ProtoSceneInstance[#, pB] & /@ RandomProtoSceneInstance[scene, g, All], a, c},
    ImageSize -> Medium]]
```
