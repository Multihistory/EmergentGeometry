---
Template: Symbol
Name: ArcheSceneStep
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheSceneStep
Keywords: [scene, step, construction, label]
SeeAlso: [ArcheScene, RandomArcheSceneInstance, ArcheSceneViewer, ArcheSceneInstance]
RelatedGuides: [EuclideanArcheGeometry]
---

## Usage

<code>[ArcheSceneStep]()[{*hyp1*, *hyp2*, …}]</code> is one construction step of an [ArcheScene](): the hypotheses *hyp1*, *hyp2*, … taken together.

<code>[ArcheSceneStep]()[{*hyp1*, …}, *label*]</code> is a step with the label *label*.

## Details & Options

The steps of a scene are carried out in the order written. A step can hold several constructions and the assertions on them.

Without [ArcheSceneStep](), [ArcheScene]() orders the constructions by their dependencies, and its `"DependencyGraph"` is a graph; with it, the order is the one written and the `"DependencyGraph"` is `None`.

<code>[RandomArcheSceneInstance]()[*scene*, *g*, "Steps" -> *k*]</code> stops after the first *k* steps and gives a partial instance. [ArcheSceneViewer]() moves through a scene step by step, showing the labels.

## Basic Examples

Two labelled steps: a second point at distance 3 from the centre, then a segment to it:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {scene = ArcheScene[{pA, pB, seg},
     {ArcheSceneStep[{pA == ArchePoint[a], pB == ArchePoint[], ArcheDistance[pA, pB] == 3}, "two points"],
      ArcheSceneStep[{seg == ArcheSegment[pA, pB]}, "the segment"]}]},
  {inst = RandomArcheSceneInstance[scene, g, RandomSeeding -> 1]},
  ArcheSubstrateHighlight[g, {ArcheWalk[ArcheSceneInstance[inst, seg]], ArcheSceneInstance[inst, pA], ArcheSceneInstance[inst, pB]},
    PlotLabel -> scene["Labels"], ImageSize -> Medium]]
```

After the first step only the points are bound. The 12 vertices of the shell give 12 partial instances; the 28 complete ones add a shortest path to each:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {scene = ArcheScene[{pA, pB, seg},
     {ArcheSceneStep[{pA == ArchePoint[a], pB == ArchePoint[], ArcheDistance[pA, pB] == 3}, "two points"],
      ArcheSceneStep[{seg == ArcheSegment[pA, pB]}, "the segment"]}]},
  {RandomArcheSceneInstance[scene, g, "Steps" -> 1, RandomSeeding -> 1],
   Length @ RandomArcheSceneInstance[scene, g, All, "Steps" -> 1], Length @ RandomArcheSceneInstance[scene, g, All]}]
```

## Properties and Relations

Written steps replace the steps read off the dependencies:

```wl
{ArcheScene[{pA, pB, seg}, {pA == ArchePoint[45], pB == ArchePoint[48], seg == ArcheSegment[pA, pB]}]["Steps"],
 ArcheScene[{pA, pB, seg},
   {ArcheSceneStep[{pA == ArchePoint[45]}], ArcheSceneStep[{pB == ArchePoint[48], seg == ArcheSegment[pA, pB]}]}]["Steps"]}
```
