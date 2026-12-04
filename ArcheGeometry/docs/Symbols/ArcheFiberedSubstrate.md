---
Template: Symbol
Name: ArcheFiberedSubstrate
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheFiberedSubstrate
Keywords: [fibered graph, fiber bundle, covering, tangent bundle, displacement bundle, example, catalogue]
SeeAlso: [ArcheSubstrate, ArcheFiberedGraph, ArcheTangentBundle, ArcheDisplacementBundle, ArcheTotalSpace, ArcheFibrationQ, ArcheFiberBundleQ, ArcheFiberedGraphHighlight]
RelatedGuides: [ArcheFiberBundles, ArcheSubstrates]
RelatedTutorials: [ExperimentalArcheBundles]
---

## Usage

<code>[ArcheFiberedSubstrate]()[*name*, *size*]</code> gives the example fibered graph *name* at *size* `"Small"`, `"Medium"` or `"Large"`.

<code>[ArcheFiberedSubstrate]()[*name*]</code> gives the `"Medium"` size.

<code>[ArcheFiberedSubstrate]()[]</code> gives the names grouped by kind.

<code>[ArcheFiberedSubstrate]()[All]</code> gives the list of all names.

## Details & Options

The catalogue has five groups:

| Group | Fibered graphs | Names |
|---|---|---|
| `"Trivial"` | a product of the base with a fiber | `"CycleProductBundle"` (the prism, fiber an edge), `"GridProductBundle"` (fiber a triangle) |
| `"Covering"` | twisted products | `"CycleDoubleCover"`, `"MoebiusLadderCover"`, `"TriangularTorusDoubleCover"` |
| `"Tangent"` | <code>[ArcheTangentBundle]()[*g*, 2]</code> | over a grid, a triangular torus, the octahedron and a sphere mesh |
| `"Displacement"` | <code>[ArcheDisplacementBundle]()[*g*, 1]</code> | over the same four bases |
| `"NonBundle"` | one vertex over one colour class of the base, an edge over the other | `"BranchedCycleFibration"`, `"BranchedGridFibration"` |

Every entry is a fibration. The trivial and covering entries are fiber bundles; the tangent, displacement and branched entries are not.

The sizes of the bases:

| Base | `"Small"` | `"Medium"` | `"Large"` |
|---|---|---|---|
| cycle | 8 | 16 | 32 |
| grid | 4 × 4 | 8 × 8 | 16 × 16 |
| triangular torus | 6 × 6 | 10 × 10 | 20 × 15 |

The grid is the full [GridGraph](). The octahedron has one size. *size* may also be a raw size of the base: the length of a cycle, the dimensions of a grid or a torus, the cell area of a sphere mesh.

A literal entry is an [ArcheFiberedGraph]() with total vertices {*p*, *k*}, the *k*-th vertex over the base vertex *p*. A tangent or displacement entry is the construction itself, and the readers accept it directly.

## Basic Examples

Nine entries at the small size:

```wl
GraphicsGrid @ Partition[
  ArcheFiberedGraphHighlight[ArcheFiberedSubstrate[#, "Small"]] & /@ {
    "CycleProductBundle", "MoebiusLadderCover", "CycleDoubleCover",
    "GridProductBundle", "TriangularTorusDoubleCover", "BranchedGridFibration",
    "GridTangentBundle", "GridDisplacementBundle", "OctahedronDisplacementBundle"}, 3]
```

The names by group:

```wl
ArcheFiberedSubstrate[]
```

## Scope

A raw size. The double cover of the cycle of length 5 is the cycle of length 10:

```wl
With[{fib = ArcheFiberedSubstrate["CycleDoubleCover", 5]},
  GraphicsRow[{ArcheFiberedGraphHighlight[fib], ArcheTotalSpace[fib]}]]
```

A tangent entry is the construction over its base:

```wl
ArcheFiberedSubstrate["GridTangentBundle", "Small"] === ArcheTangentBundle[GridGraph[{4, 4}], 2]
```

## Properties and Relations

Which entries are fibrations and which are fiber bundles:

```wl
Table[name -> {ArcheFibrationQ[#], ArcheFiberBundleQ[#]} & @ ArcheFiberedSubstrate[name, "Small"],
  {name, ArcheFiberedSubstrate[All]}]
```

The prism and the Moebius ladder have isomorphic bases and isomorphic fibers, but their total graphs are not isomorphic:

```wl
With[{prism = ArcheFiberedSubstrate["CycleProductBundle", "Small"]},
  {moebius = ArcheFiberedSubstrate["MoebiusLadderCover", "Small"]},
  Table[IsomorphicGraphQ[f[prism], f[moebius]], {f, {ArcheBaseSpace, ArcheFiber[#, 1] &, ArcheTotalSpace}}]]
```

## Possible Issues

The grid entries are over the full [GridGraph](), not over the square grid of [ArcheSubstrate](), whose rim vertices are pendant:

```wl
{VertexCount @ ArcheBaseSpace @ ArcheFiberedSubstrate["GridProductBundle", "Small"],
 VertexCount @ ArcheSubstrate["SquareGridGraph", "Small"]}
```
