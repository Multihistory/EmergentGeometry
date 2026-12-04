---
Template: Symbol
Name: ProtoSubstrateHighlight
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoSubstrateHighlight
Keywords: [visualization, highlight, density, palette, figure]
SeeAlso: [ProtoMeasurement, ProtoWalk, ProtoScenePlot, ProtoSceneViewer, ProtoSubstrate, HighlightGraph]
RelatedGuides: [EuclideanProtoGeometry]
---

## Usage

<code>[ProtoSubstrateHighlight]()[*g*, {*obj1*, *obj2*, …}]</code> draws the objects on the graph *g*, the *i*-th in the *i*-th palette colour, a later one over an earlier.

<code>[ProtoSubstrateHighlight]()[*g*, *obj*]</code> draws one object.

## Details & Options

[ProtoSubstrateHighlight]() is the graph analogue of [HighlightGraph]() for densities. Every object becomes a vertex density and an edge density:

| Object | Vertex density | Edge density |
|---|---|---|
| a vertex *v* | 1 at *v* | none |
| a density `<\|v -> m, …\|>` | the masses *m* | none |
| a vertex list | 1 on each vertex; a list that is a path in its own order is drawn as the walk | none, or the walk |
| <code>[ProtoWalk]()[{*v1*, …, *vk*}]</code> | the visits | the traversals of its steps |
| a family: [ProtoSegment](), [ProtoHalfLine](), [ProtoCircle](), [ProtoGeodesic](), [ProtoEllipse](), … | `"VertexDensity"` of [ProtoMeasurement](); one member is drawn as its walk | `"EdgeDensity"` |
| a region: [ProtoBall](), [ProtoShell](), [ProtoTube](), [ProtoIntersection](), … | `"VertexDensity"` | none |
| a subgraph of *g* | 1 on each vertex | 1 on each edge |
| a directed path or cycle, a walk graph | the visits | the traversals, drawn as the walk |
| a directed acyclic graph | the source-to-sink paths through each vertex | the paths through each edge |
| any other directed graph | 1 on each vertex | 1 on each edge |
| a list of such objects | the sum, in one colour | the sum |

An object with edges is drawn as a line, the stroke along each edge growing with its count; any other object as dots on its vertices, sized by mass. A mass of 1 draws at the substrate's own vertex size and edge thickness, in the object's colour; the heaviest mass of an object draws at the top of the range, by default 3 times the base size for a dot and 4 times for a stroke. The opacity follows mass over the heaviest mass, along `"OpacityRange"`.

A negative mass is drawn as an empty ring, a positive one as a filled dot; a zero mass is not drawn.

Where objects overlap, their strengths add and their colours blend.

In the list, a [Directive]() styles every object after it, and `obj -> style` one object. A colour there replaces the palette colour. An [Arrowheads]() spec there ends a walk with an open head in the walk's colour: <code>[Arrowheads]()[[Automatic]()]</code> at a fixed size, any other spec sized and placed as for [Arrow]().

| Option | Default | Values |
|---|---|---|
| `"OpacityRange"` | `{0.4, 1.}` | `None`, a value, or {*min*, *max*} |
| `"ThicknessRange"` | `Automatic` | `None`, a base, or {*base*, *top*}, in printer points |
| `"PointSizeRange"` | `Automatic` | `None`, a base, or {*base*, *top*}, in printer points |
| `"Palette"` | `Automatic` | a list of colours; `Automatic` is [ColorData]()[112] |

Options of [Graph]() are passed on.

## Basic Examples

A ball, a segment and a vertex on the square grid and the square mesh:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {b = RandomProtoPoint[g, ProtoShell[c, 5], RandomSeeding -> 1]},
    ProtoSubstrateHighlight[g, {ProtoBall[c, 2], ProtoSegment[c, b], b}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

A density is drawn by its masses. The number of shortest paths from the centre through each vertex of the ball of radius 4:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {ball = Keys @ ProtoMeasurement[g, ProtoBall[c, 4], "VertexDensity"]},
  ProtoSubstrateHighlight[g, AssociationMap[ProtoMeasurement[g, ProtoSegment[c, #], "Cardinality"] &, ball], ImageSize -> Medium]]
```

Two segments from the centre and a walk between their ends, with an arrowhead at its end. Where objects meet, their colours blend:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {p = RandomProtoPoint[g, ProtoShell[c, 4], RandomSeeding -> 1]}, {q = RandomProtoPoint[g, ProtoShell[c, 4], RandomSeeding -> 14]},
  ProtoSubstrateHighlight[g, {ProtoSegment[c, p], ProtoSegment[c, q], ProtoWalk[RandomProtoSegment[g, p, q, RandomSeeding -> 1]] -> Arrowheads[Automatic]},
    ImageSize -> Medium]]
```

## Scope

A negative mass is an empty ring. The boundary of a walk from *p* to *q* is *q* minus *p*:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {p = RandomProtoPoint[g, ProtoShell[c, 3], RandomSeeding -> 1]}, {q = RandomProtoPoint[g, ProtoShell[c, 3], RandomSeeding -> 2]},
  ProtoSubstrateHighlight[g, {ProtoWalk[RandomProtoSegment[g, p, q, RandomSeeding -> 1]], <|q -> 1, p -> -1|>}, ImageSize -> Medium]]
```

The difference of two balls: dots on the first, rings on the second, nothing where they cancel:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 3], RandomSeeding -> 1]},
  ProtoSubstrateHighlight[g, {ProtoUnion[ProtoBall[a, 3], -ProtoMeasurement[g, ProtoBall[b, 3], "VertexDensity"]]}, ImageSize -> Medium]]
```

A [Directive]() colours the objects after it; a rule colours one:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  ProtoSubstrateHighlight[g, {Directive[StandardBlue], ProtoShell[c, 2], ProtoShell[c, 4], c -> StandardRed}, ImageSize -> Medium]]
```

An [Arrowheads]() directive ends a walk with a head: `Automatic` at a fixed size, `Small` and `Large` as for [Arrow]():

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {w = ProtoWalk[RandomProtoSegment[g, c, RandomProtoPoint[g, ProtoShell[c, 5], RandomSeeding -> 1], RandomSeeding -> 1]]},
  GraphicsRow[ProtoSubstrateHighlight[g, {w -> #}] & /@ {Arrowheads[Automatic], Arrowheads[Small], Arrowheads[Large]}]]
```

## Options

### ThicknessRange

A wider range makes the busy edges of a segment stand out:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {seg = ProtoSegment[c, RandomProtoPoint[g, ProtoShell[c, 6], RandomSeeding -> 1]]},
  GraphicsRow[{ProtoSubstrateHighlight[g, {seg}], ProtoSubstrateHighlight[g, {seg}, "ThicknessRange" -> {1, 8}]}]]
```

### Palette

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  ProtoSubstrateHighlight[g, Table[ProtoShell[c, r], {r, 1, 4}], "Palette" -> {StandardRed, StandardOrange, StandardGreen, StandardBlue},
    ImageSize -> Medium]]
```

## Properties and Relations

The list of all members of a segment draws as the segment:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[a, 4], RandomSeeding -> 1]},
  ProtoSubstrateHighlight[g, {RandomProtoSegment[g, a, b, All]}] === ProtoSubstrateHighlight[g, {ProtoSegment[a, b]}]]
```
