---
Template: Symbol
Name: ArchePoint
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArchePoint
Keywords: [point, vertex, scene, region]
SeeAlso: [RandomArchePoint, ArcheScene, RandomArcheSceneInstance, ArcheDistance, ArcheMeasurement]
RelatedGuides: [Experimental]
---

## Usage

<code>[ArchePoint]()[*v*]</code> is the point at the vertex *v*.

<code>[ArchePoint]()[]</code> is a point to be found: any vertex of the graph.

<code>[ArchePoint]()[*reg*]</code> is a point to be found in the region *reg*.

## Details & Options

A point is a vertex. The label of the vertex is the point; there is no separate point object.

[ArchePoint]() is a symbolic object. In an [ArcheScene]() it constructs a point: <code>*p* == [ArchePoint]()[]</code> lets *p* range over every vertex, and the assertions of the scene select the admissible ones. [RandomArcheSceneInstance]() solves the scene on a graph.

As a region of [RandomArchePoint]() it is the vertex set it names, and its `"VertexDensity"` in [ArcheMeasurement]() is 1 on that set:

| Region | Vertices |
|---|---|
| <code>[ArchePoint]()[*v*]</code> | {*v*} |
| <code>[ArchePoint]()[]</code> | every vertex |
| <code>[ArchePoint]()[*reg*]</code> | the vertices of *reg* |

Several candidate points are a vertex list, and a weighted set of points is a density `<|v -> m, …|>`.

## Basic Examples

A point at distance 3 from the centre, solved in a scene. All its instances on the square grid and on the square mesh form the circle of radius 3:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {scene = ArcheScene[{pA, pB}, {pA == ArchePoint[c], pB == ArchePoint[], ArcheDistance[pA, pB] == 3}]},
    ArcheSubstrateHighlight[g, {ArcheSceneInstance[#, pB] & /@ RandomArcheSceneInstance[scene, g, All], c}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

A point given by a region. The circle of radius 3 as the region gives the same points as the distance condition:

```wl
Table[
  With[{g = ArcheSubstrate[name, "Small"]}, {c = First @ GraphCenter[g]},
    {byDistance = ArcheScene[{pA, pB}, {pA == ArchePoint[c], pB == ArchePoint[], ArcheDistance[pA, pB] == 3}],
     byRegion = ArcheScene[{pA, pB}, {pA == ArchePoint[c], pB == ArchePoint[ArcheShell[c, 3]]}]},
    Sort[ArcheSceneInstance[#, pB] & /@ RandomArcheSceneInstance[byDistance, g, All]] ===
      Sort[ArcheSceneInstance[#, pB] & /@ RandomArcheSceneInstance[byRegion, g, All]]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

## Scope

As a region of [RandomArchePoint](): one vertex, every vertex, the vertices of a ball:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {RandomArchePoint[g, ArchePoint[c], All], Length @ RandomArchePoint[g, ArchePoint[], All],
   Sort @ RandomArchePoint[g, ArchePoint[ArcheBall[c, 1]], All]}]
```

A point of a segment can be any vertex of its interval. The segment from the centre 45 to 67 counts the shortest paths through each vertex; the point weighs every vertex 1:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {seg = ArcheSegment[45, 67]},
  GraphicsRow[{ArcheSubstrateHighlight[g, {ArcheMeasurement[g, seg, "VertexDensity"]}],
    ArcheSubstrateHighlight[g, {ArcheMeasurement[g, ArchePoint[seg], "VertexDensity"]}]}]]
```

Two points at distance 4 from each other and at distance 4 from the centre. The admissible second points on the mesh, for one first point:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {a = RandomArchePoint[g, ArcheShell[c, 4], RandomSeeding -> 1]},
  {scene = ArcheScene[{pA, pB}, {pA == ArchePoint[a], pB == ArchePoint[ArcheShell[c, 4]], ArcheDistance[pA, pB] == 4}]},
  ArcheSubstrateHighlight[g, {ArcheShell[c, 4], ArcheSceneInstance[#, pB] & /@ RandomArcheSceneInstance[scene, g, All], a, c},
    ImageSize -> Medium]]
```
