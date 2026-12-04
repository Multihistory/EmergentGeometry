---
Template: Symbol
Name: ArcheGeometricTest
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheGeometricTest
SeeAlso: [ArcheGeometricAssertion, ArcheMemberQ, ArcheDistance, ArcheScene]
RelatedGuides: [EuclideanArcheGeometry]
---

## Usage

<code>[ArcheGeometricTest]()[*g*, *assertion*]</code> decides the [ArcheGeometricAssertion]() *assertion* on the graph *g*, giving `True` or `False`.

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
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 4], RandomSeeding -> 1]},
  {ArcheGeometricTest[g, ArcheGeometricAssertion[{a, ArcheSegment[a, b]}, "Member"]],
   ArcheGeometricTest[g, ArcheGeometricAssertion[{b, ArcheBall[a, 3]}, "Member"]]}]
```

Each vertex of the bisector of *a* and *b* is as far from *a* as from *b*:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 4], RandomSeeding -> 1]},
  Table[ArcheGeometricTest[g, ArcheGeometricAssertion[{{a, v}, {b, v}}, "EqualDistance"]], {v, FindArcheBisectingHyperplane[g, a, b]}]]
```

## Scope

`"Distinct"` on lists of vertices:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  ArcheGeometricTest[g, ArcheGeometricAssertion[#, "Distinct"]] & /@ {{a, a + 1}, {a, a}, {a}, {}}]
```

## Possible Issues

A symbol that is not a vertex leaves the test unevaluated:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {a = First @ GraphCenter[g]},
  Head @ ArcheGeometricTest[g, ArcheGeometricAssertion[{a, x}, "Distinct"]]]
```
