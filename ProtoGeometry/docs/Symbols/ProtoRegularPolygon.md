---
Template: Symbol
Name: ProtoRegularPolygon
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoRegularPolygon
Keywords: [regular polygon, equilateral triangle, square, diagonal, symbolic object, scene]
SeeAlso: [RandomProtoRegularPolygon, ProtoRegularPolygonQ, ProtoSegment, ProtoScene]
---

## Usage

<code>[ProtoRegularPolygon]()[{*a1*, …, *am*}, *n*]</code> is the family of the regular *n*-gons whose *k*-th diagonals have length *ak*.

## Details & Options

A member is a cyclic sequence of distinct corners *v₁*, …, *vₙ* with *d(vᵢ, vᵢ₊ₖ)* the same for every *i*, and joined by shortest paths. The *k*-th entry is an integer, a range {*lo*, *hi*} or [Automatic](), as in [RandomProtoRegularPolygon](); at most ⌊*n*/2⌋ entries are given.

[ProtoRegularPolygon]() is a symbolic object: [RandomProtoRegularPolygon]() draws members, each as the closed vertex sequence along its sides, and [ProtoRegularPolygonQ]() tests corners. In an [ProtoScene]() it is a construction whose realisations are the members.

The polygon through given corners *p1*, …, *pn* is the closed polyline <code>[ProtoSegment]()[*p1*, …, *pn*, *p1*]</code>.

## Basic Examples

An equilateral triangle of side 4 through the centre of the grid:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]},
  {seq = RandomProtoRegularPolygon[g, ProtoRegularPolygon[{4}, 3], "From" -> 45, RandomSeeding -> 5]},
  ProtoSubstrateHighlight[g, {ProtoWalk[Append[seq, First @ seq]], 45}, ImageSize -> Medium]]
```

In a scene: the squares of side 2 on the grid, all 228 of them:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]},
  Length @ RandomProtoSceneInstance[ProtoScene[{sq}, {sq == ProtoRegularPolygon[{2, Automatic}, 4]}], g, All]]
```
