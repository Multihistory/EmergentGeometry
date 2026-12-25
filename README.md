> ⚠️ **Experimental research code.** The language and API are actively developing.

# Emergent Geometry

ProtoGeometry is the Wolfram Language paclet for this project.
It contains experimental code and a developing language for geometry emerging as an effective description of large graphs at a large observer scale.
The work grew out of research at the Wolfram Institute under the direction of [Stephen Wolfram](https://writings.stephenwolfram.com/).
The name draws on the Greek *prōtos*, meaning first.
We start with elementary constructions on graphs and ask which features of familiar geometry emerge as the scale grows.
For the history of this direction, see [Wolfram Institute Involvement](https://p135246.github.io/math/software/2026/11/15/wolfram-involvement.html).

![The emergent triangle: three colored ProtoSegment families on Small, Medium, and Large square tessellation substrates, with interior corners and automatic graph layouts.](assets/emergent-triangle.png)

Our goal is to demonstrate how **Euclidean, Riemannian, and symplectic geometry** emerge in limits of graphs. We view a graph as a webbing of paths and seek the essence of geometry in this webbing. An essential element is an observer who determines properties of the observed geometry.

The eventual goal is to explain the emergence of space in hypergraph rewriting models of the universe, as described in the [Wolfram Physics Project technical introduction](https://www.wolframphysics.org/technical-introduction/). Note that hyperedges are not needed to recover the classical geometries.

## 🧩 From subdivision to aggregation

Classical geometry assumes the possibility of infinite subdivision at every scale. This idealization gives us ideally thin objects. Infinitesimality leads to linearity and the possibility of storing geometric information in linear objects. Uniqueness plays a central role in constructions. An indivisible minimal unit — an edge — instead gives us "puffed" or multi-valued objects, multi-valued constructions, and aggregated measurements normalized by the scale.

The language must therefore change. We want to develop it from basic constructions and measurements, following the foundational spirit of Euclid, Riemann, and Hamilton. The aim is to deduce and design a geometric language native to graphs with suitable natural minimal models, and to understand when its classical counterparts emerge.

## 📏 Synthetic (Euclidean) geometry

**Synthetic geometry** studies synthetic objects on arbitrary graph substrates, their moduli spaces, mutual relations, and iterative constructions. Its goal is to explain the emergence of idealized geometric configurations, including those of Euclidean geometry, from purely combinatorial substrates. Since constructions are generally non-unique, we work with **multi-constructions**, where a fixed sequence of construction steps generates a branching multiway system. Although choices may differ across branches, the system is causally invariant in the sense that the dependency graph of construction steps remains unchanged. To each multi-object we associate a vertex density given by normalized occupation frequencies across its realizations; for path-like objects, we similarly associate an edge density. Under suitable refinement and rescaling, these densities, viewed as measures, are expected to converge weakly to measures supported on classical thin geometric objects.

## 🌐 Riemannian geometry

The Riemannian direction studies the graph substrate itself. Riemann described curve length in an n-manifold, which for him was an infinitesimal webbing of paths, using a symmetric metric tensor. On a graph, we begin with measurements at a chosen observer scale: volumes of synthetic objects based at a point, distributions of distances between points, and dimension estimates from ball covering numbers or maximal orthogonal systems. We also propose graph analogues of the metric tensor and Levi-Civita connection. We ask whether, and under what assumptions, these measurements and structures converge to their continuous counterparts along sequences of graphs.

## Causal geometry

The causal geometry module provides chains, antichains, causal intervals, worldlines, longest chains, light cones, and causal-height slices on directed acyclic graphs.
See the [causal geometry guide](ProtoGeometry/docs/Guides/ProtoCausality.md) or its [Wolfram notebook](ProtoGeometry/Documentation/English/Guides/ProtoCausality.nb).
These constructions come from [an earlier Wolfram Institute package](MIGRATION.md#source-credit), which still holds the specialized observer and physical models.
See the [Spatial Coordinatization tutorial](ProtoGeometry/Documentation/English/Tutorials/SpatialCoordinatization.nb) for spatial reconstruction, frame coordinates, coordinate fibers and inter-slice maps.

## 🌀 Symplectic geometry

Our starting point in symplectic geometry is the pairing of momentum with infinitesimal displacement. Integrating this pairing along a path gives the abbreviated action. On a graph, cotangent data at a point p are represented by inward-pointing rays of length r. We also have the notion of a cotangent bundle at scale r and a canonical one-form. We plan to derive dynamics of paths through an action principle and study how Hamiltonian and symplectic descriptions emerge in the limit.

## 🌱 Fibered graphs

We have the notion of fibered graphs, including constructions of tangent and cotangent bundles. These consist of outward- and inward-oriented rays, respectively. The displacement bundle consists of their endpoints, and fibers can be identified with spray graphs at the point. We study fibrations, continuous sections, and connections at scale r, including the canonical one-form and the Levi-Civita connection.

## 🕸️ Topology

Here we study global observer-dependent graph properties. We have the ball intersection complex at scale r and intersection order k. At k = 2, the pairwise-intersection condition gives the Vietoris–Rips complex; at k = ∞, the common-intersection condition gives the Čech complex of the ball covering.
We also have notions of boundary.

## ∫ Analysis on graphs

We develop several forms of aggregation on directed acyclic graphs (DAGs), viewed as fibered graphs over a path graph, together with corresponding derivatives satisfying a fundamental theorem of calculus. Some of these derivatives are nonlocal. We define several methods for coordinatizing a graph, leading to multivariate calculus.

## 🎯 Convergence

We build minimal models on graph substrates and test their predictions by comparing measurable quantities along sequences of pointed metric measure spaces converging in the pointed measured Gromov–Hausdorff sense.
The central question is which graph constructions and observables converge to the intended geometric objects and quantities, and which assumptions on the substrates, measures, and observer scales make this possible.

## ✨ Usage

Load the paclet from the repository root in Wolfram Language:

```wolfram
PacletDirectoryLoad[FileNameJoin[{Directory[], "ProtoGeometry"}]]
Needs["ProtoGeometry`"]
```

The [source documentation](ProtoGeometry/docs/) is available in this repository.
The [online documentation index](https://www.wolframcloud.com/obj/hajek_pavel/ProtoGeometry/Documentation/index.html) is the publication target for the assembled Wolfram Cloud docs.
For existing notebooks, see the [migration table](MIGRATION.md).

## Contributing

See [Contributing to Emergent Geometry](CONTRIBUTING.md) for mathematical writing, paclet documentation, tests and pull requests.

## 🙏 Funding

Pavel Hájek's work on this repository was supported by the John Templeton Foundation grant 63655, [Causality, Observers and Computation: A New Approach to Fundamental Physics and Metamathematics](https://www.templeton.org/grant/causality-observers-and-computation-a-new-approach-to-fundamental-physics-and-metamathematics) at the Wolfram Institute. The opinions expressed are those of the author and do not necessarily reflect the views of the John Templeton Foundation.

## ⚖️ License

- Code: [MIT](LICENSE)
- Mathematical content: [CC BY 4.0](LICENSE-CC-BY-4.0)
