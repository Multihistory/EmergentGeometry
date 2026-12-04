---
Template: Guide
Name: ProtoFiberBundles
Title: Proto Fiber Bundles
Context: ProtoGeometry`
Paclet: ProtoGeometry
URI: ProtoGeometry/guide/ProtoFiberBundles
Keywords: [fibration, fiber bundle, fibered graph, base graph, fiber, tangent bundle, displacement bundle, section, connection, parallel transport, holonomy, Levi-Civita]
RelatedGuides: [EuclideanProtoGeometry, RiemannianProtoGeometry, ProtoTopology, ProtoAnalysis, ProtoSubstrates, Experimental]
RelatedTutorials: [ProtoBundles, ExperimentalProtoBundles]
---

## Abstract

<!-- LLM-PROTECTED: Preserve Pavel Hajek's wording; correct only what is wrong or unclear. Keep bold emphasis and linked inline function calls. -->

*Reviewed by Pavel Hajek on 25 October 2026.*

Fiber bundles are **minimal models of fibrations on graphs**. Unlike lattice gauge theory, which usually uses continuous or discrete labels for parallel transport on edges and gauge transformations at vertices, fiber bundles operate with **unlabeled graphs** and a vertex projection, and all structure is derived from the fibers and their connectivity.

It turns out that there are natural minimal models of **sections, connections and holonomy**, and that certain natural properties make sense even at the **graph level**, where all the information is specified by binary vertex connectivity and the projection. We have to relax some conditions because the objects are generally only partially defined. Surprisingly, many constructions still work, and whether they are globally defined becomes a separate question. We also build **scale dependence** into our construction to study different properties at different observer scales.

We use inert objects such as <code>[ProtoFiberedGraph]()[*g*, *projection*]</code>. <code>[RandomProtoSection]()[*fib*, *partial*, *k*]</code> samples sections extending a prescribed partial section, and <code>[RandomProtoConnection]()[*fib*, *k*]</code> samples complete connections. <code>[ProtoHolonomy]()[*fib*, *connection*, *loop*]</code> gives the map from a fiber to itself obtained by transport around a closed base walk.

There are many natural examples of fibered graphs. For example, a connected **directed graph can be seen as a fibered graph over a path graph** when coordinatized by shortest-path distance from its set of sources. In ProtoAnalysis, such graphs are viewed as "puffed" real lines. **Graph coordinatization** - assigning labels to vertices based on natural choices and constructions, such as shortest-path projections onto a chosen set of orthogonal paths - gives another set of examples. When coordinatization is based on observer chains, as in the Wolfram Physics Project, fibers can be understood as **internal degrees of freedom**, which are not visible to mechanical observers.

There are natural constructions of **tangent and cotangent fiber bundles** at a given observer scale r: <code>[ProtoTangentBundle]()[*g*, *r*]</code> and <code>[ProtoCotangentBundle]()[*g*, *r*]</code>. These can be used to define graph analogues of a **Levi-Civita connection** and a **canonical 1-form**, respectively. Whereas the canonical 1-form is an exact construction with a unique result, the Levi-Civita connection need not be uniquely defined. We also distinguish between rays, which take into account the internal "webbing" of the fibers, and their endpoints, called **displacements**. These give different bundles related by a bundle morphism.

We expect our constructions to converge to the corresponding objects in a suitable **Gromov-Hausdorff limit** along sequences of graphs obtained by subdivision. We also want to show how graphs obtained by expansive rewriting give rise to space and continuous notions when aggregated at large observer scales.

<!-- /LLM-PROTECTED -->

## Functions

### Fibered graphs

- `ProtoFiberedGraph` the total graph and its projection, as an inert object
- `ProtoTotalSpace`, `ProtoProjection` the total graph and the projection association
- `ProtoBaseSpace` the reconstructed base, including isolated projection values
- `ProtoFiber`, `ProtoFibers` the induced graph over one base vertex or every base vertex
- `RandomProtoFiberedGraph` nonempty fibers and transverse edges under explicit property and count constraints
- `ProtoEdgeLiftMultiplicity` the transverse neighbour count at every total vertex over every adjacent base vertex

- `ProtoFiberedGraphQ`, `ProtoEqualFiberSizesQ`, `ProtoIsomorphicFibersQ`
- `ProtoFibrationQ`, `ProtoAtMostOneEdgeLiftQ`, `ProtoUniqueEdgeLiftingQ`
- `ProtoFiberBundleQ`, `ProtoCoveringQ`, `ProtoBundleMorphismQ`

### Sections

- `ProtoSection` an inert right inverse on a chosen base domain
- `RandomProtoSection` sample a section, restrict its domain or extend prescribed values
- `ProtoContinuousSectionQ` test adjacency preservation on the section's domain
- `ProtoParallelSectionQ` test agreement with a selected complete connection

- `ProtoSectionQ`

### Connections and transport

- `ProtoConnection` an inert selection of transverse edges
- `RandomProtoConnection` select complete perfect matchings over every base edge
- `ProtoHorizontalLift` the unique ordered lift from a specified starting vertex
- `ProtoParallelTransport` the induced fiber bijection along a base walk
- `ProtoHolonomy` the fiber permutation around a closed walk
- `ProtoTrivialMonodromyQ` test trivial global monodromy over all base cycles

- `ProtoConnectionQ`, `PermutationCycles` (WL)

### Visualization

- `ProtoFiberedGraphHighlight` highlight sections, connections, walks and fiber graphs in circular, three-dimensional or total-layout views
- `ProtoFiberedGraphViewer` inspect fibers, section values and connections by hovering over the total and base graphs
- `ProtoSubstrateHighlight` highlight ordinary objects on the total graph

### Experimental models

- `ProtoRays` geodesic rays of a fixed length
- `ProtoTangentBundle`, `ProtoCotangentBundle` rays over their initial vertices and reversed rays over their terminal vertices
- `ProtoDisplacementBundle` pairs of base vertices at a fixed distance
- `ProtoBundleMorphism` natural maps between these particular models
- `ProtoFiberedSubstrate` a catalogue of products, coverings, branched examples and geometric models
- `RandomProtoFibration` a random fibered graph with cyclic-width horizontal bands
- `FindProtoLeviCivitaConnection` metric-selected partial matchings of a displacement model
- `ProtoHolonomyAngle`, `ProtoCovariantDerivative`, `ProtoCanonicalOneForm` metric measurements in that model
