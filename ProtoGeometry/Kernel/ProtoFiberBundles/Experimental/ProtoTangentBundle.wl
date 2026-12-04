Package[ "ProtoGeometry`" ]

(* ProtoGeometry` :: ProtoFiberBundles :: Experimental :: ProtoTangentBundle *)

(* The ideas are ProtoGaugeTheory's (Kernel/TangentBundle.wl, CotangentBundle.wl at e5dc83b, whose germ bundles ProtoGaugeTheory keeps);
   the ray and displacement bundles are new here *)

ProtoRays[ g_Graph, p_, r_Integer?NonNegative ] :=
  With[ { dist = AssociationThread[ VertexList @ g, GraphDistance[ g, p ] ] },
    Nest[
      rays |-> Catenate[ ( w |-> Append[ w, # ] & /@ Select[ AdjacencyList[ g, Last @ w ], Lookup[ dist, Key @ # ] == Length @ w & ] ) /@ rays ],
      { { p } },
      r ] ]

(* The vertexwise rule: two tuples of base vertices are adjacent iff at every position their entries are equal or adjacent,
   so the adjacency matrix is the product over positions of the sparse closeness matrix restricted to the tuples *)

ProtoTotalSpace[ ProtoTangentBundle[ g_Graph, r_Integer?Positive ] ] :=
  With[ { rays = Catenate[ ProtoRays[ g, #, r ] & /@ VertexList @ g ] },
    If[ rays === { }, Graph[ { }, { } ], With[
      { close = AdjacencyMatrix @ g + IdentityMatrix[ VertexCount @ g, SparseArray ], indices = Map[ VertexIndex[ g, # ] &, rays, { 2 } ] },
      { adjacency = UpperTriangularize[ Times @@ ( close[[ #, # ]] & /@ Transpose @ indices ), 1 ] },
      Graph[ rays, UndirectedEdge @@@ Map[ rays[[ # ]] &, Sort @ adjacency[ "NonzeroPositions" ], { 2 } ] ] ] ] ]

ProtoTotalSpace[ ProtoCotangentBundle[ g_Graph, r_Integer?Positive ] ] :=
  With[ { tangent = ProtoTotalSpace @ ProtoTangentBundle[ g, r ] },
    Graph[ Reverse /@ VertexList @ tangent, Map[ Reverse, EdgeList @ tangent, { 2 } ] ] ]

ProtoTotalSpace[ ProtoDisplacementBundle[ g_Graph, r_Integer?Positive ] ] :=
  With[ { indices = If[ VertexCount @ g === 0, { }, Position[ GraphDistanceMatrix @ g, r, { 2 } ] ] },
    If[ indices === { }, Graph[ { }, { } ], With[
      { close = AdjacencyMatrix @ g + IdentityMatrix[ VertexCount @ g, SparseArray ], pairs = Part[ VertexList @ g, # ] & /@ indices },
      { adjacency = UpperTriangularize[ close[[ First /@ indices, First /@ indices ]] close[[ Last /@ indices, Last /@ indices ]], 1 ] },
      Graph[ pairs, UndirectedEdge @@@ Map[ pairs[[ # ]] &, Sort @ adjacency[ "NonzeroPositions" ], { 2 } ] ] ] ] ]

ProtoProjection[ ProtoTangentBundle[ g_Graph, r_Integer?Positive ] ] :=
  AssociationMap[ First, Catenate[ ProtoRays[ g, #, r ] & /@ VertexList @ g ] ]

(* A covector at p is a ray arriving at p, the reversal of a ray leaving p *)

ProtoProjection[ ProtoCotangentBundle[ g_Graph, r_Integer?Positive ] ] :=
  AssociationMap[ Last, Reverse /@ Catenate[ ProtoRays[ g, #, r ] & /@ VertexList @ g ] ]

ProtoProjection[ ProtoDisplacementBundle[ g_Graph, r_Integer?Positive ] ] :=
  AssociationMap[ First, Part[ VertexList @ g, # ] & /@ If[ VertexCount @ g === 0, { }, Position[ GraphDistanceMatrix @ g, r, { 2 } ] ] ]

ProtoFiberedGraph[ fib : ( ProtoTangentBundle[ _Graph, _Integer?Positive ] |
    ProtoCotangentBundle[ _Graph, _Integer?Positive ] | ProtoDisplacementBundle[ _Graph, _Integer?Positive ] ) ] :=
  ProtoFiberedGraph[ ProtoTotalSpace @ fib, ProtoProjection @ fib ]

(* Materialize a model's total graph once before applying the structural predicates. *)

ProtoFiberedGraphQ[ fib : ( ProtoTangentBundle[ _Graph, _Integer?Positive ] |
    ProtoCotangentBundle[ _Graph, _Integer?Positive ] | ProtoDisplacementBundle[ _Graph, _Integer?Positive ] ) ] :=
  ProtoFiberedGraphQ[ ProtoFiberedGraph[ fib ] ]

ProtoEqualFiberSizesQ[ fib : ( ProtoTangentBundle[ _Graph, _Integer?Positive ] |
    ProtoCotangentBundle[ _Graph, _Integer?Positive ] | ProtoDisplacementBundle[ _Graph, _Integer?Positive ] ) ] :=
  ProtoEqualFiberSizesQ[ ProtoFiberedGraph[ fib ] ]

ProtoIsomorphicFibersQ[ fib : ( ProtoTangentBundle[ _Graph, _Integer?Positive ] |
    ProtoCotangentBundle[ _Graph, _Integer?Positive ] | ProtoDisplacementBundle[ _Graph, _Integer?Positive ] ) ] :=
  ProtoIsomorphicFibersQ[ ProtoFiberedGraph[ fib ] ]

ProtoAtMostOneEdgeLiftQ[ fib : ( ProtoTangentBundle[ _Graph, _Integer?Positive ] |
    ProtoCotangentBundle[ _Graph, _Integer?Positive ] | ProtoDisplacementBundle[ _Graph, _Integer?Positive ] ) ] :=
  ProtoAtMostOneEdgeLiftQ[ ProtoFiberedGraph[ fib ] ]

ProtoUniqueEdgeLiftingQ[ fib : ( ProtoTangentBundle[ _Graph, _Integer?Positive ] |
    ProtoCotangentBundle[ _Graph, _Integer?Positive ] | ProtoDisplacementBundle[ _Graph, _Integer?Positive ] ) ] :=
  ProtoUniqueEdgeLiftingQ[ ProtoFiberedGraph[ fib ] ]

ProtoCoveringQ[ fib : ( ProtoTangentBundle[ _Graph, _Integer?Positive ] |
    ProtoCotangentBundle[ _Graph, _Integer?Positive ] | ProtoDisplacementBundle[ _Graph, _Integer?Positive ] ) ] :=
  ProtoCoveringQ[ ProtoFiberedGraph[ fib ] ]

ProtoFibrationQ[ fib : ( ProtoTangentBundle[ _Graph, _Integer?Positive ] |
    ProtoCotangentBundle[ _Graph, _Integer?Positive ] | ProtoDisplacementBundle[ _Graph, _Integer?Positive ] ) ] :=
  ProtoFibrationQ[ ProtoFiberedGraph[ fib ] ]

ProtoFiberBundleQ[ fib : ( ProtoTangentBundle[ _Graph, _Integer?Positive ] |
    ProtoCotangentBundle[ _Graph, _Integer?Positive ] | ProtoDisplacementBundle[ _Graph, _Integer?Positive ] ) ] :=
  ProtoFiberBundleQ[ ProtoFiberedGraph[ fib ] ]

ProtoBundleMorphism[ ProtoTangentBundle[ g_Graph, r_Integer ], ProtoDisplacementBundle[ h_Graph, r_Integer ] ] /;
    Sort @ VertexList @ g === Sort @ VertexList @ h && Sort[ Sort /@ EdgeList @ g ] === Sort[ Sort /@ EdgeList @ h ] :=
  ray |-> { First @ ray, Last @ ray }

ProtoBundleMorphism[ ProtoTangentBundle[ g_Graph, r_Integer ], ProtoTangentBundle[ h_Graph, s_Integer ] ] /;
    0 < s < r && Sort @ VertexList @ g === Sort @ VertexList @ h && Sort[ Sort /@ EdgeList @ g ] === Sort[ Sort /@ EdgeList @ h ] :=
  ray |-> Take[ ray, s + 1 ]

ProtoBundleMorphism[ ProtoTangentBundle[ g_Graph, r_Integer ], ProtoCotangentBundle[ h_Graph, r_Integer ] ] /;
    Sort @ VertexList @ g === Sort @ VertexList @ h && Sort[ Sort /@ EdgeList @ g ] === Sort[ Sort /@ EdgeList @ h ] :=
  Reverse

ProtoBundleMorphism[ ProtoCotangentBundle[ g_Graph, r_Integer ], ProtoTangentBundle[ h_Graph, r_Integer ] ] /;
    Sort @ VertexList @ g === Sort @ VertexList @ h && Sort[ Sort /@ EdgeList @ g ] === Sort[ Sort /@ EdgeList @ h ] :=
  Reverse
