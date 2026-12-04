---
Template: Symbol
Name: ArcheRegularPolygon
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheRegularPolygon
Keywords: [regular polygon, equilateral triangle, square, diagonal, symbolic object, scene]
SeeAlso: [RandomArcheRegularPolygon, ArcheRegularPolygonQ, ArcheSegment, ArcheScene]
---

## Usage

<code>[ArcheRegularPolygon]()[{*a1*, …, *am*}, *n*]</code> is the family of the regular *n*-gons whose *k*-th diagonals have length *ak*.

## Details & Options

A member is a cyclic sequence of distinct corners *v₁*, …, *vₙ* with *d(vᵢ, vᵢ₊ₖ)* the same for every *i*, and joined by shortest paths. The *k*-th entry is an integer, a range {*lo*, *hi*} or [Automatic](), as in [RandomArcheRegularPolygon](); at most ⌊*n*/2⌋ entries are given.

[ArcheRegularPolygon]() is a symbolic object: [RandomArcheRegularPolygon]() draws members, each as the closed vertex sequence along its sides, and [ArcheRegularPolygonQ]() tests corners. In an [ArcheScene]() it is a construction whose realisations are the members.

The polygon through given corners *p1*, …, *pn* is the closed polyline <code>[ArcheSegment]()[*p1*, …, *pn*, *p1*]</code>.

## Basic Examples

An equilateral triangle of side 4 through the centre of the grid:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]},
  {seq = RandomArcheRegularPolygon[g, ArcheRegularPolygon[{4}, 3], "From" -> 45, RandomSeeding -> 5]},
  ArcheSubstrateHighlight[g, {ArcheWalk[Append[seq, First @ seq]], 45}, ImageSize -> Medium]]
```

In a scene: the squares of side 2 on the grid, all 228 of them:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]},
  Length @ RandomArcheSceneInstance[ArcheScene[{sq}, {sq == ArcheRegularPolygon[{2, Automatic}, 4]}], g, All]]
```
