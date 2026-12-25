---
Template: Symbol
Name: ProtoCircle
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoCircle
Keywords: [circle, radius, band, separating cycle, symbolic object]
SeeAlso: [ProtoCircleThrough, ProtoArc, ProtoMeasurement, RandomProtoCircle, ProtoShell]
RelatedGuides: [EuclideanProtoGeometry]
---

## Usage

<code>[ProtoCircle]()[*c*, *r*]</code> is the family of circles around *c* in the shell of radius *r*.

<code>[ProtoCircle]()[*c*, {*r*, *s*}]</code> is the family of circles around *c* in the band *r ≤ d(c, v) ≤ s*.

<code>[ProtoCircle]()[*c*, *rs*, Method -> "RadialSeam"]</code> represents the candidate cycles obtained by cutting the band along a radial shortest path.

## Details & Options

The substrate is a simple undirected graph with unweighted edges.
The center *c* is a vertex and the radii satisfy *0 ≤ r ≤ s*.
A single radius means *r = s*.

**Definition.** Let *W* consist of the vertices other than *c* at distance between *r* and *s* from *c*, including both bounds.
A simple cycle of the induced graph on *W* separates *c* if deleting all its vertices leaves no path from *c* to a vertex at distance greater than *s*.
When no such vertex is reachable, every cycle in the band separates.
A circle is a separating cycle of minimum length, taken up to cyclic permutation and reversal.

A circle need not exist. On a bipartite graph, such as the square grid, no two vertices of one shell are adjacent, so a single shell carries no circle. On the square grid the band {*r*, *r* + 1} does. On the mesh a single shell usually carries one.

For a positive integer *r* away from the rim of the square grid, the band {*r*, *r* + 1} carries one circle and the band {*r*, *r* + 2} carries *16ʳ⁻¹* circles, all of length *8r*.

[ProtoCircle]() is a symbolic object: [ProtoMeasurement]() evaluates it on a graph and [RandomProtoCircle]() draws members. A member is a cyclic vertex list; its first vertex is not repeated, and its length is its number of vertices.

| Property | Value |
|---|---|
| `"Graph"` | one directed path per shortest separating cycle, up to rotation and reversal, ending at a distinct copy of its first vertex |
| `"Cardinality"` | the number of circles |
| `"Length"` | their common length; `{}` when there is none |
| `"VertexDensity"` | the number of circles through each vertex |
| `"EdgeDensity"` | the number of traversals of each directed edge in the orientations used by the carrier |
| `"Faithful"` | `True` for a valid center and band |

The usual closing copy has label `{x, 3/2}`. If the substrate already has that vertex, the carrier wraps the label again until the copy is distinct.

**Exact search.** The default search tests cycles in order of length and retains every separator at the first successful length.
Testing the neighbors just outside the ball suffices because every path to the exterior has a first exit.
This can take exponential time.
Even a single sample requires finding the family.
Pass a list of properties to share the exact search.

**Radial seam.** With `Method -> "RadialSeam"`, a shortest path from *c* to just outside the ball defines a seam in the band.
The construction cuts out this seam and tests representative cycles to assign attachments to its two sides.
When these sides can be distinguished, the construction glues copies of the cut band into a cyclic cover.
It takes shortest paths between consecutive copies of a seam vertex, excluding earlier seam vertices to avoid counting the same circuit at each crossing.
It keeps the shortest such paths over all starting vertices and projects their directed path graphs back to the band.

If the cut disconnects the band or two sides cannot be distinguished, the construction joins each contiguous seam run to shortest return paths off the seam.
It checks separation on one representative per pair of attachments and retains the shortest accepted classes.
Without a seam the candidate family is empty.

The resulting directed acyclic graphs encode candidate paths with multiplicity.
Counts and bounded samples use path counts in these graphs without listing the family.
`"Faithful"` returns `Missing["NotCertified"]`.
Winding once in the inferred cover need not characterize separation, and shortest returns can miss a necessary detour.
The result can depend on the chosen radial path.
Use the exact method to check small examples before drawing conclusions about the two families.

[ProtoCircleThrough]() minimizes the cycle length after prescribing vertices that the cycle must contain. Filtering an existing circle family by incidence keeps its original minimum length.

In an [ProtoScene](), <code>[ProtoCircle]()[*c*, *r*]</code> is the circle about the point *c*.

Corresponding notions in the classical axiom systems:

| System | Name | Statement |
|---|---|---|
| Euclid | Postulate 3 | To describe a circle with any centre and distance. |
| Hilbert | (not primitive) | Circles are defined from congruence. |
| Tarski | Equidistance | The points at a fixed distance from a centre, from the congruence relation. |

