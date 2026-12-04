---
Template: Guide
Name: RiemannianProtoGeometry
Title: Riemannian ProtoGeometry
Context: ProtoGeometry`
ContextPath: [WolframInstitute`DiscreteGeometry`]
Paclet: ProtoGeometry
URI: ProtoGeometry/guide/RiemannianProtoGeometry
Keywords: [Riemannian geometry, graph, geodesic, scale, ball, shell, tube, volume growth, dimension, scalar curvature, metric tensor]
RelatedGuides: [EuclideanProtoGeometry, ProtoTopology, ProtoAnalysis, ProtoFiberBundles, Experimental]
RelatedTutorials: [MetricTensorTutorial, VolumeMeasurementTutorial, DimensionTutorial, SpatialCoordinatization]
---

<!-- LLM-PROTECTED: Do not rewrite the Abstract or Functions sections unless explicitly asked. -->
<!-- The protected Functions prose was moved verbatim into the Abstract on 2026-10-13 (user's call):
     markup only, symbols linked, bold dropped. build_docs.wls renders each paragraph as its own
     GuideAbstract cell. -->

## Abstract

*Reviewed by Pavel Hajek on 18 October 2026.*

Riemannian ProtoGeometry describes and distinguishes graphs as **geometric substrates**. In contrast, synthetic protogeometry asks only whether certain postulates are satisfied by the substrate so that its propositions about geometric objects hold.

Riemann viewed space as an infinitesimal webbing of paths and, by imposing conditions on the infinitesimal length element, arrived at the **quadratic metric tensor** as the lowest-order data satisfying those conditions. This split continuous geometry into a manifold, which carries the topology and global analysis, and a Riemannian structure. This led people such as Gromov to ask about the moduli space of Riemannian structures on a fixed manifold, or, conversely, to derive topological quantities from Riemannian ones.

In protogeometry, the discrete webbing of paths given by a graph is itself the geometric substrate, so no such split occurs. We relate protogeometry to continuous geometry through **rescaled Gromov–Hausdorff convergence**, where the scaling is determined by the observer's scale. This yields a generalized definition of geometry: if a limit of rescaled graphs is a metric space arising from a Riemannian manifold, then that manifold is uniquely determined up to isomorphism.

A geodesic at observer scale $r$ of length $k$, <code>[ProtoGeodesic]()[*germ*, *r*, *k*]</code>, is a family of walks of length $k$ that are shortest paths in every window of $r$ edges. A representative can be found with <code>[RandomProtoGeodesic]()[…]</code>, and the edge density of the corresponding multi-object with <code>[ProtoMeasurement]()[*g*, *geodesic*, "EdgeDensity"]</code>.

We can measure the volumes of <code>[ProtoBall]()[*p*, *r0*]</code> for $r_0 \leq r$, <code>[ProtoTube]()[*axis*, *s*]</code> for any ray or line through $p$ and any thickness $s$, and <code>[ProtoCone]()[*axis*, *s*]</code> for slope $s$. Such measurements have asymptotic expansions in the continuous case and can be used to determine **limiting curvature components**. However, no sphere structure exists a priori on [ProtoShell](), so the limiting linear tensors can be compared only through histograms. We can also obtain the histogram of mutual distances between points, which constrains the limiting Riemannian manifold.

We have <code>[ProtoTangentBundle]()[*g*, *r*]</code> which represents vectors at p by rays of length $r$, and these are compactly encoded as chains in the spray graph at $p$. We have an even simpler bundle, <code>[ProtoDisplacementBundle]()[*g*, *r*]</code>, that keeps only the endpoints of rays. We have a minimal model of the Levi-Civita connection, <code>[FindProtoLeviCivitaConnection]()[ProtoDisplacementBundle[*g*, *r*]]</code>, and <code>[ProtoParallelTransport]()[ProtoDisplacementBundle[*g*, *r*], *walk*]</code>.

We also have <code>[ProtoMetricTensor]()[*g*, *p*, *r*]</code>, which computes shortest path projections of rays, displacement commutator <code>[DisplacementCommutator]()[*g*, *d1*, *d2*]</code>, and addition of displacements via midpoints with <code>[DisplacementSum]()[*g*, *d1*, *d2*]</code>. These can be used to illustrate **emergence of linearity**.

<!-- /LLM-PROTECTED -->

## Functions

### Scale geodesics

- `ProtoGeodesic` the geodesics at scale $s$ through a germ, walks that are shortest paths in every window of $s$ steps
- `RandomProtoGeodesic` random geodesics at scale $s$ grown from a vertex or a walk
- `ProtoGeodesicQ` whether a walk is a geodesic at scale $s$
- `FindShortestPath` (WL) a geodesic at infinite scale, a shortest path

- `ProtoWalkQ`, `ProtoSegmentQ`

### Straight walks

- `RandomProtoWalk` walks grown from a germ; `{"Geodesic", "Straightness" -> β}` weighs each step by its mean gain, and the bare `"Geodesic"` is a shortest path
- A step from the tip $w_t$ of the window $(w_0, \dots, w_t)$ to a neighbour $v$ has the gain $g_i(v) = d(w_i, v) - d(w_i, w_t) \in \{-1, 0, 1\}$ against each earlier vertex, and the mean gain $g(v) = \frac{1}{t} \sum_{i < t} g_i(v)$.
- The walk draws $v$ with probability proportional to $e^{\beta g(v)}$. Only differences of scores matter, so the mean gain ranks like the total distance $\sum_{i < t} d(w_i, v)$ to the window, and the exponential is the only such weight.
- On a mesh whose path distance is a rounding of the Euclidean distance, $g(v) \approx \cos\theta$ for a turn by the angle $\theta$, since the roundings up and down balance along a window not aligned with the mesh. The turning angle follows the von Mises distribution $e^{\beta \cos\theta}$, approximately Gaussian with variance $1/\beta$.
- On the square grid a turn by $90^\circ$ has gain $1$ as well, and the straightest walks are staircases.

### Distances between objects

- `ProtoDistance` the graph distance between the supports of two objects, with a choice of aggregation

### Balls, shells and tubes

- `ProtoBall` the closed ball $\{v : d(c, v) \le r\}$
- `ProtoShell` the shell $\{v : r_{min} \le d(c, v) \le r_{max}\}$, a level set of the distance
- `ProtoTube` the tube of thickness $s$ about a ray or a line
- `ProtoCone` the cone of slope $s$ along a ray
- `NeighborhoodGraph` (WL) the ball as an induced subgraph

### Volume measurements

- `ProtoMeasurement` the counting measure $|A|$ of a region and its Riemannian measure $|A^\circ|$, the size of its interior
- `LogDifferenceQuotients` the discrete logarithmic derivative $d \log w / d \log r$ of a volume profile
- `DimensionCurvatureFit` dimension and scalar curvature from the log-difference quotients
- `VolumeGrowthObservables` the ball and sphere profiles, quotients and fits at a vertex
- `ProtoSubstrate` the example substrates the volumes are measured on

### The metric tensor

- `ProtoMetricTensor` the matrix $d(p, u) / d(p, v)$ over pairs of vertices, $u$ the foot of $v$ on the interval $I(p, w)$

### Bundles, connection and linearity

- `ProtoTangentBundle` vectors at a vertex as rays of length $r$
- `ProtoDisplacementBundle` vectors at a vertex as endpoints of rays of length $r$
- `FindProtoLeviCivitaConnection` the Levi-Civita connection of a displacement bundle
- `ProtoParallelTransport` the parallel transport along a walk
- `DisplacementSum` the sum of two displacements via midpoints
- `DisplacementCommutator` the commutator loop of two displacements


### Linear structure and comparison angles

- `ProtoScalarProduct` the product $d(o,u)d(o,v)\cos\theta$ based at $o$
- `FindProtoLinearCombination` the vertices realising a linear combination of vertices based at $o$
- `ProtoComparisonAngle` the comparison angle of a metric triangle in a model of prescribed curvature

### Orthogonal axes and coordinates

- `FindProtoOrthogonalAxes` a maximal set of mutually perpendicular lines through a centre
- `FindProtoOrthogonalRays` a maximal set of mutually perpendicular rays from a centre
- `FindProtoSpanningAxes` $n$ well-separated longest shortest paths across a graph
- `OrthogonalCoordinates` the signed position of the foot of each vertex on each axis

### Rectilinear coordinates from a frame

- `FindProtoCoordinateAxes` chooses oriented shortest-path axes through an origin and direction vertices, preserving each germ's geodesic-interval excess during extension
- `RectilinearCoordinates` maps every vertex to signed integer nearest-axis coordinates from a frame `{O, A, B, C}`, or any number of directions

The spatial graph must be connected, simple, undirected, unweighted and untagged.
The default `"SelectCoordinate" -> Min` chooses the smallest signed position at a projection tie; `Max`, `First` and `Last` are also supported.
The `"Axes"` option accepts explicit oriented geodesic vertex lists.
The axes need not be orthogonal, and different vertices can receive the same coordinate tuple.
Use this association as the projection of `ProtoFiberedGraph` to retain the corresponding fibers.
