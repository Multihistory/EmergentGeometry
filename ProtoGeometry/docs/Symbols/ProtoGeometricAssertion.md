---
Template: Symbol
Name: ProtoGeometricAssertion
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoGeometricAssertion
SeeAlso: [ProtoGeometricTest, ProtoScene, ProtoMemberQ]
RelatedGuides: [EuclideanProtoGeometry]
---

## Usage

<code>[ProtoGeometricAssertion]()[*objects*, *property*]</code> is the statement that *objects* have the geometric *property*, to be decided on a graph.

## Details & Options

The assertion is symbolic. [ProtoGeometricTest]() decides it on a graph. In the hypotheses of an [ProtoScene]() the scene supplies the graph once the objects are bound, and keeps only the instances where the assertion holds.

| Property | Objects | Holds when |
|---|---|---|
| `"Distinct"` | {*v1*, *v2*, …} | the vertices are pairwise different |
| `"Member"` | {*v*, *obj*} | *v* lies in the support of *obj* |
| `"EqualDistance"` | {{*p*, *q*}, {*r*, *s*}} | *d(p, q) = d(r, s) < ∞* |

An assertion with an unknown property, or with objects not yet bound, is not decided.

## Basic Examples

Two assertions about the centre *a* of the square grid and a vertex *b* at distance 4:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 4], RandomSeeding -> 1]},
  {ProtoGeometricTest[g, ProtoGeometricAssertion[{a, ProtoSegment[a, b]}, "Member"]],
   ProtoGeometricTest[g, ProtoGeometricAssertion[{b, ProtoBall[a, 3]}, "Member"]]}]
```

In a scene: the points *p* of the circle of radius 4 about *a* that are as far from *b* as from *a*. They are the apexes of the equilateral triangles on *ab*:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 4], RandomSeeding -> 1]},
  {scene = ProtoScene[{p}, {p == ProtoPoint[ProtoShell[a, 4]], ProtoGeometricAssertion[{{a, p}, {b, p}}, "EqualDistance"]}]},
  {apexes = ProtoSceneInstance[#, p] & /@ RandomProtoSceneInstance[scene, g, All]},
  ProtoSubstrateHighlight[g, {ProtoShell[a, 4], ProtoShell[b, 4], apexes, {a, b}}, ImageSize -> Medium]]
```

## Possible Issues

An unknown property is not decided, and the test stays unevaluated:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  Head @ ProtoGeometricTest[g, ProtoGeometricAssertion[{a, a + 1}, "Collinear"]]]
```
