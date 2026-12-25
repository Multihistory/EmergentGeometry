---
Template: Symbol
Name: RandomProtoSceneInstance
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/RandomProtoSceneInstance
Keywords: [scene, construction, instance, backtracking, constraint]
SeeAlso: [ProtoScene, ProtoSceneInstance, ProtoSceneStep, ProtoScenePlot]
RelatedGuides: [EuclideanProtoGeometry]
---

## Usage

<code>[RandomProtoSceneInstance]()[*scene*]</code> gives an instantiated [ProtoScene]() on the substrate stored in *scene*.

<code>[RandomProtoSceneInstance]()[*scene*, *n*]</code> gives a list of instantiated scenes.

<code>[RandomProtoSceneInstance]()[*scene*, *bindings*]</code> fixes initial bindings; a count may precede *bindings*.

<code>[RandomProtoSceneInstance]()[*scene*, *g*]</code> gives a random instance of the [ProtoScene]() *scene* on the graph *g*.

<code>[RandomProtoSceneInstance]()[*scene*, *g*, *n*]</code> gives a list of *n* distinct instances.

<code>[RandomProtoSceneInstance]()[*scene*, *g*, *bindings*]</code> and <code>[RandomProtoSceneInstance]()[*scene*, *g*, *n*, *bindings*]</code> keep the objects fixed by the association *bindings*.

## Details & Options

A substrate-bound result retains the [ProtoScene]() head, substrate, hypotheses and construction steps.
Its `"Parameters"` property gives saved rules and its `"Graphics"` property draws the saved branch.
Sampling an already instantiated scene uses its saved bindings.
A supplied binding association can override those values.
A full instance requires initial values for declared objects that have no construction.

Each fixed target must be a member of its construction after any selection and branch limit.
A region is a set, and a circle is unchanged by rotation or reversal.
The scene retains the representative supplied in the binding.
The order of a segment matters.
Fixed entries of a tuple must admit a common completion in the specified positions.
A partial instance can therefore be continued by passing it back to this function.

An instance binds every object of the scene to a vertex, a vertex list or a member of its construction, so that every assertion holds. With an explicit graph argument it is an [ProtoSceneInstance]() and gives the value of an object *x* as <code>[ProtoSceneInstance]()[*inst*, *x*]</code>.

A construction is a family, so a scene has many instances. A segment gives one instance per shortest path, and so the instances of "a point at distance *d* from *c* and the segment to it" are counted by *Σ C(c, v)* over the vertices *v* at distance *d*, with *C(c, v)* the number of shortest paths.

The search binds one object at a time, checks each assertion as soon as its objects are bound, and backtracks from a dead end. The draw is not uniform over the instances.

The count *n* can be `n`, `UpTo[n]` or `All`. A scene with no instance gives `{}`.

Options:

| Option | Default | Values |
|---|---|---|
| `"Steps"` | `All` | *k*: bind only the objects of the first *k* steps of the scene |
| `"NextVertexFunction"` | `Automatic` | `Automatic` random order; `Identity` fixed order; a function of the candidate list keeps the candidates it returns |
| [RandomSeeding]() | `Automatic` | an integer or a string for a reproducible search; `Inherited` to search from the current random state |

With a pruning function such as `RandomSample[#, UpTo[2]] &`, `All` gives every instance of the pruned search only.

## Basic Examples

Draw one scene directly:

```wl
RandomProtoSceneInstance[
  ProtoScene[
    PathGraph[ Range[ 5 ] ],
    {a, b, segment},
    {
      a == ProtoPoint[ 1 ],
      b == ProtoPoint[ 5 ],
      segment == ProtoSegment[ a, b ]
    }
  ],
  RandomSeeding -> 1
]
```

The following examples use the explicit-graph API.

