---
Template: Guide
Name: EuclideanProtoGeometry
Title: Euclidean ProtoGeometry
Context: ProtoGeometry`
Paclet: ProtoGeometry
URI: ProtoGeometry/guide/EuclideanProtoGeometry
Keywords: [Euclidean geometry, shell, synthetic geometry, graph, symbolic object, point, segment, ray, line, parallel, perpendicular, circle, arc, bisector, ellipse, ball, tube, cylinder, cone, polygon, hull, angle, shapes, gestalt, scene]
RelatedGuides: [RiemannianProtoGeometry, ProtoSubstrates, Experimental]
RelatedTutorials: [BreathlessLineTutorial, StraighteningAtScaleTutorial]
---

<!-- LLM-PROTECTED: Do not rewrite the Abstract or Functions sections unless explicitly asked. -->
<!-- The protected Functions prose was moved verbatim into the Abstract on 2026-10-13 (user's call). build_docs.wls renders each paragraph as its own GuideAbstract cell. Source record: ../../../Archive/ProtoGeometryDocSources.md. -->

## Abstract

*Reviewed by Pavel Hajek on 18 October 2026.*

Euclidean ProtoGeometry studies geometric objects on graphs using synthetic methods. An object may have several realizations on a given graph. We study these families, their mutual relations, and constructions formed by successive operations.

If space is represented by a large graph, we may view it as a web of paths. Infinitesimality is an idealized abstraction of our large-scale perception of this web. This leads to the idealization of space as a “continuous web” supporting objects such as the “breadthless line.” ProtoGeometry works directly with the discrete substrate at a chosen observer scale and aggregates instead of subdivides.

A geometric object may have several realizations on a graph. We treat these realizations together as a multi-object. Choosing realizations at successive construction steps generates a branching multiway system. For a fixed construction scheme, the prescribed dependency graph is the same across branches, although the geometric realizations may differ. We call this fixed dependency structure causal invariance.

We associate each multi-object with vertex and edge densities by counting occurrences across its realizations. For a finite nonempty family, dividing by the number of realizations gives expected occupation under uniform sampling. Further normalization gives probability measures on vertices or edges. We ask when suitable scaling and assumptions on the graph sequence make these measures converge weakly to measures supported on classical “thin” geometric objects.

We also seek an axiomatic system for Euclidean protogeometry and conditions defining Euclidean-like graph sequences. The aim is to recover the objects, relations and axioms of classical Euclidean geometry in an appropriate scaling limit.

We use inert objects such as <code>[ProtoSegment]()[*p*, *q*]</code>, independent of a graph substrate. <code>[ProtoMeasurement]()[*g*, *obj*, *property*]</code> then computes a property of an object on a concrete graph. Ambiguous objects also have named samplers; for example, <code>[RandomProtoSegment]()[*g*, ProtoSegment[*p*, *q*], *k*]</code> gives up to *k* shortest paths from *p* to *q* as vertex lists.

Segments, rays, lines and arcs have compact representations as directed acyclic graphs such that the chains correspond to individual representatives. This allows densities to be computed efficiently without enumerating every path.

Inspired by [GeometricScene](https://reference.wolfram.com/language/ref/GeometricScene.html), [ProtoScene]() lets us describe a construction through named objects and hypotheses. <code>[RandomProtoSceneInstance]()[*scene*, *graph*]</code> draws an admissible instance on a given substrate, and <code>[ProtoSceneViewer]()[*scene*, *graph*]</code> displays the construction step by step in both the causal and branchial directions.

<!-- /LLM-PROTECTED -->

## Functions

### Substrates and drawing

- `ProtoSubstrate` the named example graphs at size "Small", "Medium" or "Large"
- `ProtoSubstrateHighlight` the densities of a list of objects drawn on a graph, one palette colour each

### Points

- `ProtoPoint` a point drawn from a region
- `RandomProtoPoint` a random vertex of a region, or a tuple of vertices at prescribed mutual distances
- `ProtoRegionNearest` the vertices of a region nearest to a query point, retaining all ties
- `RandomProtoRegionNearest` a random nearest point when the minimum is tied
- `GraphDistance` (WL) the path metric $d$ of the substrate

### Segments

- `ProtoSegment` the segment from $p$ to $q$, all shortest paths between them at once
- `RandomProtoSegment` random shortest paths from $p$ to $q$ as vertex lists
- `ProtoMidpoint` the central layer or two central layers of the oriented segment graph
- `RandomProtoMidpoint` a random vertex in the centre of the segment
- `ProtoPerpendicularBisector` the unique equidistant locus $\{v : d(p,v) = d(q,v) < \infty\}$
- `ProtoEquidistantSet` the unique multipoint equidistant locus
- `FindShortestPath` (WL) one shortest path from $p$ to $q$

- `ProtoSegmentQ`, `UniqueProtoSegmentQ`, `FindProtoPolylineSubdivision`, `MetricInterval`

### Rays and Lines

- `ProtoHalfLine` the ray from $p$ through $q$, the shortest paths no neighbour prolongs past their end
- `ProtoInfiniteLine` the line through $p$ and $q$, the shortest paths no neighbour prolongs at either end
- `RandomProtoHalfLine`, `RandomProtoInfiniteLine` random rays and lines as vertex lists

- `ProtoHalfLineQ`, `ProtoInfiniteLineQ`

### Arcs and Circles

- `ProtoArc` the arc about $c$ through an ordered list of points
- `ProtoCircle` the circles about $c$ at radius $r$, the shortest cycles of the shell that separate $c$ from the outside
- `ProtoCircleThrough` the shortest admissible circles through prescribed vertices in a fixed radial band
- `RandomProtoArc`, `RandomProtoCircle` random arcs and circles
- `RandomProtoCircleThrough` random members of a circle-through family

- `ProtoCircleQ`

### Balls and Shells

- `ProtoBall` the closed ball $\{v : d(c,v) \le r\}$ about a vertex or a vertex set
- `ProtoShell` the shell $\{v : r_{min} \le d(c,v) \le r_{max}\}$, a level set of the distance
- `NeighborhoodGraph` (WL) the ball as an induced subgraph

- `ProtoBallQ`, `ProtoShellQ`

### Scenes

- `ProtoScene` a construction stated before any graph: named objects and hypotheses
- `ProtoSceneStep` one construction step of a scene
- `ProtoSceneInstance` a binding of names to concrete objects of a scene
- `RandomProtoSceneInstance` an admissible instance of a scene on a graph
- `ProtoScenePlot` a static figure from saved scene bindings, or explicit geometry at those bindings
- `ProtoSceneViewer` a step-by-step view of a scene

- `GeometricScene` (WL), `RandomInstance` (WL)

### Shapes

- `ProtoSphere` the inclusion-minimal connected subsets of a shell that separate $c$ from the outside
- `ProtoPlane` the separating vertex sets between $p_1$ and $p_2$
- `ProtoEllipse` a shortest separating cycle of $\{v : d(p_1,v) + d(p_2,v) = c\}$
- `ProtoQuadric` the solid $\{v : \sum w_i d(p_i,v) \le c\}$
- `ProtoTube` the union of the balls of radius $r_i$ about vertices $a_i$ of a core
- `ProtoCylinder` the cylinder of radius $r$ about a walk, with flat ends
- `ProtoCone` the cone of a given slope along a walk, apex at its first vertex
- `ProtoSolidOfRevolution` the solid about a walk with a given radius profile
- `ProtoRegularPolygon` the regular $n$-gon whose diagonals have prescribed lengths
- `ProtoConvexHull` the convex hull of a set under shortest paths
- `ProtoBallHull` the intersection of the closed balls containing a set

- `RandomProtoSphere`, `RandomProtoPlane`, `RandomProtoEllipse`, `RandomProtoRegularPolygon`
- `ProtoPlaneQ`, `ProtoEllipseQ`, `ProtoRegularPolygonQ`

### Incidence and reflection

- `FindProtoReflection` the reflections of $x$ through $a$, the vertices $x'$ with $d(x,a) = d(a,x')$ on a shortest path through $a$
- `FindProtoCommonPoint` the points lying on every listed line
- `FindProtoCommonLine` the lines containing every listed vertex
- `FindClosestProtoPoint` the feet of a point on a line

- `ProtoReachableQ`, `ProtoIntersectQ`, `LineCount`, `UniversalLineQ`

### Parallels and perpendiculars

- `RandomProtoParallel` a random parallel to a line through $p$, at constant distance from it
- `FindProtoPerpendicular` the lines through a point perpendicular to a line
- `FindProtoBisectingHyperplane` the perpendicular bisector $\{v : d(p_1,v) = d(p_2,v)\}$, or a slab about it

- `ProtoParallelQ`, `ProtoPerpendicularQ`

### Graphs of Multiobjects

- `IntervalGraph` the directed acyclic graph whose source-to-sink paths are the shortest paths from $p$ to $q$
- `SprayGraph` the directed acyclic graph of all maximal shortest paths from $p$
- `RayGraph` the directed acyclic graph of maximal shortest paths from $p$ through $q$
- `BeamGraph` the directed acyclic graphs of the lines through $p$ and $q$
- `ArcGraph` the carrier graph of an arc about $c$
- `PathSubgraph` the union of paths between two vertices, with optional path-length bounds

- `Subgraph` (WL), `HighlightGraph` (WL)

### Properties and Measurements

- `ProtoMeasurement` a property of an object on a graph: its graph, cardinality, length, densities or measures
- `ProtoAngle` the arc-length measurement between $q_1$ and $q_2$ about $p$
- `ProtoMemberQ` whether a vertex list is a member of an object on a graph
- `ProtoIntersection` the intersection of two objects, with the product of their densities
- `ProtoUnion` the union of two objects, with the sum of their densities

- `ProtoGeometricAssertion`, `ProtoGeometricTest`
