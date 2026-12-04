---
Template: Symbol
Name: ProtoFiberedGraphViewer
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoFiberedGraphViewer
Keywords: [fibered graph, viewer, hover, fiber, section, connection, lift]
SeeAlso: [ProtoFiberedGraphHighlight, ProtoFiberedGraph, ProtoSection, ProtoConnection, ProtoFiber, ProtoBaseSpace]
RelatedGuides: [ProtoFiberBundles]
RelatedTutorials: [ProtoBundles]
---

## Usage

<code>[ProtoFiberedGraphViewer]()[*fib*]</code> shows the total graph of *fib* next to its base, and highlights the fiber over a vertex under the mouse.

<code>[ProtoFiberedGraphViewer]()[*fib*, {*obj1*, *obj2*, …}]</code> shows the objects as [ProtoFiberedGraphHighlight]() does and inspects them by hovering.

## Details & Options

The total graph is on the left, drawn by [ProtoFiberedGraphHighlight](); the base is on the right, in the plane.

Hovering:

| Under the mouse | Highlighted |
|---|---|
| a total vertex or a base vertex | its fiber, and the values of the sections in it |
| a base edge | the section values and connection edges over it |

The viewer takes the objects, the styles and the options of [ProtoFiberedGraphHighlight](), including [Method](), `"BaseGraphLayout"`, `"BaseVertexCoordinates"` and `"FiberRadius"`. The layout is fixed when the viewer is made; hovering changes only the highlights. Hovering needs the notebook front end.

## Basic Examples

The 3 × 3 grid covered three times, with its connection:

```wl
With[{fib = RandomProtoFiberedGraph[GridGraph[{3, 3}], "VerticalVertexCount" -> {3}, Properties -> {"Covering"},
    RandomSeeding -> 2]},
  ProtoFiberedGraphViewer[fib, {RandomProtoConnection[fib, RandomSeeding -> 1]}]]
```

## Scope

A continuous section and a connection over the hexagon, with the fibers drawn upright:

```wl
With[{fib = RandomProtoFiberedGraph[CycleGraph[6], "VerticalVertexCount" -> {3}, Properties -> {"Fibration"},
    RandomSeeding -> 3]},
  {section = RandomProtoSection[fib, Properties -> {"Continuous"}, RandomSeeding -> 1]},
  {conn = RandomProtoConnection[fib, RandomSeeding -> 1]},
  ProtoFiberedGraphViewer[fib, {section, conn}, Method -> "3DFiber"]]
```
