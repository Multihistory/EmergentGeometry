---
Template: Symbol
Name: RandomProtoDeformation
Context: ProtoGeometry`
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/RandomProtoDeformation
Keywords: [deformation, uniform sampling, simple path, distinct paths, random seed, enumeration]
SeeAlso: [ProtoDeformation, FindProtoDeformation, ProtoMeasurement, ProtoMemberQ, RandomProtoWalk]
RelatedGuides: [ProtoTopology]
---

## Usage

<code>[RandomProtoDeformation]()[*g*, *family*]</code> gives one uniformly sampled vertex-list path from the [ProtoDeformation]() family on *g*.

<code>[RandomProtoDeformation]()[*g*, *family*, *n*]</code> gives *n* distinct paths; *n* can be `UpTo[n]` or `All`.

## Details & Options

Every member is a simple path with the reference's ordered endpoints, within its tube and excess-length bounds. Sampling a member does not certify homotopy to the reference; use [FindProtoDeformation]() for a move certificate.

Without a count the result is one vertex list, or `{}` when the family is empty. An integer count gives exactly that many distinct members, or `{}` if fewer exist. `UpTo[n]` gives as many as available up to *n*. `All` enumerates every member in a deterministic order.

| Option | Default | Meaning |
|---|---|---|
| `"NextVertexFunction"` | `Automatic` | uniformly sample distinct members; `Identity` takes members in deterministic order |
| [RandomSeeding]() | `Automatic` | an integer or string for reproducibility; `Inherited` uses the ambient random state |

Uniformity is over complete paths. The sampler counts suffix paths in the family graph, samples distinct integer ranks uniformly without replacement, and decodes the selected ranks. It does not choose each next substrate vertex uniformly.

Exact counting precedes sampling; construction is bounded by the family's `"MaxStates"` option. If that construction is inconclusive, the sampling call remains unevaluated. A larger count does not relax the family constraints.

`All` may have exponentially many results. Use <code>[ProtoMeasurement]()[*g*, *family*, "Cardinality"]</code> when only the count is needed.

## Basic Examples

Sample two distinct simple paths between two vertices of a complete graph:

```wl
SeedRandom[1];
With[{g = CompleteGraph[4]},
  RandomProtoDeformation[g, ProtoDeformation[{1, 2}, UpTo[2]], 2, RandomSeeding -> 1]]
```

Enumerate the edge and the longer route around a square:

```wl
SeedRandom[1];
With[{g = CycleGraph[4]},
  RandomProtoDeformation[g, ProtoDeformation[{1, 2}, UpTo[2]], All, RandomSeeding -> 1]]
```

## Options

### NextVertexFunction

Take the first two members in deterministic order:

```wl
SeedRandom[1];
With[{g = CompleteGraph[4]},
  RandomProtoDeformation[g, ProtoDeformation[{1, 2}, UpTo[2]], 2,
    "NextVertexFunction" -> Identity, RandomSeeding -> 1]]
```

## Properties and Relations

Every sampled path is a member of the specified family:

```wl
SeedRandom[1];
With[{g = CompleteGraph[4]}, {family = ProtoDeformation[{1, 2}, UpTo[2]]},
  AllTrue[RandomProtoDeformation[g, family, 3, RandomSeeding -> 1], ProtoMemberQ[g, family, #] &]]
```
