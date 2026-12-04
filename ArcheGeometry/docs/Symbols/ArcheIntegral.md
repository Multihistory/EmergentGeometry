---
Template: Symbol
Name: ArcheIntegral
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheIntegral
Keywords: [integral, line integral, region, value density, multi-object, fundamental theorem, flux, Gauss theorem, family of walks]
SeeAlso: [ArcheDifferential, ArcheCodifferential, ArcheAntiderivative, ArcheMeasurement, ArcheSegment, ArcheBall]
RelatedGuides: [ArcheAnalysis]
---

## Usage

<code>[ArcheIntegral]()[*f*, *obj*]</code> is the integral of the 0-form or 1-form *f* over the object *obj*: one sum over a region, or one sum along each member of a family of walks.

## Details & Options

Over a region *R* the integral of a 0-form is *Σ f(v)*, the sum over the vertices *v* of *R*. Along a walk *γ = (v₀, …, vₖ)* a 0-form gives *Σ f(vᵢ)*, both ends included, and a 1-form gives *Σ ω(vᵢ₋₁ → vᵢ)*.

The domain is any object that [ArcheMeasurement]() reads:

| *obj* | Integral |
|---|---|
| a region: a ball, shell, tube, a vertex, a vertex list, a density | one value, the sum over its support |
| a family of walks: a segment, ray, line, open arc | one value per member, a source-to-sink path of its `"Graph"` |

Polylines, closed arcs and circles are not families of alternative walks, and their integrals stay unevaluated.

*f* is a 0-form, an [Association]() *v* -> *x* or a function applied to each vertex, or a 1-form, an [Association]() `DirectedEdge[u, v] -> x` read antisymmetrically. A missing key counts as 0. <code>[ArcheDifferential]()[*h*]</code> is read as a 1-form; [ArcheCodifferential](), [ArcheAntiderivative]() and [ArcheDerivative]() as 0-forms.

Along a family of walks the integral is itself a multi-object, one value per member. [ArcheMeasurement]() reads:

| Reading | Region | Family of walks |
|---|---|---|
| `"Value"` | the sum over the support | the common value of the members, or the sorted list of their distinct values |
| `"ValueDensity"` | `<\|value -> 1\|>` | `<\|x -> number of members whose integral is x\|>` |
| `"Mean"` | the value | the mean over the members |
| `"Cardinality"` | 1 | the number of members |
| `"Flux"` | for a 1-form, its values on the edges entering the region minus those on the edges leaving it | — |

`All` gives the readings that apply.

The fundamental theorem: *∫ df = f(q) − f(p)* along every walk from *p* to *q*, so the integral of a differential along a segment has one value.

## Basic Examples

The integral of a differential along a segment. Each of its shortest paths has the integral *f(q) − f(p)*, so the value density is one atom, carrying all of them:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {p = First @ GraphCenter[g]},
    {q = RandomArchePoint[g, ArcheShell[p, 5], RandomSeeding -> 1], f = Mod[#^2, 11] &},
    ArcheSubstrateHighlight[g, {ArcheSegment[p, q], p, q},
      PlotLabel -> ArcheMeasurement[g, ArcheIntegral[ArcheDifferential[f], ArcheSegment[p, q]], "ValueDensity"]]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

The integral of a function along the same segment of the grid takes many values. Its value density counts the shortest paths with each value:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {p = First @ GraphCenter[g]},
  {q = RandomArchePoint[g, ArcheShell[p, 5], RandomSeeding -> 1]},
  {density = ArcheMeasurement[g, ArcheIntegral[Mod[#, 4] &, ArcheSegment[p, q]], "ValueDensity"]},
  BarChart[Values[density], ChartLabels -> Keys[density]]]
```

Over a region the integral is the sum over its support. The integral of 1 over a ball is its counting measure:

```wl
Table[
  With[{g = ArcheSubstrate[name, "Small"]}, {ball = ArcheBall[First @ GraphCenter[g], 3]},
    {ArcheMeasurement[g, ArcheIntegral[1 &, ball], "Value"], ArcheMeasurement[g, ball, "CountingMeasure"]}],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

## Scope

A ray has many far ends. Along each member the integral of a differential is *f(end) − f(p)*, so the value density has one atom per value of *f* at the far ends:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[name, "Small", "KeepCoordinates" -> True]}, {p = First @ GraphCenter[g]},
    {ray = ArcheHalfLine[p, RandomArchePoint[g, ArcheShell[p, 2], RandomSeeding -> 1]], f = Mod[#^2, 11] &},
    ArcheSubstrateHighlight[g, {ray, p},
      PlotLabel -> ArcheMeasurement[g, ArcheIntegral[ArcheDifferential[f], ray], "ValueDensity"]]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

## Properties and Relations

The mean along a family is the mean of its value density, and the cardinality is the total of the density:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {p = First @ GraphCenter[g]},
  {ray = ArcheHalfLine[p, RandomArchePoint[g, ArcheShell[p, 2], RandomSeeding -> 1]]},
  {integral = ArcheIntegral[Mod[#^2, 11] &, ray]},
  {density = ArcheMeasurement[g, integral, "ValueDensity"]},
  {ArcheMeasurement[g, integral, "Mean"] == Total[Keys[density] Values[density]] / Total[density],
   ArcheMeasurement[g, integral, "Cardinality"] == Total[density]}]
```

Gauss: the integral of the codifferential over a region is the flux into it:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Small"]}, {region = ArcheShell[First @ GraphCenter[g], {2, 4}]},
  {omega = AssociationMap[Mod[3 First[#] + Last[#], 7] - 3 &, DirectedEdge @@@ EdgeList[g]]},
  {ArcheMeasurement[g, ArcheIntegral[ArcheCodifferential[omega], region], "Value"],
   ArcheMeasurement[g, ArcheIntegral[omega, region], "Flux"]}]
```

From an origin *c*, the zeta antiderivative at *q* is the integral over the support of the segment from *c* to *q*, and the uniform-chain antiderivative is the mean along the segment:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g], f = Mod[#^2, 11] &},
  {q = RandomArchePoint[g, ArcheShell[c, 4], RandomSeeding -> 1]},
  {ArcheMeasurement[g, ArcheAntiderivative[f, "Origin" -> c], "Function"][q] ==
     ArcheMeasurement[g, ArcheIntegral[f, ArcheMeasurement[g, ArcheSegment[c, q], "VertexDensity"]], "Value"],
   ArcheMeasurement[g, ArcheAntiderivative[f, Method -> "UniformChain", "Origin" -> c], "Function"][q] ==
     ArcheMeasurement[g, ArcheIntegral[f, ArcheSegment[c, q]], "Mean"]}]
```

## Possible Issues

A polyline is not a family of alternatives, and its integral stays unevaluated. Integrate its pieces one by one:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {a = RandomArchePoint[g, ArcheShell[c, 3], RandomSeeding -> 1]},
  {b = RandomArchePoint[g, ArcheShell[c, 3], RandomSeeding -> 2]},
  {Head @ ArcheMeasurement[g, ArcheIntegral[Mod[#^2, 11] &, ArcheSegment[a, c, b]], "Value"],
   ArcheMeasurement[g, ArcheIntegral[Mod[#^2, 11] &, ArcheSegment @@ #], "Value"] & /@ {{a, c}, {c, b}}}]
```
