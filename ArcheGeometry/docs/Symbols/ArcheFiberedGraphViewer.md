---
Template: Symbol
Name: ArcheFiberedGraphViewer
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheFiberedGraphViewer
Keywords: [fibered graph, viewer, hover, fiber, section, connection, lift]
SeeAlso: [ArcheFiberedGraphHighlight, ArcheFiberedGraph, ArcheSection, ArcheConnection, ArcheFiber, ArcheBaseSpace]
RelatedGuides: [ArcheFiberBundles]
RelatedTutorials: [ArcheBundles]
---

## Usage

<code>[ArcheFiberedGraphViewer]()[*fib*]</code> shows the total graph of *fib* next to its base, and highlights the fiber over a vertex under the mouse.

<code>[ArcheFiberedGraphViewer]()[*fib*, {*obj1*, *obj2*, …}]</code> shows the objects as [ArcheFiberedGraphHighlight]() does and inspects them by hovering.

## Details & Options

The total graph is on the left, drawn by [ArcheFiberedGraphHighlight](); the base is on the right, in the plane.

Hovering:

| Under the mouse | Highlighted |
|---|---|
| a total vertex or a base vertex | its fiber, and the values of the sections in it |
| a base edge | the section values and connection edges over it |

The viewer takes the objects, the styles and the options of [ArcheFiberedGraphHighlight](), including [Method](), `"BaseGraphLayout"`, `"BaseVertexCoordinates"` and `"FiberRadius"`. The layout is fixed when the viewer is made; hovering changes only the highlights. Hovering needs the notebook front end.

## Basic Examples

The 3 × 3 grid covered three times, with its connection:

```wl
With[{fib = RandomArcheFiberedGraph[GridGraph[{3, 3}], "VerticalVertexCount" -> {3}, Properties -> {"Covering"},
    RandomSeeding -> 2]},
  ArcheFiberedGraphViewer[fib, {RandomArcheConnection[fib, RandomSeeding -> 1]}]]
```

## Scope

A continuous section and a connection over the hexagon, with the fibers drawn upright:

```wl
With[{fib = RandomArcheFiberedGraph[CycleGraph[6], "VerticalVertexCount" -> {3}, Properties -> {"Fibration"},
    RandomSeeding -> 3]},
  {section = RandomArcheSection[fib, Properties -> {"Continuous"}, RandomSeeding -> 1]},
  {conn = RandomArcheConnection[fib, RandomSeeding -> 1]},
  ArcheFiberedGraphViewer[fib, {section, conn}, Method -> "3DFiber"]]
```
