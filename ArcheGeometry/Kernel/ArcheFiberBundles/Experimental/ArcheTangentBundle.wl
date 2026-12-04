Package[ "ArcheGeometry`" ]

(* ArcheGeometry` :: ArcheFiberBundles :: Experimental :: ArcheTangentBundle *)

(* The ideas are ArcheGaugeTheory's (Kernel/TangentBundle.wl, CotangentBundle.wl at e5dc83b, whose germ bundles ArcheGaugeTheory keeps);
   the ray and displacement bundles are new here *)

ArcheRays[ g_Graph, p_, r_Integer?NonNegative ] :=
  With[ { dist = AssociationThread[ VertexList @ g, GraphDistance[ g, p ] ] },
    Nest[
      rays |-> Catenate[ ( w |-> Append[ w, # ] & /@ Select[ AdjacencyList[ g, Last @ w ], Lookup[ dist, Key @ # ] == Length @ w & ] ) /@ rays ],
      { { p } },
      r ] ]

(* The vertexwise rule: two tuples of base vertices are adjacent iff at every position their entries are equal or adjacent,
   so the adjacency matrix is the product over positions of the sparse closeness matrix restricted to the tuples *)

ArcheTotalSpace[ ArcheTangentBundle[ g_Graph, r_Integer?Positive ] ] :=
  With[ { rays = Catenate[ ArcheRays[ g, #, r ] & /@ VertexList @ g ] },
    If[ rays === { }, Graph[ { }, { } ], With[
      { close = AdjacencyMatrix @ g + IdentityMatrix[ VertexCount @ g, SparseArray ], indices = Map[ VertexIndex[ g, # ] &, rays, { 2 } ] },
      { adjacency = UpperTriangularize[ Times @@ ( close[[ #, # ]] & /@ Transpose @ indices ), 1 ] },
      Graph[ rays, UndirectedEdge @@@ Map[ rays[[ # ]] &, Sort @ adjacency[ "NonzeroPositions" ], { 2 } ] ] ] ] ]

ArcheTotalSpace[ ArcheCotangentBundle[ g_Graph, r_Integer?Positive ] ] :=
  With[ { tangent = ArcheTotalSpace @ ArcheTangentBundle[ g, r ] },
    Graph[ Reverse /@ VertexList @ tangent, Map[ Reverse, EdgeList @ tangent, { 2 } ] ] ]

ArcheTotalSpace[ ArcheDisplacementBundle[ g_Graph, r_Integer?Positive ] ] :=
  With[ { indices = If[ VertexCount @ g === 0, { }, Position[ GraphDistanceMatrix @ g, r, { 2 } ] ] },
    If[ indices === { }, Graph[ { }, { } ], With[
      { close = AdjacencyMatrix @ g + IdentityMatrix[ VertexCount @ g, SparseArray ], pairs = Part[ VertexList @ g, # ] & /@ indices },
      { adjacency = UpperTriangularize[ close[[ First /@ indices, First /@ indices ]] close[[ Last /@ indices, Last /@ indices ]], 1 ] },
      Graph[ pairs, UndirectedEdge @@@ Map[ pairs[[ # ]] &, Sort @ adjacency[ "NonzeroPositions" ], { 2 } ] ] ] ] ]

ArcheProjection[ ArcheTangentBundle[ g_Graph, r_Integer?Positive ] ] :=
  AssociationMap[ First, Catenate[ ArcheRays[ g, #, r ] & /@ VertexList @ g ] ]

(* A covector at p is a ray arriving at p, the reversal of a ray leaving p *)

ArcheProjection[ ArcheCotangentBundle[ g_Graph, r_Integer?Positive ] ] :=
  AssociationMap[ Last, Reverse /@ Catenate[ ArcheRays[ g, #, r ] & /@ VertexList @ g ] ]

ArcheProjection[ ArcheDisplacementBundle[ g_Graph, r_Integer?Positive ] ] :=
  AssociationMap[ First, Part[ VertexList @ g, # ] & /@ If[ VertexCount @ g === 0, { }, Position[ GraphDistanceMatrix @ g, r, { 2 } ] ] ]

ArcheFiberedGraph[ fib : ( ArcheTangentBundle[ _Graph, _Integer?Positive ] |
    ArcheCotangentBundle[ _Graph, _Integer?Positive ] | ArcheDisplacementBundle[ _Graph, _Integer?Positive ] ) ] :=
  ArcheFiberedGraph[ ArcheTotalSpace @ fib, ArcheProjection @ fib ]

(* Materialize a model's total graph once before applying the structural predicates. *)

ArcheFiberedGraphQ[ fib : ( ArcheTangentBundle[ _Graph, _Integer?Positive ] |
    ArcheCotangentBundle[ _Graph, _Integer?Positive ] | ArcheDisplacementBundle[ _Graph, _Integer?Positive ] ) ] :=
  ArcheFiberedGraphQ[ ArcheFiberedGraph[ fib ] ]

ArcheEqualFiberSizesQ[ fib : ( ArcheTangentBundle[ _Graph, _Integer?Positive ] |
    ArcheCotangentBundle[ _Graph, _Integer?Positive ] | ArcheDisplacementBundle[ _Graph, _Integer?Positive ] ) ] :=
  ArcheEqualFiberSizesQ[ ArcheFiberedGraph[ fib ] ]

ArcheIsomorphicFibersQ[ fib : ( ArcheTangentBundle[ _Graph, _Integer?Positive ] |
    ArcheCotangentBundle[ _Graph, _Integer?Positive ] | ArcheDisplacementBundle[ _Graph, _Integer?Positive ] ) ] :=
  ArcheIsomorphicFibersQ[ ArcheFiberedGraph[ fib ] ]

ArcheAtMostOneEdgeLiftQ[ fib : ( ArcheTangentBundle[ _Graph, _Integer?Positive ] |
    ArcheCotangentBundle[ _Graph, _Integer?Positive ] | ArcheDisplacementBundle[ _Graph, _Integer?Positive ] ) ] :=
  ArcheAtMostOneEdgeLiftQ[ ArcheFiberedGraph[ fib ] ]

ArcheUniqueEdgeLiftingQ[ fib : ( ArcheTangentBundle[ _Graph, _Integer?Positive ] |
    ArcheCotangentBundle[ _Graph, _Integer?Positive ] | ArcheDisplacementBundle[ _Graph, _Integer?Positive ] ) ] :=
  ArcheUniqueEdgeLiftingQ[ ArcheFiberedGraph[ fib ] ]

ArcheCoveringQ[ fib : ( ArcheTangentBundle[ _Graph, _Integer?Positive ] |
    ArcheCotangentBundle[ _Graph, _Integer?Positive ] | ArcheDisplacementBundle[ _Graph, _Integer?Positive ] ) ] :=
  ArcheCoveringQ[ ArcheFiberedGraph[ fib ] ]

ArcheFibrationQ[ fib : ( ArcheTangentBundle[ _Graph, _Integer?Positive ] |
    ArcheCotangentBundle[ _Graph, _Integer?Positive ] | ArcheDisplacementBundle[ _Graph, _Integer?Positive ] ) ] :=
  ArcheFibrationQ[ ArcheFiberedGraph[ fib ] ]

ArcheFiberBundleQ[ fib : ( ArcheTangentBundle[ _Graph, _Integer?Positive ] |
    ArcheCotangentBundle[ _Graph, _Integer?Positive ] | ArcheDisplacementBundle[ _Graph, _Integer?Positive ] ) ] :=
  ArcheFiberBundleQ[ ArcheFiberedGraph[ fib ] ]

ArcheBundleMorphism[ ArcheTangentBundle[ g_Graph, r_Integer ], ArcheDisplacementBundle[ h_Graph, r_Integer ] ] /;
    Sort @ VertexList @ g === Sort @ VertexList @ h && Sort[ Sort /@ EdgeList @ g ] === Sort[ Sort /@ EdgeList @ h ] :=
  ray |-> { First @ ray, Last @ ray }

ArcheBundleMorphism[ ArcheTangentBundle[ g_Graph, r_Integer ], ArcheTangentBundle[ h_Graph, s_Integer ] ] /;
    0 < s < r && Sort @ VertexList @ g === Sort @ VertexList @ h && Sort[ Sort /@ EdgeList @ g ] === Sort[ Sort /@ EdgeList @ h ] :=
  ray |-> Take[ ray, s + 1 ]

ArcheBundleMorphism[ ArcheTangentBundle[ g_Graph, r_Integer ], ArcheCotangentBundle[ h_Graph, r_Integer ] ] /;
    Sort @ VertexList @ g === Sort @ VertexList @ h && Sort[ Sort /@ EdgeList @ g ] === Sort[ Sort /@ EdgeList @ h ] :=
  Reverse

ArcheBundleMorphism[ ArcheCotangentBundle[ g_Graph, r_Integer ], ArcheTangentBundle[ h_Graph, r_Integer ] ] /;
    Sort @ VertexList @ g === Sort @ VertexList @ h && Sort[ Sort /@ EdgeList @ g ] === Sort[ Sort /@ EdgeList @ h ] :=
  Reverse
