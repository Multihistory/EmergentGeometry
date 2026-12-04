---
Template: Symbol
Name: ArcheSceneViewer
Context: ArcheGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ArcheGeometry
URI: ArcheGeometry/ref/ArcheSceneViewer
Keywords: [viewer, interactive, construction, step, branch]
SeeAlso: [ArcheScene, ArcheScenePlot, RandomArcheSceneInstance, ArcheSceneStep, ArcheSubstrateHighlight]
RelatedGuides: [EuclideanArcheGeometry]
---

## Usage

<code>[ArcheSceneViewer]()[*scene*]</code> uses the substrate stored in *scene*.
For an instantiated scene, its saved bindings are fixed initial data.
An optional association overrides initial values.

<code>[ArcheSceneViewer]()[*scene*, *g*]</code> is an interactive view of the construction *scene* on the graph *g*, one step at a time.

<code>[ArcheSceneViewer]()[*scene*, *g*, *init*]</code> starts from the bindings in the association *init*.

## Details & Options

A construction is a sequence, not a picture. The viewer solves the scene step by step and draws the objects bound so far with [ArcheSubstrateHighlight]().

| Control | Does |
|---|---|
| step arrows | move between the steps of the scene |
| eye | hide or show the objects of the current step |
| menu | list the steps by their objects, each with an eye and a pin |
| branch arrows | page through the realisations of the current step |
| pin | keep the current branch from this step on; unpinning a step also drops the pins after it |
| diffuse | show all realisations overlaid; the branch arrows grey out and read "all" |

Diffuse draws every realisation at once, the more often a vertex is used the stronger; the branch view follows one construction to the end. Without a pin every step is solved over all branches of the earlier ones, and their number multiplies. A step can be pinned once it has been reached.

| Option | Default |
|---|---|
| `"OpacityRange"`, `"ThicknessRange"`, `"PointSizeRange"` | those of [ArcheSubstrateHighlight]() |
| [ImageSize]() | 500 |

[ArcheScenePlot]() draws one instance as a static figure.

## Basic Examples

Euclid I.1 on the square mesh, step by step:

```wl
With[{g = ArcheSubstrate["SquareMeshGraph", "Medium", "KeepCoordinates" -> True]}, {a = First @ GraphCenter[g]},
  {b = RandomArchePoint[g, ArcheShell[a, 3], RandomSeeding -> 2]},
  {scene = ArcheScene[{pA, pB, cA, cB, meet},
     {ArcheSceneStep[{pA == ArchePoint[a], pB == ArchePoint[b]}, "two points"],
      ArcheSceneStep[{cA == ArcheCircle[pA, 3]}, "circle about A"], ArcheSceneStep[{cB == ArcheCircle[pB, 3]}, "circle about B"],
      ArcheSceneStep[{meet == ArchePoint[ArcheIntersection[cA, cB]]}, "where they meet"]}]},
  ArcheSceneViewer[scene, g]]
```
