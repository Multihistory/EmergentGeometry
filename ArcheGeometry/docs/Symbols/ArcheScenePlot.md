---
Template: Symbol
Name: ArcheScenePlot
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheScenePlot
Keywords: [scene, plot, instance, figure, segment, family]
SeeAlso: [ArcheScene, ArcheSceneInstance, RandomArcheSceneInstance, ArcheSubstrateHighlight, ArcheSceneViewer]
RelatedGuides: [EuclideanArcheGeometry]
---

## Usage

<code>[ArcheScenePlot]()[*instance*]</code> draws the saved realization of an instantiated [ArcheScene]().

<code>[ArcheScenePlot]()[*instance*, {*obj1*, *obj2*, …}]</code> draws selected saved objects or explicit geometry.

<code>[ArcheScenePlot]()[*scene*, *g*, *inst*]</code> draws the objects of *scene* bound in the instance *inst* on the graph *g*.

<code>[ArcheScenePlot]()[*scene*, *g*, *inst*, {*obj1*, *obj2*, …}]</code> draws the listed objects, their names read from *inst*.

## Details & Options

The objects are drawn with [ArcheSubstrateHighlight](), in declaration order, the *i*-th in the *i*-th palette colour. Objects the instance does not bind are left out.

A name draws its saved value: a point as a vertex, a segment, half-line or line as its walk, a circle, closed arc or regular polygon as its closed walk, a region as its vertex set. A token in the list draws the whole family at the saved values: <code>[ArcheSegment]()[*pA*, *pB*]</code> draws every shortest path between the saved points, not the one the instance chose.

The list is read as by [ArcheSubstrateHighlight](): a [Directive]() styles the objects after it, and `obj -> style` or <code>[Style]()[*obj*, …]</code> styles one object. [ArcheScenePlot]() takes the options of [ArcheSubstrateHighlight]() and of [Graph]().

[ArcheScenePlot]() does not solve the scene; [RandomArcheSceneInstance]() does. [ArcheSceneViewer]() steps through it interactively.

## Basic Examples

A point at distance 5 from the centre and a segment to it, drawn in the order the objects are declared:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
    {scene = ArcheScene[{seg, pA, pB},
       {pA == ArchePoint[a], pB == ArchePoint[], ArcheDistance[pA, pB] == 5, seg == ArcheSegment[pA, pB]}]},
    ArcheScenePlot[scene, g, RandomArcheSceneInstance[scene, g, RandomSeeding -> 1]]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

The saved segment, one shortest path, against the token at the saved points, all of them:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {scene = ArcheScene[{pA, pB, seg},
     {pA == ArchePoint[a], pB == ArchePoint[], ArcheDistance[pA, pB] == 5, seg == ArcheSegment[pA, pB]}]},
  {inst = RandomArcheSceneInstance[scene, g, RandomSeeding -> 1]},
  GraphicsRow[{ArcheScenePlot[scene, g, inst, {seg, pA, pB}],
    ArcheScenePlot[scene, g, inst, {ArcheSegment[pA, pB], pA, pB}]}]]
```

## Scope

A partial instance draws what it binds. After the first step there are only the points:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {scene = ArcheScene[{pA, pB, seg},
     {ArcheSceneStep[{pA == ArchePoint[a], pB == ArchePoint[], ArcheDistance[pA, pB] == 5}],
      ArcheSceneStep[{seg == ArcheSegment[pA, pB]}]}]},
  ArcheScenePlot[scene, g, RandomArcheSceneInstance[scene, g, "Steps" -> 1, RandomSeeding -> 1], ImageSize -> Medium]]
```

A saved region is drawn as its vertex set:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {scene = ArcheScene[{pA, disk}, {pA == ArchePoint[a], disk == ArcheBall[pA, 3]}]},
  ArcheScenePlot[scene, g, RandomArcheSceneInstance[scene, g, RandomSeeding -> 1], {disk, pA}, ImageSize -> Medium]]
```

A saved circle is drawn as a closed walk:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Medium", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {scene = ArcheScene[{pA, cA}, {pA == ArchePoint[a], cA == ArcheCircle[pA, {3, 4}]}]},
  ArcheScenePlot[scene, g, RandomArcheSceneInstance[scene, g, RandomSeeding -> 1], {cA, pA}, ImageSize -> Medium]]
```

## Options

Colours by [Directive]() and by rule, and a plot label:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {scene = ArcheScene[{pA, pB, seg},
     {pA == ArchePoint[a], pB == ArchePoint[], ArcheDistance[pA, pB] == 5, seg == ArcheSegment[pA, pB]}]},
  ArcheScenePlot[scene, g, RandomArcheSceneInstance[scene, g, RandomSeeding -> 1],
    {Directive[StandardGray], ArcheSegment[pA, pB], pA -> StandardRed, pB -> StandardBlue},
    PlotLabel -> "all shortest paths", ImageSize -> Medium]]
```
