---
Template: Symbol
Name: ProtoScenePlot
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoScenePlot
Keywords: [scene, plot, instance, figure, segment, family]
SeeAlso: [ProtoScene, ProtoSceneInstance, RandomProtoSceneInstance, ProtoSubstrateHighlight, ProtoSceneViewer]
RelatedGuides: [EuclideanProtoGeometry]
---

## Usage

<code>[ProtoScenePlot]()[*instance*]</code> draws the saved realization of an instantiated [ProtoScene]().

<code>[ProtoScenePlot]()[*instance*, {*obj1*, *obj2*, …}]</code> draws selected saved objects or explicit geometry.

<code>[ProtoScenePlot]()[*scene*, *g*, *inst*]</code> draws the objects of *scene* bound in the instance *inst* on the graph *g*.

<code>[ProtoScenePlot]()[*scene*, *g*, *inst*, {*obj1*, *obj2*, …}]</code> draws the listed objects, their names read from *inst*.

## Details & Options

The objects are drawn with [ProtoSubstrateHighlight](), in declaration order, the *i*-th in the *i*-th palette colour. Objects the instance does not bind are left out.

A name draws its saved value: a point as a vertex, a segment, half-line or line as its walk, a circle, closed arc or regular polygon as its closed walk, a region as its vertex set. A token in the list draws the whole family at the saved values: <code>[ProtoSegment]()[*pA*, *pB*]</code> draws every shortest path between the saved points, not the one the instance chose.

The list is read as by [ProtoSubstrateHighlight](): a [Directive]() styles the objects after it, and `obj -> style` or <code>[Style]()[*obj*, …]</code> styles one object. [ProtoScenePlot]() takes the options of [ProtoSubstrateHighlight]() and of [Graph]().

[ProtoScenePlot]() does not solve the scene; [RandomProtoSceneInstance]() does. [ProtoSceneViewer]() steps through it interactively.

## Basic Examples

A point at distance 5 from the centre and a segment to it, drawn in the order the objects are declared:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
    {scene = ProtoScene[{seg, pA, pB},
       {pA == ProtoPoint[a], pB == ProtoPoint[], ProtoDistance[pA, pB] == 5, seg == ProtoSegment[pA, pB]}]},
    ProtoScenePlot[scene, g, RandomProtoSceneInstance[scene, g, RandomSeeding -> 1]]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

The saved segment, one shortest path, against the token at the saved points, all of them:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {scene = ProtoScene[{pA, pB, seg},
     {pA == ProtoPoint[a], pB == ProtoPoint[], ProtoDistance[pA, pB] == 5, seg == ProtoSegment[pA, pB]}]},
  {inst = RandomProtoSceneInstance[scene, g, RandomSeeding -> 1]},
  GraphicsRow[{ProtoScenePlot[scene, g, inst, {seg, pA, pB}],
    ProtoScenePlot[scene, g, inst, {ProtoSegment[pA, pB], pA, pB}]}]]
```

## Scope

A partial instance draws what it binds. After the first step there are only the points:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {scene = ProtoScene[{pA, pB, seg},
     {ProtoSceneStep[{pA == ProtoPoint[a], pB == ProtoPoint[], ProtoDistance[pA, pB] == 5}],
      ProtoSceneStep[{seg == ProtoSegment[pA, pB]}]}]},
  ProtoScenePlot[scene, g, RandomProtoSceneInstance[scene, g, "Steps" -> 1, RandomSeeding -> 1], ImageSize -> Medium]]
```

A saved region is drawn as its vertex set:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {scene = ProtoScene[{pA, disk}, {pA == ProtoPoint[a], disk == ProtoBall[pA, 3]}]},
  ProtoScenePlot[scene, g, RandomProtoSceneInstance[scene, g, RandomSeeding -> 1], {disk, pA}, ImageSize -> Medium]]
```

A saved circle is drawn as a closed walk:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Medium", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {scene = ProtoScene[{pA, cA}, {pA == ProtoPoint[a], cA == ProtoCircle[pA, {3, 4}]}]},
  ProtoScenePlot[scene, g, RandomProtoSceneInstance[scene, g, RandomSeeding -> 1], {cA, pA}, ImageSize -> Medium]]
```

## Options

Colours by [Directive]() and by rule, and a plot label:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {scene = ProtoScene[{pA, pB, seg},
     {pA == ProtoPoint[a], pB == ProtoPoint[], ProtoDistance[pA, pB] == 5, seg == ProtoSegment[pA, pB]}]},
  ProtoScenePlot[scene, g, RandomProtoSceneInstance[scene, g, RandomSeeding -> 1],
    {Directive[StandardGray], ProtoSegment[pA, pB], pA -> StandardRed, pB -> StandardBlue},
    PlotLabel -> "all shortest paths", ImageSize -> Medium]]
```
