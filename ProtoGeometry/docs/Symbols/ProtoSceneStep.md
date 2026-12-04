---
Template: Symbol
Name: ProtoSceneStep
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoSceneStep
Keywords: [scene, step, construction, label]
SeeAlso: [ProtoScene, RandomProtoSceneInstance, ProtoSceneViewer, ProtoSceneInstance]
RelatedGuides: [EuclideanProtoGeometry]
---

## Usage

<code>[ProtoSceneStep]()[{*hyp1*, *hyp2*, …}]</code> is one construction step of an [ProtoScene](): the hypotheses *hyp1*, *hyp2*, … taken together.

<code>[ProtoSceneStep]()[{*hyp1*, …}, *label*]</code> is a step with the label *label*.

## Details & Options

The steps of a scene are carried out in the order written. A step can hold several constructions and the assertions on them.

Without [ProtoSceneStep](), [ProtoScene]() orders the constructions by their dependencies, and its `"DependencyGraph"` is a graph; with it, the order is the one written and the `"DependencyGraph"` is `None`.

<code>[RandomProtoSceneInstance]()[*scene*, *g*, "Steps" -> *k*]</code> stops after the first *k* steps and gives a partial instance. [ProtoSceneViewer]() moves through a scene step by step, showing the labels.

## Basic Examples

Two labelled steps: a second point at distance 3 from the centre, then a segment to it:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {scene = ProtoScene[{pA, pB, seg},
     {ProtoSceneStep[{pA == ProtoPoint[a], pB == ProtoPoint[], ProtoDistance[pA, pB] == 3}, "two points"],
      ProtoSceneStep[{seg == ProtoSegment[pA, pB]}, "the segment"]}]},
  {inst = RandomProtoSceneInstance[scene, g, RandomSeeding -> 1]},
  ProtoSubstrateHighlight[g, {ProtoWalk[ProtoSceneInstance[inst, seg]], ProtoSceneInstance[inst, pA], ProtoSceneInstance[inst, pB]},
    PlotLabel -> scene["Labels"], ImageSize -> Medium]]
```

After the first step only the points are bound. The 12 vertices of the shell give 12 partial instances; the 28 complete ones add a shortest path to each:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  {scene = ProtoScene[{pA, pB, seg},
     {ProtoSceneStep[{pA == ProtoPoint[a], pB == ProtoPoint[], ProtoDistance[pA, pB] == 3}, "two points"],
      ProtoSceneStep[{seg == ProtoSegment[pA, pB]}, "the segment"]}]},
  {RandomProtoSceneInstance[scene, g, "Steps" -> 1, RandomSeeding -> 1],
   Length @ RandomProtoSceneInstance[scene, g, All, "Steps" -> 1], Length @ RandomProtoSceneInstance[scene, g, All]}]
```

## Properties and Relations

Written steps replace the steps read off the dependencies:

```wl
{ProtoScene[{pA, pB, seg}, {pA == ProtoPoint[45], pB == ProtoPoint[48], seg == ProtoSegment[pA, pB]}]["Steps"],
 ProtoScene[{pA, pB, seg},
   {ProtoSceneStep[{pA == ProtoPoint[45]}], ProtoSceneStep[{pB == ProtoPoint[48], seg == ProtoSegment[pA, pB]}]}]["Steps"]}
```