A point at distance 3 from the centre and the segment to it, one instance on the square grid and on the square mesh:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    {scene = ProtoScene[{pA, pB, ab},
      {pA == ProtoPoint[c], pB == ProtoPoint[], ProtoDistance[pA, pB] == 3, ab == ProtoSegment[pA, pB]}]},
    {instance = RandomProtoSceneInstance[scene, g, RandomSeeding -> 1]},
    ProtoSubstrateHighlight[g, {ProtoWalk[ProtoSceneInstance[instance, ab]], c, ProtoSceneInstance[instance, pB]}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

All instances on the grid: one per vertex at distance 3 and shortest path to it. The segments of all of them drawn together:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {scene = ProtoScene[{pA, pB, ab},
    {pA == ProtoPoint[c], pB == ProtoPoint[], ProtoDistance[pA, pB] == 3, ab == ProtoSegment[pA, pB]}]},
  {instances = RandomProtoSceneInstance[scene, g, All]},
  ProtoSubstrateHighlight[g, {ProtoSceneInstance[#, ab] & /@ instances, c}, PlotLabel -> Length[instances],
    ImageSize -> Medium]]
```

The number of instances is the total number of shortest paths from the centre to the vertices at distance 3:

```wl
Table[
  With[{g = ProtoSubstrate[name, "Small"]}, {c = First @ GraphCenter[g]},
    {scene = ProtoScene[{pA, pB, ab},
      {pA == ProtoPoint[c], pB == ProtoPoint[], ProtoDistance[pA, pB] == 3, ab == ProtoSegment[pA, pB]}]},
    {Length @ RandomProtoSceneInstance[scene, g, All],
     Total[ProtoMeasurement[g, ProtoSegment[c, #], "Cardinality"] & /@ RandomProtoPoint[g, ProtoShell[c, 3], All]]}],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

## Scope

Fixing the second point leaves only the segment to choose, one instance per shortest path:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {b = RandomProtoPoint[g, ProtoShell[c, 3], RandomSeeding -> 1]},
  {scene = ProtoScene[{pA, pB, ab},
    {pA == ProtoPoint[c], pB == ProtoPoint[], ProtoDistance[pA, pB] == 3, ab == ProtoSegment[pA, pB]}]},
  GraphicsRow @ Table[ProtoSubstrateHighlight[g, {ProtoWalk[ProtoSceneInstance[instance, ab]], c, b}],
    {instance, RandomProtoSceneInstance[scene, g, All, <|pB -> b|>]}]]
```

## Options

### Steps

The scene has two steps, the points and then the segment. `"Steps" -> 1` binds the points only, and gives the circle of radius 3:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {scene = ProtoScene[{pA, pB, ab},
    {pA == ProtoPoint[c], pB == ProtoPoint[], ProtoDistance[pA, pB] == 3, ab == ProtoSegment[pA, pB]}]},
  {points = ProtoSceneInstance[#, pB] & /@ RandomProtoSceneInstance[scene, g, All, "Steps" -> 1]},
  ProtoSubstrateHighlight[g, {points, c}, PlotLabel -> scene["Steps"], ImageSize -> Medium]]
```

### NextVertexFunction

Keeping at most *k* candidates at each construction prunes the search. The number of instances found, out of 28; with 2 candidates for the second point none is at distance 3:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {scene = ProtoScene[{pA, pB, ab},
    {pA == ProtoPoint[c], pB == ProtoPoint[], ProtoDistance[pA, pB] == 3, ab == ProtoSegment[pA, pB]}]},
  Table[k -> Length @ RandomProtoSceneInstance[scene, g, All,
      "NextVertexFunction" -> (RandomSample[#, UpTo[k]] &), RandomSeeding -> 1], {k, {2, 10, 50, 96}}]]
```

## Possible Issues

A scene with no instance gives `{}`. No vertex is at distance 20 from the centre:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small"]}, {c = First @ GraphCenter[g]},
  {scene = ProtoScene[{pA, pB}, {pA == ProtoPoint[c], pB == ProtoPoint[], ProtoDistance[pA, pB] == 20}]},
  RandomProtoSceneInstance[scene, g]]
```
