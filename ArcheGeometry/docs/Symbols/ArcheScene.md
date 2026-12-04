---
Template: Symbol
Name: ArcheScene
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheScene
Keywords: [scene, construction, Euclid I.1, hypothesis, assertion, ruler and compass]
SeeAlso: [RandomArcheSceneInstance, ArcheSceneInstance, ArcheSceneStep, ArcheScenePlot, ArcheSceneViewer, ArcheIntersection, ArcheDistance]
RelatedGuides: [EuclideanArcheGeometry]
---

## Usage

<code>[ArcheScene]()[*g*, {*x1*, *x2*, …}, {*hyp1*, *hyp2*, …}]</code> defines a scene on the graph *g*.

<code>[ArcheScene]()[{*x1*, *x2*, …}, {*hyp1*, *hyp2*, …}]</code> is the construction of the objects *x1*, *x2*, … under the hypotheses *hyp1*, *hyp2*, …, stated before any graph.

<code>[ArcheScene]()[{*x1*, …}, {[ArcheSceneStep]()[{*hyp1*, …}, *label*], …}]</code> groups the hypotheses into labelled steps.

<code>*scene*["*prop*"]</code> gives the property *prop* of the scene.

## Details & Options

<code>[RandomArcheSceneInstance]()[*scene*]</code> returns an instantiated [ArcheScene]() when the scene contains its substrate.
The scene displays its saved realization automatically while retaining the [ArcheScene]() head.
Display does not search for another realization.
The explicit-graph form <code>[RandomArcheSceneInstance]()[*scene*, *g*]</code> continues to return [ArcheSceneInstance]().

A hypothesis `x == token` with an object on the left is a construction. Each object can be the target of one construction, either individually or as part of a tuple. A scene with overlapping targets stays unevaluated. Every other hypothesis is an assertion.

A token names a construction, with objects in place of points:

| Token | Realisation |
|---|---|
| <code>[ArchePoint]()[*v*]</code>, <code>[ArchePoint]()[]</code> | the vertex *v*; any vertex |
| <code>[ArcheSegment]()[*x*, *y*]</code> | a shortest path from *x* to *y* |
| <code>[ArcheHalfLine]()[*x*, *y*]</code>, <code>[ArcheInfiniteLine]()[*x*, *y*]</code> | a ray, a line |
| <code>[ArcheCircle]()[*x*, *r*]</code> | a circle about *x* of radius *r*, or in a band {*r*, *s*} |
| <code>[ArcheIntersection]()[*x*, *y*]</code> | the vertices *x* and *y* share |
| <code>[ArcheMidpoint]()[*x*, *y*]</code>, <code>[ArcheBall]()[*x*, *r*]</code>, … | a central vertex, a region, … |

A construction on a graph rarely has one result. Each realisation of a token is a branch, and the branches multiply from one construction to the next. An instance is one complete branch: [RandomArcheSceneInstance]() draws instances, all of them with `All`, [ArcheSceneInstance]() reads them, [ArcheScenePlot]() draws one and [ArcheSceneViewer]() steps through them.

An assertion is a condition on objects: a comparison of [ArcheDistance]() values, or a test such as `ArcheSegmentQ[x]` or `ArcheParallelQ[x, y]` written without its graph. A branch survives only if every assertion holds on it. A scene with a test it cannot give the graph stays unevaluated.

The steps are the levels of the dependency graph: first the objects that depend on no other, then those that depend only on them, and so on. With [ArcheSceneStep]() they are the steps written, in order. Each construction written outside a labelled or unlabelled step forms its own step at that position.

| Property | Value |
|---|---|
| `"Properties"` | supported property names |
| `"Substrate"` | the graph, for a substrate-bound scene |
| `"Hypotheses"` | the original hypotheses |
| `"Parameters"` | declared objects before sampling; saved `object -> value` rules afterward, in declaration order |
| `"Graphics"` | the saved realization as a [Graph](), available after sampling |
| `"Bindings"` | the saved binding association, available after sampling |
| `"Objects"` | the objects |
| `"Constructions"` | the constructions, `<\|x -> token, …\|>` |
| `"Assertions"` | the assertions |
| `"Steps"` | the objects of each step |
| `"Labels"` | the step labels |
| `"DependencyGraph"` | which object depends on which; `None` for written steps |

The objects are symbols without values.

A construction can stall. Euclid never postulated that the two circles of I.1 meet, and on a graph they need not. A shell of the square grid has no two adjacent vertices, so there is no circle of one radius; a band of two radii carries circles, and there the construction goes through.

## Basic Examples

A segment on a path graph:

