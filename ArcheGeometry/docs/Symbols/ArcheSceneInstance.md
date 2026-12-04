---
Template: Symbol
Name: ArcheSceneInstance
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheSceneInstance
Keywords: [scene, instance, binding, solution, branch]
SeeAlso: [RandomArcheSceneInstance, ArcheScene, ArcheScenePlot, ArcheSubstrateHighlight, ArcheSceneViewer]
RelatedGuides: [EuclideanArcheGeometry]
---

## Usage

<code>[ArcheSceneInstance]()[*bindings*]</code> is an instance of a scene: the association *bindings* of each object to its value on a graph.

<code>[ArcheSceneInstance]()[*inst*, *x*]</code> gives the value of the object *x* in the instance *inst*.

<code>[ArcheSceneInstance]()[*inst*, {*x1*, *x2*, …}]</code> gives the values of several objects.

## Details & Options

The accessor also accepts an instantiated [ArcheScene]().
Its saved binding association is read in the same way.

An instance is one branch of an [ArcheScene](): a choice of one realisation for each construction, with every assertion true. [RandomArcheSceneInstance]() draws instances, one by default, a list with a count or `All`.

A value is what the construction realised on the graph:

| Construction | Value |
|---|---|
| a point, a midpoint, an intersection point | a vertex |
| a segment, a half-line, a line | a vertex list, in order |
| a circle | a cyclic vertex list, its first vertex not repeated |
| a region | a vertex list |

An object the instance does not bind gives `Missing["KeyAbsent", x]`. With `"Steps" -> k` an instance is partial, binding only the objects of the first *k* steps. A bare association of bindings is read the same way.

## Basic Examples

One instance of Euclid I.1 and the values of its points:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Medium"]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 3], RandomSeeding -> 2]},
  {scene = ArcheScene[{pA, pB, cA, cB, meet}, {pA == ArchePoint[a], pB == ArchePoint[b],
     cA == ArcheCircle[pA, {3, 4}], cB == ArcheCircle[pB, {3, 4}], meet == ArchePoint[ArcheIntersection[cA, cB]]}]},
  ArcheSceneInstance[RandomArcheSceneInstance[scene, g, RandomSeeding -> 1], {pA, pB, meet}]]
```

The values of one instance, drawn. A circle is closed by repeating its first vertex:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Medium", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 3], RandomSeeding -> 2]},
  {scene = ArcheScene[{pA, pB, cA, cB, meet}, {pA == ArchePoint[a], pB == ArchePoint[b],
     cA == ArcheCircle[pA, 3], cB == ArcheCircle[pB, 3], meet == ArchePoint[ArcheIntersection[cA, cB]]}]},
  {inst = RandomArcheSceneInstance[scene, g, RandomSeeding -> 1]},
  ArcheSubstrateHighlight[g,
    Join[ArcheWalk[Append[#, First @ #]] & /@ ArcheSceneInstance[inst, {cA, cB}], ArcheSceneInstance[inst, {pA, pB, meet}]],
    ImageSize -> Medium]]
```

## Scope

An instance holds an association:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {scene = ArcheScene[{pA, pB, seg}, {pA == ArchePoint[a], pB == ArchePoint[], ArcheDistance[pA, pB] == 2, seg == ArcheSegment[pA, pB]}]},
  RandomArcheSceneInstance[scene, g, RandomSeeding -> 1]]
```

A bare association is read the same way:

```wl
ArcheSceneInstance[<|pA -> 45, pB -> 47|>, {pA, pB}]
```

## Properties and Relations

The values of one object across all instances. A vertex two steps along an axis is reached by one shortest path, a diagonal vertex by two, so the diagonal vertices occur twice:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {scene = ArcheScene[{pA, pB, seg}, {pA == ArchePoint[a], pB == ArchePoint[], ArcheDistance[pA, pB] == 2, seg == ArcheSegment[pA, pB]}]},
  {counts = Counts[ArcheSceneInstance[#, pB] & /@ RandomArcheSceneInstance[scene, g, All]]},
  ArcheSubstrateHighlight[g, {counts, a}, PlotLabel -> Sort @ Values[counts], ImageSize -> Medium]]
```

## Possible Issues

An object the instance does not bind is missing. A partial instance after the first step has no segment:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {scene = ArcheScene[{pA, pB, seg}, {ArcheSceneStep[{pA == ArchePoint[a], pB == ArchePoint[], ArcheDistance[pA, pB] == 2}],
     ArcheSceneStep[{seg == ArcheSegment[pA, pB]}]}]},
  ArcheSceneInstance[RandomArcheSceneInstance[scene, g, "Steps" -> 1, RandomSeeding -> 1], {pB, seg}]]
```
