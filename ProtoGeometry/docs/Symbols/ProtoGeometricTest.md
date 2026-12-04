---
Template: Symbol
Name: ProtoGeometricTest
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoGeometricTest
SeeAlso: [ProtoGeometricAssertion, ProtoMemberQ, ProtoDistance, ProtoScene]
RelatedGuides: [EuclideanProtoGeometry]
---

## Usage

<code>[ProtoGeometricTest]()[*g*, *assertion*]</code> decides the [ProtoGeometricAssertion]() *assertion* on the graph *g*, giving `True` or `False`.

## Details & Options

The graph is finite, simple, undirected and unweighted.

| Property | Gives `True` when |
|---|---|
| `"Distinct"` | the vertices are pairwise different; the empty list and a single vertex pass |
| `"Member"` | the vertex lies where the density of the object is not zero |
| `"EqualDistance"` | the two distances are equal and finite |

Two infinite distances are not equal for `"EqualDistance"`.

An unknown property, an object that is not a vertex, or an unbound symbol leaves the test unevaluated.

## Basic Examples

The centre of the square grid lies on a segment from it, and a vertex at distance 4 does not lie in the ball of radius 3:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 4], RandomSeeding -> 1]},
  {ProtoGeometricTest[g, ProtoGeometricAssertion[{a, ProtoSegment[a, b]}, "Member"]],
   ProtoGeometricTest[g, ProtoGeometricAssertion[{b, ProtoBall[a, 3]}, "Member"]]}]
```

Each vertex of the bisector of *a* and *b* is as far from *a* as from *b*:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 4], RandomSeeding -> 1]},
  Table[ProtoGeometricTest[g, ProtoGeometricAssertion[{{a, v}, {b, v}}, "EqualDistance"]], {v, FindProtoBisectingHyperplane[g, a, b]}]]
```

## Scope

`"Distinct"` on lists of vertices:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  ProtoGeometricTest[g, ProtoGeometricAssertion[#, "Distinct"]] & /@ {{a, a + 1}, {a, a}, {a}, {}}]
```

## Possible Issues

A symbol that is not a vertex leaves the test unevaluated:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  Head @ ProtoGeometricTest[g, ProtoGeometricAssertion[{a, x}, "Distinct"]]]
```