```wl
RandomArcheSceneInstance[
  ArcheScene[
    PathGraph[ Range[ 5 ] ],
    {a, b, segment},
    {
      a == ArchePoint[ 1 ],
      b == ArchePoint[ 5 ],
      segment == ArcheSegment[ a, b ]
    }
  ],
  RandomSeeding -> 1
]
```

For a result assigned to `instance`, `instance[ "Parameters" ]` gives its saved rules and `instance[ "Graphics" ]` draws them.
Partial instances report only the parameters already bound.
Use `instance[ "Graphics", ImageSize -> 300 ]` to pass drawing options.

The following examples also illustrate the existing explicit-graph API.

Euclid I.1: two points at distance 3, a circle about each through the other, and a vertex where they meet. On the grid the circles need a band:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[First @ spec, "Medium", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
    {b = RandomArchePoint[g, ArcheShell[a, 3], RandomSeeding -> 2]},
    {scene = ArcheScene[{pA, pB, cA, cB, meet}, {pA == ArchePoint[a], pB == ArchePoint[b],
       cA == ArcheCircle[pA, Last @ spec], cB == ArcheCircle[pB, Last @ spec], meet == ArchePoint[ArcheIntersection[cA, cB]]}]},
    {inst = RandomArcheSceneInstance[scene, g, RandomSeeding -> 1]},
    ArcheSubstrateHighlight[g,
      Join[ArcheWalk[Append[#, First @ #]] & /@ ArcheSceneInstance[inst, {cA, cB}], ArcheSceneInstance[inst, {pA, pB, meet}]]]],
  {spec, {{"SquareGridGraph", {3, 4}}, {"SquareMeshGraph", 3}}}]
```

The steps are read off the dependencies, three levels deep. Each circle depends on its centre, the meeting point on both circles:

```wl
With[{scene = ArcheScene[{pA, pB, cA, cB, meet}, {pA == ArchePoint[45], pB == ArchePoint[48],
     cA == ArcheCircle[pA, {3, 4}], cB == ArcheCircle[pB, {3, 4}], meet == ArchePoint[ArcheIntersection[cA, cB]]}]},
  {scene["Steps"], EdgeList @ scene["DependencyGraph"]}]
```

## Scope

An assertion selects branches. The second point is any vertex at distance 4 from the first, so there are as many instances as vertices on the shell, 16 on the grid:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Medium", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {scene = ArcheScene[{pA, pB}, {pA == ArchePoint[a], pB == ArchePoint[], ArcheDistance[pA, pB] == 4}]},
  {ends = ArcheSceneInstance[#, pB] & /@ RandomArcheSceneInstance[scene, g, All]},
  ArcheSubstrateHighlight[g, {ends, a}, PlotLabel -> Length[ends], ImageSize -> Medium]]
```

Written steps keep their labels:

```wl
With[{scene = ArcheScene[{pA, pB, seg},
     {ArcheSceneStep[{pA == ArchePoint[45], pB == ArchePoint[49]}, "two points"], ArcheSceneStep[{seg == ArcheSegment[pA, pB]}, "the segment"]}]},
  {scene["Steps"], scene["Labels"]}]
```

## Properties and Relations

Every vertex where the circles meet, one per instance. On the grid the circles meet along edges, so there are more meeting vertices than the two of the plane:

```wl
GraphicsRow @ Table[
  With[{g = ArcheSubstrate[First @ spec, "Medium", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
    {b = RandomArchePoint[g, ArcheShell[a, 3], RandomSeeding -> 2]},
    {scene = ArcheScene[{pA, pB, cA, cB, meet}, {pA == ArchePoint[a], pB == ArchePoint[b],
       cA == ArcheCircle[pA, Last @ spec], cB == ArcheCircle[pB, Last @ spec], meet == ArchePoint[ArcheIntersection[cA, cB]]}]},
    {meets = Union[ArcheSceneInstance[#, meet] & /@ RandomArcheSceneInstance[scene, g, All]]},
    ArcheSubstrateHighlight[g, {ArcheShell[a, Last @ spec], ArcheShell[b, Last @ spec], meets, {a, b}}, PlotLabel -> Length[meets]]],
  {spec, {{"SquareGridGraph", {3, 4}}, {"SquareMeshGraph", 3}}}]
```

## Possible Issues

At one radius the square grid has no circle, and Euclid I.1 has no instance:

```wl
With[{g = ArcheSubstrate["SquareGridGraph", "Medium"]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 3], RandomSeeding -> 2]},
  {scene = ArcheScene[{pA, pB, cA, cB, meet}, {pA == ArchePoint[a], pB == ArchePoint[b],
     cA == ArcheCircle[pA, 3], cB == ArcheCircle[pB, 3], meet == ArchePoint[ArcheIntersection[cA, cB]]}]},
  RandomArcheSceneInstance[scene, g, All]]
```
