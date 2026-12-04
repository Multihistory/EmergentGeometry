Package[ "ArcheGeometry`" ]

(* ArcheGeometry` :: EuclideanArcheGeometry :: ArcheTube *)

(* the tube { v : min_i ( d(a_i, v) - r_i ) <= 0 } along the core a_1, ..., a_m; a band profile { s_i, t_i } keeps the v with
   min_i ( d(a_i, v) - t_i ) <= 0 <= min_i ( d(a_i, v) - s_i ), the outer tube less the open inner one, and a constant band { s, t } is
   { v : s <= d(v, core) <= t } *)

ArcheMeasurement[ graph_Graph, ArcheTube[ core_, s : _?NumericQ | Infinity ], "VertexDensity" ] :=
  With[
    { support = Keys @ If[ VertexQ[ graph, core ] || MatchQ[ core, _List | _Association | _Graph ],
        ArcheMeasurement[ graph, core, "VertexDensity" ],
        ArcheMeasurement[ graph, core, "VertexDensity" ] ] },
    AssociationThread[ Union @ VertexList @ NeighborhoodGraph[ graph, support, Floor @ Min[ s, VertexCount @ graph ] ], 1 ] ]

ArcheMeasurement[ graph_Graph, ArcheTube[ core_, { s : _?NumericQ | Infinity, t : _?NumericQ | Infinity } ], "VertexDensity" ] :=
  AssociationThread[
    Complement[
      Keys @ ArcheMeasurement[ graph, ArcheTube[ core, t ], "VertexDensity" ],
      If[ s > 0, Keys @ ArcheMeasurement[ graph, ArcheTube[ core, Ceiling[ s ] - 1 ], "VertexDensity" ], { } ] ],
    1 ]

ArcheMeasurement[ graph_Graph, ArcheTube[ core_, profile_ ], "VertexDensity" ] :=
  ArcheMeasurement[ graph, ArcheTube[ core, profile, Method -> "Balls" ], "VertexDensity" ]

(* "Sliced" reads the profile at the nearest axis vertex, the discrete foot of the perpendicular, a tie lying in every nearest slice.  Past each
   end of an open axis the neighbours v of the end with d(v, a_k) == k along the axis prolong it as a geodesic, and a v nearer a prolongation
   than the axis is cut off, which makes the ends flat.  The prolongation goes straight on: the end a_1 is the only common neighbour of v and
   a_2, so no sideways turn of an l^1 geodesic counts.  Both methods are one pass over the distance rows of the axis *)

ArcheMeasurement[ graph_Graph, ArcheTube[ core_, profile_, Method -> method : "Balls" | "Sliced" ], "VertexDensity" ] /;
    method === "Balls" || VertexQ[ graph, core ] || ListQ @ core || GraphQ @ core && PathGraphQ @ core :=
  With[
    { n = VertexCount @ graph,
      walk = Which[
        VertexQ[ graph, core ], { core },
        ListQ @ core, core,
        GraphQ @ core && PathGraphQ @ core && AllTrue[ VertexList @ core, MatchQ[ { _Integer, _ } ] ] &&
          Sort[ First /@ VertexList @ core ] === Range @ VertexCount @ core,
          Last /@ SortBy[ VertexList @ core, First ],
        GraphQ @ core && PathGraphQ @ core, If[ AcyclicGraphQ @ core, #, Append[ #, First @ # ] ] & @ FindHamiltonianPath @ core,
        MatchQ[ core, _Association | _Graph ], Keys @ ArcheMeasurement[ graph, core, "VertexDensity" ],
        True, Keys @ ArcheMeasurement[ graph, core, "VertexDensity" ] ] },
    { cyclic = Length @ walk > 1 && First @ walk === Last @ walk },
    { axis = If[ cyclic, Most @ walk, walk ] },
    { m = Length @ axis, dm = Clip[ GraphDistanceMatrix @ graph, { 0, n + 1 } ] },
    { rows = dm[[ VertexIndex[ graph, # ] & /@ axis ]],
      bands = Replace[
        Which[
          MatchQ[ profile, _?NumericQ | Infinity | { _?NumericQ | Infinity, _?NumericQ | Infinity } ], ConstantArray[ profile, m ],
          ListQ @ profile, profile,
          True, profile /@ Range @ m ],
        r : Except[ _List ] :> { 0, r }, { 1 } ] },
    { ends = If[ method === "Balls" || cyclic || m < 2, { },
        Join[
          Select[ AdjacencyList[ graph, First @ axis ], v |->
            rows[[ All, VertexIndex[ graph, v ] ]] == Range @ m &&
              Intersection[ AdjacencyList[ graph, v ], AdjacencyList[ graph, axis[[ 2 ]] ] ] === { First @ axis } ],
          Select[ AdjacencyList[ graph, Last @ axis ], v |->
            Reverse @ rows[[ All, VertexIndex[ graph, v ] ]] == Range @ m &&
              Intersection[ AdjacencyList[ graph, v ], AdjacencyList[ graph, axis[[ -2 ]] ] ] === { Last @ axis } ] ] ] },
    { near = Min /@ Transpose @ Join[ rows, dm[[ VertexIndex[ graph, # ] & /@ ends ]] ] },
    If[ m == 0, <| |>,
      AssociationThread[
        Sort @ Pick[ VertexList @ graph,
          If[ method === "Balls",
            Sign[ Total @ MapThread[ { row, band } |-> UnitStep[ Min[ Last @ band, n ] - row ], { rows, bands } ] ] *
              Times @@ MapThread[ { row, band } |-> UnitStep[ row - First @ band ], { rows, bands } ],
            Sign @ Total @ MapThread[
              { row, band } |-> ( 1 - Unitize[ row - near ] ) UnitStep[ row - First @ band ] UnitStep[ Min[ Last @ band, n ] - row ],
              { rows, bands } ] ],
          1 ],
        1 ] ] ]

ArcheMeasurement[ graph_Graph, tube : ArcheTube[ _, _ ] | ArcheTube[ _, _, Method -> ( "Balls" | "Sliced" ) ], "EdgeDensity" ] :=
  AssociationThread[ EdgeList @ Subgraph[ graph, Keys @ ArcheMeasurement[ graph, tube, "VertexDensity" ] ], 1 ]

ArcheMeasurement[ _Graph, ArcheTube[ _, _, ___Rule ], "Cardinality" ] :=
  1

ArcheMeasurement[ _Graph, ArcheTube[ _, _, ___Rule ], "Faithful" ] :=
  True

ArcheMeasurement[ graph_Graph, tube : ArcheTube[ _, _ ] | ArcheTube[ _, _, Method -> ( "Balls" | "Sliced" ) ], All ] :=
  ArcheMeasurement[ graph, tube,
    { "Faithful", "Cardinality", "VertexDensity", "EdgeDensity", "Subgraph",
      "CountingMeasure", "RiemannianMeasure" } ]

ArcheMemberQ[ graph_Graph, tube : ArcheTube[ _, _ ] | ArcheTube[ _, _, Method -> ( "Balls" | "Sliced" ) ], vs_List ] :=
  Union @ vs === Keys @ ArcheMeasurement[ graph, tube, "VertexDensity" ]

(* the named solids are sliced profiles of the tube, flat at the ends: the cylinder a constant radius or band, the cone the radius
   slope (i - 1) with its apex at the first axis vertex, the solid of revolution any profile *)

ArcheMeasurement[ graph_Graph, ( head : ArcheCylinder | ArcheCone | ArcheSolidOfRevolution )[ axis_, profile_, opts___Rule ], prop_ ] :=
  ArcheMeasurement[ graph,
    ArcheTube[ axis, If[ head === ArcheCone, i |-> profile ( i - 1 ), profile ], Method -> Lookup[ { opts }, Method, "Sliced" ] ],
    prop ]

ArcheMemberQ[ graph_Graph, ( head : ArcheCylinder | ArcheCone | ArcheSolidOfRevolution )[ axis_, profile_, opts___Rule ], vs_List ] :=
  ArcheMemberQ[ graph,
    ArcheTube[ axis, If[ head === ArcheCone, i |-> profile ( i - 1 ), profile ], Method -> Lookup[ { opts }, Method, "Sliced" ] ],
    vs ]
