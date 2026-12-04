---
Template: Symbol
Name: ProtoPlaneQ
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoPlaneQ
Keywords: [plane, hyperplane, bisector, separator, test]
SeeAlso: [ProtoPlane, RandomProtoPlane, FindProtoBisectingHyperplane, ProtoPerpendicularBisector, ProtoScene]
---

## Usage

<code>[ProtoPlaneQ]()[*g*, *h*, *p*, *q*]</code> gives `True` if the vertex set *h* is equidistant from *p* and *q* and separates them in *g*.

<code>[ProtoPlaneQ]()[*g*, *h*, *p*, *q*, *w*]</code> allows *|d(p, v) − d(q, v)| ≤ w* on *h*; <code>[ProtoPlaneQ]()[*g*, *h*, *p*, *q*, {*lo*, *hi*}]</code> allows *lo ≤ d(p, v) − d(q, v) ≤ hi*.

## Details & Options

*h* passes when *d(p, v) = d(q, v)* for every *v* in *h*, *p* and *q* are not in *h*, and every path from *p* to *q* meets *h*.

Minimality is not tested: the members of <code>[ProtoPlane]()[*p*, *q*]</code> pass, and so does every larger equidistant set, such as the whole bisector when it separates.

*h* is a vertex list, a density `<|v -> m, …|>` read as its support, or a list of vertex lists, which passes when each one does.

In an [ProtoScene](), `ProtoPlaneQ[h, p, q]` is the assertion that *h* is a plane of *p* and *q*.

## Basic Examples

A plane of 45 and 47 passes; with one vertex removed it no longer separates:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]},
  {plane = RandomProtoPlane[g, ProtoPlane[45, 47], RandomSeeding -> 1]},
  GraphicsRow @ Table[
    ProtoSubstrateHighlight[g, {h, 45, 47}, PlotLabel -> ProtoPlaneQ[g, h, 45, 47]], {h, {plane, Rest @ plane}}]]
```

The whole bisector passes too:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]},
  ProtoPlaneQ[g, FindProtoBisectingHyperplane[g, 45, 47], 45, 47]]
```

## Scope

At odd distance on the grid a plane lies in the window {−1, 1}, and passes only with *w* = 1:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]},
  {plane = RandomProtoPlane[g, ProtoPlane[45, 48, {-1, 1}], RandomSeeding -> 1]},
  {ProtoPlaneQ[g, plane, 45, 48], ProtoPlaneQ[g, plane, 45, 48, 1]}]
```

As an assertion in a scene. The bisector of 45 and 47 is a plane; the shell of radius 1 about 45 separates the points but is not equidistant from them, and the scene has no instance:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]},
  Table[
    Length @ RandomProtoSceneInstance[
      ProtoScene[{pA, pB, h}, {pA == ProtoPoint[45], pB == ProtoPoint[47], h == token, ProtoPlaneQ[h, pA, pB]}],
      g, All],
    {token, {ProtoPerpendicularBisector[pA, pB], ProtoShell[pA, 1]}}]]
```
