# Contributing to Emergent Geometry

Start with the geometric question.
A reader should be able to work through the smallest example by hand and know which quantity the program will return.

## Write the mathematics

We follow the [Multihistory mathematical writing conventions](https://github.com/Multihistory/multihistory.github.io/blob/main/CONTRIBUTING.md#mathematical-writing).
Use the following order when a contribution introduces or changes a construction.

1. **Question.** Say what the construction measures and why an observer might use it.
2. **Definition.** Give the substrate, hypotheses and notation in order of use.
   State the admissible objects, the equivalence relation on their representations and the quantity being minimized or measured.
   Specify what happens on empty or disconnected input.
3. **Proposition.** State the claim with its hypotheses before presenting the algorithm.
   If a result is conjectural, label it a conjecture.
   Identify finite observations and open questions explicitly.
4. **Proof or justification.** Give the idea first.
   Write down the key identity or construction and explain each deduction.
   Check the hypotheses of any cited result and link the precise theorem or equation.
   State what remains unproved.
5. **Example.** Work out a small case and give an executable check.
   Include an obstruction when it explains a hypothesis or separates two plausible definitions.

Use short sentences and one sentence per source line in Markdown prose.
Keep the notation and terminology of the paper being discussed.
Preserve authors' wording and attribution when revising existing material.
Keep supporting arguments close to the statement they justify.
Use a remark for a short extension and a separate section for a longer computation.

### Example of a definition and proof

**Question.** How many shortest paths join opposite corners of a square grid?

**Definition.** Let $G_n$ have vertex set $\{0,\ldots,n\}^2$ and an undirected unit edge between vertices at taxicab distance one.
A segment from $(0,0)$ to $(n,n)$ is the family of shortest walks in that order.
Two walks agree when their vertex sequences agree.

**Proposition.** For $n\geq 1$ the length is $2n$ and the cardinality is $\binom{2n}{n}$.

**Proof.** Each step increases the sum of the coordinates by at most one.
The sum must increase by $2n$, so every shortest walk consists of $n$ right steps and $n$ up steps.
Their order is determined by the positions of the right steps.
Every choice of $n$ positions yields such a walk.

**Check.** The nine vertices of a three-by-three grid support six shortest paths of length four.

```wl
ProtoMeasurement[GridGraph[{3, 3}], ProtoSegment[1, 9], {"Length", "Cardinality"}]
```

This counts paths with fixed endpoints.
A probability measure on the paths is an additional choice.

## Connect the definition to the implementation

- State which edges, weights, orientations and labels are allowed.
  Keep assumptions local to the operation.
  Tests on relabeled graphs should include list-valued vertices when these might be confused with walks.
- Distinguish a symbolic family, a member, its representation and an observable.
  Explain whether a count uses distinct objects or representations with multiplicity.
  Say how membership treats order, rotations, reversals and repeated vertices.
- For a density, specify its support and normalization.
  For a sampler, give the law, the replacement rule, the meaning of an exact count and the behavior of `UpTo` and `All` when available.
  Include a graph on which local random choices and uniform sampling of complete objects differ.
- Explain why the implementation computes the stated object.
  For a faster method based on extra structure, define its output independently and state when it agrees with the reference definition.
  Give the cost of counting and drawing one member if either materializes the family.
  Distinguish an empty family, an unsupported input and an unfinished search.
- For a convergence claim, specify the sequence, marked points, metric unit, measure, observer scale, comparison map and mode of convergence.
  State what remains fixed and what tends to a limit.
  A finite computation can motivate a limit theorem.

## Organize the paclet documentation

The package is `ProtoGeometry`.
Its public context is ``ProtoGeometry` ``.
Check exports in [the kernel entry point](ProtoGeometry/Kernel/ProtoGeometry.wl), usage messages in [Usage.wl](ProtoGeometry/Kernel/Usage.wl) and the [paclet metadata](ProtoGeometry/PacletInfo.wl).

| Page | Markdown under `ProtoGeometry/docs/` | Template | URI | Notebook under `ProtoGeometry/Documentation/English/` |
|---|---|---|---|---|
| Symbol | `Symbols/Name.md` | `Symbol` | `ProtoGeometry/ref/Name` | `ReferencePages/Symbols/Name.nb` |
| Guide | `Guides/Name.md` | `Guide` | `ProtoGeometry/guide/Name` | `Guides/Name.nb` |
| Tutorial | `Tutorials/Name.md` | `TechNote` | `ProtoGeometry/tutorial/Name` | `Tutorials/Name.nb` |

### Symbol reference

Give one usage line per distinct signature.
Explain the mathematical object in **Details & Options**, including defaults, admissible inputs, output types and exceptional cases.
Use **Basic Examples** for the smallest meaningful call, **Scope** for variations, **Properties and Relations** for identities and **Possible Issues** for limitations.
Omit sections that add no information.
Keep longer proofs in a linked tutorial.
See [ProtoBall](ProtoGeometry/docs/Symbols/ProtoBall.md) for the section structure.

For a new symbol, start with metadata like this and replace the example names with real links.

```yaml
---
Template: Symbol
Name: ProtoBall
Context: ProtoGeometry`
Paclet: ProtoGeometry
URI: ProtoGeometry/ref/ProtoBall
Keywords: [ball, radius, region]
SeeAlso: [ProtoShell, ProtoTube]
RelatedGuides: [EuclideanProtoGeometry]
---
```

Include a context dependency only when the examples actually need it.
Use the existing source syntax `[ProtoBall]()` for symbol links and `<code>[ProtoBall]()[*c*, *r*]</code>` for signatures.
Write executable examples in fenced `wl` blocks.
Keep evaluations small and reproducible, provide every input and seed examples whose output depends on a draw.

### Guides and tutorials

A guide answers “Which operation should I use?”
Start with an abstract and group related functions by mathematical task.
Link to the symbol pages and the relevant tutorials.
See the [causality guide](ProtoGeometry/docs/Guides/ProtoCausality.md).

A tutorial develops a question through definitions, arguments and computations.
Introduce each figure where it is used.
State the interpretation of a numerical result and its limitations.
See [The Breathless Line](ProtoGeometry/docs/Tutorials/BreathlessLineTutorial.md) for an example connecting a finite calculation to a weak limit.

### Build and check documentation

Edit the Markdown source for generated pages.
Preserve hand-authored notebooks without a corresponding source.
Use [MarkdownToNotebook](https://github.com/WolframInstitute/MarkdownToNotebook/blob/204db7c924ad562757abd13fe390ca56b39a35c3/MarkdownToNotebook.wl) with the checkout loaded.
Generate a changed page into a temporary directory first.
The converter can evaluate examples and reuse cached outputs.
Rerun examples affected by an implementation change in a fresh kernel.

```wl
PacletDirectoryLoad[FileNameJoin[{Directory[], "ProtoGeometry"}]]
Needs["ProtoGeometry`"]
Get[FileNameJoin[{converterDirectory, "MarkdownToNotebook.wl"}]]
source = FileNameJoin[{Directory[], "ProtoGeometry", "docs", "Symbols", "ProtoBall.md"}]
target = FileNameJoin[{CreateDirectory[], "ProtoBall.nb"}]
MarkdownToNotebook[source, target]
```

Set `converterDirectory` to the local converter checkout.
Inspect the title, signatures, rendered formulas, example outputs and navigation links.
For symbols verify the categorization cells for entity type, paclet name, context and URI.
Check that a reference opens under its intended paclet URI.
Commit the reviewed notebook alongside its source.
Keep generated changes confined to affected pages.
For a built paclet the [documentation check](Scripts/README.md) runs locally with `--check`.
Publication is a separate action.

## Types and labels

We follow [SetReplace’s conventions](https://github.com/maxitg/SetReplace/blob/master/.github/CONTRIBUTING.md#types-and-labels).
Choose one GitHub issue **type** for the main purpose of the work.
Multihistory shares the available types across repositories.
In Emergent Geometry, use `Weed` for a defect and choose the most specific type below for other work.
Record dependencies with GitHub’s **Blocked by** and **Blocking** relationships.

| Type | When to use it |
| --- | --- |
| `Feature` | Add a capability or deliberately change what an operation computes. |
| `Weed` | Correct a result that violates the definition or fix a failure in existing functionality. |
| `Test` | Add checks for an existing construction. |
| `Documentation` | Explain an existing definition, interface or worked example. |
| `Optimization` | Reduce time or memory while preserving the answer, including any sampling law. |
| `Convenience` | Simplify how a user expresses the same request. |
| `Design` | Change the visual style of a plot, scene or interface. |
| `Refactor` | Reorganize the implementation while preserving its behavior. |
| `Research` | Propose a mathematical model, investigate a conjecture or establish a new result. |

For example, suppose a circle is a shortest simple cycle whose deletion separates the center from the exterior.
Missing a minimizing cycle is a `Weed`.
Counting the same cycles without listing them is an `Optimization`.
Offering a separate method that counts paths across a radial seam is a `Feature`.
Determining when the two counts agree is `Research`.

Apply [labels](https://github.com/Multihistory/EmergentGeometry/labels) to **both issues and pull requests**.
Pull requests take the relevant labels from the issue and have no issue type.

- **Component (purple).** Choose the affected areas.
  Use `synthetic geometry`, `riemannian geometry`, `symplectic geometry`, `causal geometry`, `fiber bundles`, `topology`, `analysis` or `convergence` for the mathematics.
  Use `graph construction`, `visualization`, `utilities` or `infrastructure` for shared tools and workflows.
- **Language (pale yellow).** Use `wolfram language` for implementation, tests or executable examples and `english` for prose-only work.
- **Impact.** Use `breaking` (orange) when existing calls may fail or previous results may change meaning.
  Use `critical` (red) for a weed that makes core functionality unusable or unreliable.
- **Participation (green).** Use `good first issue` for a self-contained introduction to the project and `help wanted` to invite contributions.

## Open a pull request

Branch from the current integration branch of [Multihistory/EmergentGeometry](https://github.com/Multihistory/EmergentGeometry).
Keep one independently testable change together with its tests and documentation.
Link the issue and state dependencies on other branches.
Use [Conventional Commits](https://www.conventionalcommits.org/) for commits and PR titles.
Keep the subject within 72 characters.

Use the [PR template](.github/PULL_REQUEST_TEMPLATE.md).
Write the definition and the argument in the description so reviewers can assess the mathematics before reading the diff.
For maintenance changes, state the operational invariant and its failure mode.
Omit sections that do not apply.

Run the relevant suites in [ProtoGeometry/Tests](ProtoGeometry/Tests) in a fresh kernel loaded from this checkout.
Run `wolframscript -f run_tests.wls` from the repository root for the full suite.
Report the Wolfram version, checks run, results, exclusions and any retries.
Identify the smallest counterexample that fails before the fix and add a regression test for it.
