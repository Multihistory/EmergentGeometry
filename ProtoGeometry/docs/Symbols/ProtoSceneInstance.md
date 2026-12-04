---
Template: Symbol
Name: ProtoSceneInstance
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoSceneInstance
Keywords: [scene, instance, binding, solution, branch]
SeeAlso: [RandomProtoSceneInstance, ProtoScene, ProtoScenePlot, ProtoSubstrateHighlight, ProtoSceneViewer]
RelatedGuides: [EuclideanProtoGeometry]
---

## Usage

<code>[ProtoSceneInstance]()[*bindings*]</code> is an instance of a scene: the association *bindings* of each object to its value on a graph.

<code>[ProtoSceneInstance]()[*inst*, *x*]</code> gives the value of the object *x* in the instance *inst*.

<code>[ProtoSceneInstance]()[*inst*, {*x1*, *x2*, …}]</code> gives the values of several objects.

## Details & Options

The accessor also accepts an instantiated [ProtoScene]().
Its saved binding association is read in the same way.

An instance is one branch of an [ProtoScene](): a choice of one realisation for each construction, with every assertion true. [RandomProtoSceneInstance]() draws instances, one by default, a list with a count or `All`.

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
With[{g = ProtoSubstrate["SquareGridGraph", "Medium"]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 3], RandomSeeding -> 2]},
  {scene = ProtoScene[{pA, pB, cA, cB, meet}, {pA == ProtoPoint[a], pB == ProtoPoint[b],
     cA == ProtoCircle[pA, {3, 4}], cB == ProtoCircle[pB, {3, 4}], meet == ProtoPoint[ProtoIntersection[cA, cB]]}]},
  ProtoSceneInstance[RandomProtoSceneInstance[scene, g, RandomSeeding -> 1], {pA, pB, meet}]]
```

The values of one instance, drawn. A circle is closed by repeating its first vertex:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Medium", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 3], RandomSeeding -> 2]},
  {scene = ProtoScene[{pA, pB, cA, cB, meet}, {pA == ProtoPoint[a], pB == ProtoPoint[b],
     cA == ProtoCircle[pA, 3], cB == ProtoCircle[pB, 3], meet == ProtoPoint[ProtoIntersection[cA, cB]]}]},
  {inst = RandomProtoSceneInstance[scene, g, RandomSeeding -> 1]},
  ProtoSubstrateHighlight[g,
    Join[ProtoWalk[Append[#, First @ #]] & /@ ProtoSceneInstance[inst, {cA, cB}], ProtoSceneInstance[inst, {pA, pB, meet}]],
    ImageSize -> Medium]]
```

## Scope

An instance holds an association:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {scene = ProtoScene[{pA, pB, seg}, {pA == ProtoPoint[a], pB == ProtoPoint[], ProtoDistance[pA, pB] == 2, seg == ProtoSegment[pA, pB]}]},
  RandomProtoSceneInstance[scene, g, RandomSeeding -> 1]]
```

A bare association is read the same way:

```wl
ProtoSceneInstance[<|pA -> 45, pB -> 47|>, {pA, pB}]
```

## Properties and Relations

The values of one object across all instances. A vertex two steps along an axis is reached by one shortest path, a diagonal vertex by two, so the diagonal vertices occur twice:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {scene = ProtoScene[{pA, pB, seg}, {pA == ProtoPoint[a], pB == ProtoPoint[], ProtoDistance[pA, pB] == 2, seg == ProtoSegment[pA, pB]}]},
  {counts = Counts[ProtoSceneInstance[#, pB] & /@ RandomProtoSceneInstance[scene, g, All]]},
  ProtoSubstrateHighlight[g, {counts, a}, PlotLabel -> Sort @ Values[counts], ImageSize -> Medium]]
```

## Possible Issues

An object the instance does not bind is missing. A partial instance after the first step has no segment:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {scene = ProtoScene[{pA, pB, seg}, {ProtoSceneStep[{pA == ProtoPoint[a], pB == ProtoPoint[], ProtoDistance[pA, pB] == 2}],
     ProtoSceneStep[{seg == ProtoSegment[pA, pB]}]}]},
  ProtoSceneInstance[RandomProtoSceneInstance[scene, g, "Steps" -> 1, RandomSeeding -> 1], {pB, seg}]]
```
