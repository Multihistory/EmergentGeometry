---
Template: Guide
Name: ArcheFiberBundles
Title: Arche Fiber Bundles
Context: ArcheGeometry`
Paclet: ArcheGeometry
URI: ArcheGeometry/guide/ArcheFiberBundles
Keywords: [fibration, fiber bundle, fibered graph, base graph, fiber, tangent bundle, displacement bundle, section, connection, parallel transport, holonomy, Levi-Civita]
RelatedGuides: [EuclideanArcheGeometry, RiemannianArcheGeometry, ArcheTopology, ArcheAnalysis, ArcheSubstrates, Experimental]
RelatedTutorials: [ArcheBundles, ExperimentalArcheBundles]
---

## Abstract

<!-- LLM-PROTECTED: Preserve Pavel Hajek's wording; correct only what is wrong or unclear. Keep bold emphasis and linked inline function calls. -->

*Reviewed by Pavel Hajek on 25 October 2026.*

Infra fiber bundles are **minimal models of fibrations on graphs**. Unlike lattice gauge theory, which usually uses continuous or discrete labels for parallel transport on edges and gauge transformations at vertices, infra fiber bundles operate with **unlabeled graphs** and a vertex projection, and all structure is derived from the fibers and their connectivity.

It turns out that there are natural minimal models of **sections, connections and holonomy**, and that certain natural properties make sense even at the **infra-level**, where all the information is specified by binary vertex connectivity and the projection. We have to relax some conditions because the objects are generally only partially defined. Surprisingly, many constructions still work, and whether they are globally defined becomes a separate question. We also build **scale dependence** into our construction to study different properties at different observer scales.

We use inert objects such as <code>[ArcheFiberedGraph]()[*g*, *projection*]</code>. <code>[RandomArcheSection]()[*fib*, *partial*, *k*]</code> samples sections extending a prescribed partial section, and <code>[RandomArcheConnection]()[*fib*, *k*]</code> samples complete connections. <code>[ArcheHolonomy]()[*fib*, *connection*, *loop*]</code> gives the map from a fiber to itself obtained by transport around a closed base walk.

There are many natural examples of fibered graphs. For example, a connected **directed graph can be seen as a fibered graph over a path graph** when coordinatized by shortest-path distance from its set of sources. In ArcheAnalysis, such graphs are viewed as "puffed" real lines. **Graph coordinatization** - assigning labels to vertices based on natural choices and constructions, such as shortest-path projections onto a chosen set of orthogonal paths - gives another set of examples. When coordinatization is based on observer chains, as in the Wolfram Physics Project, fibers can be understood as **internal degrees of freedom**, which are not visible to mechanical observers.

There are natural constructions of **tangent and cotangent fiber bundles** at a given observer scale r: <code>[ArcheTangentBundle]()[*g*, *r*]</code> and <code>[ArcheCotangentBundle]()[*g*, *r*]</code>. These can be used to define infra notions of a **Levi-Civita connection** and a **canonical 1-form**, respectively. Whereas the canonical 1-form is an exact construction with a unique result, the Levi-Civita connection need not be uniquely defined. We also distinguish between rays, which take into account the internal "webbing" of the fibers, and their endpoints, called **displacements**. These give different bundles related by a bundle morphism.

We expect our constructions to converge to the corresponding objects in a suitable **Gromov-Hausdorff limit** along sequences of graphs obtained by subdivision. We also want to show how graphs obtained by expansive rewriting give rise to space and continuous notions when aggregated at large observer scales.

<!-- /LLM-PROTECTED -->

## Functions

### Fibered graphs

- `ArcheFiberedGraph` the total graph and its projection, as an inert object
- `ArcheTotalSpace`, `ArcheProjection` the total graph and the projection association
- `ArcheBaseSpace` the reconstructed base, including isolated projection values
- `ArcheFiber`, `ArcheFibers` the induced graph over one base vertex or every base vertex
- `RandomArcheFiberedGraph` nonempty fibers and transverse edges under explicit property and count constraints
- `ArcheEdgeLiftMultiplicity` the transverse neighbour count at every total vertex over every adjacent base vertex

- `ArcheFiberedGraphQ`, `ArcheEqualFiberSizesQ`, `ArcheIsomorphicFibersQ`
- `ArcheFibrationQ`, `ArcheAtMostOneEdgeLiftQ`, `ArcheUniqueEdgeLiftingQ`
- `ArcheFiberBundleQ`, `ArcheCoveringQ`, `ArcheBundleMorphismQ`

### Sections

- `ArcheSection` an inert right inverse on a chosen base domain
- `RandomArcheSection` sample a section, restrict its domain or extend prescribed values
- `ArcheContinuousSectionQ` test adjacency preservation on the section's domain
- `ArcheParallelSectionQ` test agreement with a selected complete connection

- `ArcheSectionQ`

### Connections and transport

- `ArcheConnection` an inert selection of transverse edges
- `RandomArcheConnection` select complete perfect matchings over every base edge
- `ArcheHorizontalLift` the unique ordered lift from a specified starting vertex
- `ArcheParallelTransport` the induced fiber bijection along a base walk
- `ArcheHolonomy` the fiber permutation around a closed walk
- `ArcheTrivialMonodromyQ` test trivial global monodromy over all base cycles

- `ArcheConnectionQ`, `PermutationCycles` (WL)

### Visualization

- `ArcheFiberedGraphHighlight` highlight sections, connections, walks and fiber graphs in circular, three-dimensional or total-layout views
- `ArcheFiberedGraphViewer` inspect fibers, section values and connections by hovering over the total and base graphs
- `ArcheSubstrateHighlight` highlight ordinary objects on the total graph

### Experimental models

- `ArcheRays` geodesic rays of a fixed length
- `ArcheTangentBundle`, `ArcheCotangentBundle` rays over their initial vertices and reversed rays over their terminal vertices
- `ArcheDisplacementBundle` pairs of base vertices at a fixed distance
- `ArcheBundleMorphism` natural maps between these particular models
- `ArcheFiberedSubstrate` a catalogue of products, coverings, branched examples and geometric models
- `RandomArcheFibration` a random fibered graph with cyclic-width horizontal bands
- `FindArcheLeviCivitaConnection` metric-selected partial matchings of a displacement model
- `ArcheHolonomyAngle`, `ArcheCovariantDerivative`, `ArcheCanonicalOneForm` metric measurements in that model
