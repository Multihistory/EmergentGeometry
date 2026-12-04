---
Template: Symbol
Name: ArcheGeometricAssertion
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheGeometricAssertion
SeeAlso: [ArcheGeometricTest, ArcheScene, ArcheMemberQ]
RelatedGuides: [EuclideanArcheGeometry]
---

## Usage

<code>[ArcheGeometricAssertion]()[*objects*, *property*]</code> is the statement that *objects* have the geometric *property*, to be decided on a graph.

## Details & Options

The assertion is symbolic. [ArcheGeometricTest]() decides it on a graph. In the hypotheses of an [ArcheScene]() the scene supplies the graph once the objects are bound, and keeps only the instances where the assertion holds.

| Property | Objects | Holds when |
|---|---|---|
| `"Distinct"` | {*v1*, *v2*, …} | the vertices are pairwise different |
| `"Member"` | {*v*, *obj*} | *v* lies in the support of *obj* |
| `"EqualDistance"` | {{*p*, *q*}, {*r*, *s*}} | *d(p, q) = d(r, s) < ∞* |

An assertion with an unknown property, or with objects not yet bound, is not decided.

## Basic Examples

Two assertions about the centre *a* of the square grid and a vertex *b* at distance 4:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 4], RandomSeeding -> 1]},
  {ArcheGeometricTest[g, ArcheGeometricAssertion[{a, ArcheSegment[a, b]}, "Member"]],
   ArcheGeometricTest[g, ArcheGeometricAssertion[{b, ArcheBall[a, 3]}, "Member"]]}]
```

In a scene: the points *p* of the circle of radius 4 about *a* that are as far from *b* as from *a*. They are the apexes of the equilateral triangles on *ab*:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 4], RandomSeeding -> 1]},
  {scene = ArcheScene[{p}, {p == ArchePoint[ArcheShell[a, 4]], ArcheGeometricAssertion[{{a, p}, {b, p}}, "EqualDistance"]}]},
  {apexes = ArcheSceneInstance[#, p] & /@ RandomArcheSceneInstance[scene, g, All]},
  ArcheSubstrateHighlight[g, {ArcheShell[a, 4], ArcheShell[b, 4], apexes, {a, b}}, ImageSize -> Medium]]
```

## Possible Issues

An unknown property is not decided, and the test stays unevaluated:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  Head @ ArcheGeometricTest[g, ArcheGeometricAssertion[{a, a + 1}, "Collinear"]]]
```