## Basic Examples

The circles of the band {3, 4} about the centre, on the square grid and on the square mesh:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    ProtoSubstrateHighlight[g, {ProtoCircle[c, {3, 4}], c}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

Their number and length. The grid has one circle, the mesh many:

```wl
Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    ProtoMeasurement[g, ProtoCircle[c, {3, 4}], {"Cardinality", "Length"}]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

One circle of the mesh, drawn as a closed walk:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {circle = RandomProtoCircle[g, ProtoCircle[c, {3, 4}], RandomSeeding -> 1]},
  ProtoSubstrateHighlight[g, {ProtoWalk[Append[circle, First @ circle]], c}, ImageSize -> Medium]]
```

## Scope

The shell of radius 3 alone. It carries no circle on the grid and one on the mesh:

```wl
GraphicsRow @ Table[
  With[{g = ProtoSubstrate[name, "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
    ProtoSubstrateHighlight[g, {ProtoShell[c, 3], ProtoCircle[c, 3], c}, PlotLabel -> ProtoMeasurement[g, ProtoCircle[c, 3], "Cardinality"]]],
  {name, {"SquareGridGraph", "SquareMeshGraph"}}]
```

A thicker band gives more circles. On the grid the band {2, 4} carries 16 circles of length 16, each edge drawn by the number of circles through it:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  ProtoSubstrateHighlight[g, {ProtoCircle[c, {2, 4}], c},
    PlotLabel -> ProtoMeasurement[g, ProtoCircle[c, {2, 4}], {"Cardinality", "Length"}], ImageSize -> Medium]]
```

The four mutually adjacent band vertices in this example each give a two-edge path from 1 to 6.
Every separator must visit all four.
There are three cyclic orders up to reversal.
The radial seam method only tests triangular returns and gives zero candidates.

```wl
With[{band = Range[2, 5]},
  With[{g = Graph[Range[6], Join[UndirectedEdge @@@ Subsets[band, {2}],
      UndirectedEdge[1, #] & /@ band, UndirectedEdge[6, #] & /@ band]]},
    ProtoMeasurement[g, #, {"Cardinality", "Faithful"}] & /@
      {ProtoCircle[1, 1], ProtoCircle[1, 1, Method -> "RadialSeam"]}]]
```

On the centered grid the shortest separating cycles in the band {5, 9} have length 40.
Each quadrant contributes 41 independent choices.
The compact calculation gives *41⁴ = 2,825,761* and draws five paths.

```wl
With[{g = GridGraph[{25, 25}], cir = ProtoCircle[313, {5, 9}, Method -> "RadialSeam"]},
  {ProtoMeasurement[g, cir, "Cardinality"], Length /@ RandomProtoCircle[g, cir, 5, RandomSeeding -> 7]}]
```

## Properties and Relations

On the square grid the bands {*r*, *r* + 1} and {*r*, *r* + 2}: one circle and *16ʳ⁻¹* circles, of length *8r*:

```wl
With[{g = ProtoSubstrate["SquareGridGraph", "Medium", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  Table[{ProtoMeasurement[g, ProtoCircle[c, {r, r + 1}], "Cardinality"], ProtoMeasurement[g, ProtoCircle[c, {r, r + 2}], "Cardinality"],
    16^(r - 1), ProtoMeasurement[g, ProtoCircle[c, {r, r + 2}], "Length"]}, {r, 1, 3}]]
```

Every circle separates: without it, the vertices still joined to *c* lie within distance 3, inside the band {3, 4}:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  Union @ Table[Max[GraphDistance[g, c, #] & /@ First @ ConnectedComponents[VertexDelete[g, circle], {c}]],
    {circle, RandomProtoCircle[g, ProtoCircle[c, {3, 4}], All]}]]
```

On this square mesh, compare the closed arc through *p* with the circles in the band that pass through *p*:

```wl
With[{g = ProtoSubstrate["SquareMeshGraph", "Small", "KeepCoordinates" -> True]}, {c = First @ GraphCenter[g]},
  {p = RandomProtoPoint[g, ProtoShell[c, 3], RandomSeeding -> 1]},
  Sort[Sort /@ RandomProtoArc[g, ProtoArc[c, {p}, "RadiusDelta" -> 1], All]] ===
    Sort[Sort /@ Select[RandomProtoCircle[g, ProtoCircle[c, {3, 4}], All], MemberQ[#, p] &]]]
```
