---
Template: Symbol
Name: RandomProtoSection
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/RandomProtoSection
Keywords: [section, partial section, section extension, continuous section, sampling]
SeeAlso: [ProtoSection, ProtoSectionQ, ProtoContinuousSectionQ, ProtoParallelSectionQ, RandomProtoFiberedGraph, RandomProtoConnection, ProtoFiberedGraphHighlight]
RelatedGuides: [ProtoFiberBundles]
RelatedTutorials: [ProtoBundles]
---

## Usage

<code>[RandomProtoSection]()[*fib*]</code> gives a random [ProtoSection]() of *fib* over the whole base.

<code>[RandomProtoSection]()[*fib*, {*p₁*, *p₂*, …}]</code> gives a random section over the base vertices *pᵢ*.

<code>[RandomProtoSection]()[*fib*, [ProtoSection]()[*s*]]</code> extends the partial section *s* to the whole base, keeping its values.

<code>[RandomProtoSection]()[*fib*, *spec*, *n*]</code> gives a list of *n* distinct sections; *spec* may be omitted.

## Details & Options

A section chooses one vertex *s(p)* in the fiber over each *p*. Without conditions there are *∏ₚ |Fₚ|* sections over the whole base.

With `Properties -> {"Continuous"}` every base edge *pq* of the domain goes to a total edge *s(p)s(q)*. A continuous section is a copy of its domain inside the total graph, and it may not exist.

The count *n* can be `n`, `UpTo[n]` or `All`. Without a count the result is one section; when none exists, or fewer than *n*, the result is `{}`. The section over an empty domain is `ProtoSection[<||>]`.

The draws are not uniform over the continuous sections.

Options:

| Option | Default | Values |
|---|---|---|
| [Properties]() | `{}` | `{}` for all sections, `{"Continuous"}` for continuous ones |
| `"NextVertexFunction"` | `Automatic` | random order; `Identity` the vertex order; a function choosing or ordering the candidates in a fiber |
| [RandomSeeding]() | `Automatic` | an integer or a string for a reproducible draw; `Inherited` to draw from the current random state |

## Basic Examples

A random section of a fibered graph over the 4 × 4 grid:

```wl
With[{fib = RandomProtoFiberedGraph[GridGraph[{4, 4}], "VerticalVertexCount" -> {1, 3}, RandomSeeding -> 1]},
  ProtoFiberedGraphHighlight[fib, {RandomProtoSection[fib, RandomSeeding -> 1]}, ImageSize -> Medium]]
```

On the product double covering, the value {6, 1} over 6 extends continuously only to the sheet through it:

```wl
With[{fib = ProtoFiberedGraph[GraphProduct[GridGraph[{4, 4}], Graph[{1, 2}, {}], "Cartesian"], First]},
  {s = ProtoSection[<|6 -> {6, 1}|>]},
  {ext = RandomProtoSection[fib, s, Properties -> {"Continuous"}, RandomSeeding -> 1]},
  GraphicsRow[{ProtoFiberedGraphHighlight[fib, {s}], ProtoFiberedGraphHighlight[fib, {ext, s}]}]]
```

## Scope

A section over the first row of the grid:

```wl
With[{fib = ProtoFiberedGraph[GraphProduct[GridGraph[{4, 4}], Graph[{1, 2}, {}], "Cartesian"], First]},
  RandomProtoSection[fib, {1, 2, 3, 4}, RandomSeeding -> 1]]
```

All sections. Their number is the product of the fiber sizes:

```wl
With[{fib = RandomProtoFiberedGraph[GridGraph[{3, 3}], "VerticalVertexCount" -> {1, 3}, RandomSeeding -> 1]},
  {Length @ RandomProtoSection[fib, All], Times @@ (VertexCount /@ ProtoFibers[fib])}]
```

## Options

### Properties

The product double covering of the grid has 2¹⁶ sections and 2 continuous ones, its sheets:

```wl
With[{fib = ProtoFiberedGraph[GraphProduct[GridGraph[{4, 4}], Graph[{1, 2}, {}], "Cartesian"], First]},
  Length /@ {RandomProtoSection[fib, All], RandomProtoSection[fib, All, Properties -> {"Continuous"}]}]
```

### RandomSeeding

A fixed seed gives the same draw whatever [SeedRandom]() has set:

```wl
With[{fib = RandomProtoFiberedGraph[GridGraph[{3, 3}], "VerticalVertexCount" -> {1, 3}, RandomSeeding -> 1]},
  Table[SeedRandom[k]; RandomProtoSection[fib, RandomSeeding -> 7], {k, 2}]]
```

## Possible Issues

A continuous partial section need not extend. The values below lie over two vertices that are not adjacent, so the partial section is continuous; they lie on different sheets, so no continuous section joins them. Without the condition the extension exists:

```wl
With[{fib = ProtoFiberedGraph[GraphProduct[GridGraph[{4, 4}], Graph[{1, 2}, {}], "Cartesian"], First]},
  {s = ProtoSection[<|1 -> {1, 1}, 16 -> {16, 2}|>]},
  {ProtoContinuousSectionQ[fib, s], RandomProtoSection[fib, s, Properties -> {"Continuous"}, RandomSeeding -> 1],
   ProtoSectionQ[fib, RandomProtoSection[fib, s, RandomSeeding -> 1]]}]
```

A random double covering that exchanges the sheets around a square has no continuous section:

```wl
With[{fib = RandomProtoFiberedGraph[GridGraph[{4, 4}],
    Properties -> {"Covering"}, "VerticalVertexCount" -> {2}, RandomSeeding -> 1]},
  RandomProtoSection[fib, All, Properties -> {"Continuous"}]]
```
