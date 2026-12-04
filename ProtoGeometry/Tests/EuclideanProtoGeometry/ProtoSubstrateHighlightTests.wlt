geodesicGraph      = ProtoGeometry`PackageScope`geodesicGraph;
geodesicCycleGraph = ProtoGeometry`PackageScope`geodesicCycleGraph;
walkGraph          = walk |-> PathGraph[ MapIndexed[ { First @ #2, #1 } &, walk ], DirectedEdges -> True ];
protoInk           = ProtoGeometry`PackageScope`protoInk;
strikeOutPalette   = ProtoGeometry`PackageScope`$ProtoStrikeOutPalette;
dotScales          = opts |-> Catenate @ Cases[ VertexShapeFunction /. opts,
  ( _ -> f_Function ) :> Cases[ f[ { 0, 0 }, None, { 1, 1 } ], Disk[ _, { r_, _ } ] :> r, Infinity ], Infinity ];
shapesAt           = opts |-> Association @ Cases[ VertexShapeFunction /. opts,
  ( v_ -> f_Function ) :> v -> Sort @ Cases[ f[ { 0, 0 }, None, { 1, 1 } ], ( h : Disk | Circle | Point )[ ___ ] :> h, Infinity ], { 1 } ];
ringScales         = opts |-> Catenate @ Cases[ VertexShapeFunction /. opts,
  ( _ -> f_Function ) :> Cases[ f[ { 0, 0 }, None, { 1, 1 } ], Circle[ _, { r_, _ } ] :> r, Infinity ], Infinity ];
headsOf            = drawing |-> Cases[ Epilog /. Options[ drawing, Epilog ],
  { c_, AbsoluteThickness[ t_ ], CapForm[ "Round" ], JoinForm[ "Round" ], b_BezierCurve } :> { c, t, b }, Infinity ];

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    Head @ ProtoSubstrateHighlight[ g, { RandomProtoSegment[ g, 1, 16, All ] } ]
  ],
  Graph,
  TestID -> "ProtoSubstrateHighlight-single-multiobject"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    Head @ ProtoSubstrateHighlight[ g,
      { RandomProtoInfiniteLine[ g, 1, 9, All ] -> RGBColor[ 0.8, 0.2, 0.2 ] } ]
  ],
  Graph,
  TestID -> "ProtoSubstrateHighlight-explicit-color-rule"
]

VerificationTest[
  With[ { g = CycleGraph[ 8 ], vs = VertexList[ CycleGraph[ 8 ] ] },
    Head @ ProtoSubstrateHighlight[ g, { { Append[ vs, First @ vs ] } } ]
  ],
  Graph,
  TestID -> "ProtoSubstrateHighlight-self-closing-cycle"
]

VerificationTest[
  Head @ ProtoSubstrateHighlight[ PathGraph[ Range[ 5 ] ], { } ],
  Graph,
  TestID -> "ProtoSubstrateHighlight-empty-input-still-graph"
]

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    Head @ ProtoSubstrateHighlight[ g, { RandomProtoPoint[ g, 5 ] } ]
  ],
  Graph,
  TestID -> "ProtoSubstrateHighlight-vertex-singletons"
]

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    Head @ ProtoSubstrateHighlight[ g,
      { RandomProtoSegment[ g, 1, 16, All ] -> Blue,
        { 1, 16 }                                   -> Red } ]
  ],
  Graph,
  TestID -> "ProtoSubstrateHighlight-multiple-objects"
]

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    Head @ ProtoSubstrateHighlight[ g,
      { RandomProtoSegment[ g, 1, 16, All ] -> Blue,
        RandomProtoCircle[ g, ProtoCircle[ 1, 2 ], All ] -> Green } ]
  ],
  Graph,
  TestID -> "ProtoSubstrateHighlight-mixed-segment-and-circle"
]

(* a multiset of vertices: each key treated as a single vertex (no edges).
   On a list-named-vertex graph, this is the case where the shape reader has to
   separate "single list-vertex" from "multiset of vertices". *)
VerificationTest[
  With[ { g = MeshConnectivityGraph @ DiscretizeRegion[
        Rectangle[], MaxCellMeasure -> 0.1 ] },
    With[ {
        pts  = Take[ VertexList @ g, 2 ],
        opts = Options @
          ProtoSubstrateHighlight[ g, { ProtoMeasurement[ g, Take[ VertexList @ g, 2 ], "VertexDensity" ] -> Red } ] },
      Length @ Flatten @ Cases[ opts,
        HoldPattern[ VertexShapeFunction -> rules_ ] :>
          Cases[ rules, ( v_ -> _ ) /; MemberQ[ pts, v ] ], Infinity ] > 0 &&
      Length @ Cases[ GraphHighlightStyle /. opts, _UndirectedEdge -> _, Infinity ] == 0
    ]
  ],
  True,
  TestID -> "ProtoSubstrateHighlight-multiset-vertices-only"
]

(* a family of sets: edges are the induced subgraph's.
   On a 4x4 grid, the level set at radius {1, 2} from vertex 1 has four
   induced subgraph edges; verify they are highlighted. *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    With[ { styles = EdgeStyle /. Options @ ProtoSubstrateHighlight[ g,
          { { Keys @ ProtoMeasurement[ g, ProtoShell[ 1, { 1, 2 } ], "VertexDensity" ] } -> Green } ] },
      Length @ Cases[ styles, _UndirectedEdge -> _, Infinity ] > 0
    ]
  ],
  True,
  TestID -> "ProtoSubstrateHighlight-set-family-induced-edges"
]

(* a cycle graph: edges are its consecutive pairs, the wrap-around included.
   On the 4-cycle
   { 1, 2, 6, 5 } in GridGraph[{4, 4}], expect 4 highlighted edges:
   {1,2}, {2,6}, {6,5}, {5,1}. *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ], cyc = { 1, 2, 6, 5 } },
    With[ { styles = EdgeStyle /. Options @
          ProtoSubstrateHighlight[ g, { geodesicCycleGraph @ cyc -> Blue } ] },
      Length @ Cases[ styles, _UndirectedEdge -> _, Infinity ] == 4
    ]
  ],
  True,
  TestID -> "ProtoSubstrateHighlight-cycle-graph-closure"
]

(* geodesicCycleGraph is idempotent on pre-closed input: passing
   { 1, 2, 6, 5, 1 } produces the same edge set as { 1, 2, 6, 5 }. *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ], open = { 1, 2, 6, 5 }, closed = { 1, 2, 6, 5, 1 } },
    With[ {
        sOpen   = EdgeStyle /. Options @ ProtoSubstrateHighlight[ g, { geodesicCycleGraph @ open   -> Blue } ],
        sClosed = EdgeStyle /. Options @ ProtoSubstrateHighlight[ g, { geodesicCycleGraph @ closed -> Blue } ] },
      Sort @ Cases[ sOpen,   ( e_UndirectedEdge -> _ ) :> e, Infinity ] ===
      Sort @ Cases[ sClosed, ( e_UndirectedEdge -> _ ) :> e, Infinity ] &&
      Length @ Cases[ sOpen, _UndirectedEdge -> _, Infinity ] == 4
    ]
  ],
  True,
  TestID -> "ProtoSubstrateHighlight-cycle-graph-idempotent-on-closed-input"
]

(* a path graph: sequential-edge semantics.  Verify
   that for a path of length 4 the highlighted edges are exactly the 3
   sequential pairs. *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ], path = { 1, 2, 3, 4 } },
    With[ { styles = EdgeStyle /. Options @
          ProtoSubstrateHighlight[ g, { geodesicGraph @ path -> Blue } ] },
      Length @ Cases[ styles, _UndirectedEdge -> _, Infinity ] == 3
    ]
  ],
  True,
  TestID -> "ProtoSubstrateHighlight-path-graph-sequential-edges"
]

(* Per-object style override via Rule -> Directive[...]: an explicit
   AbsolutePointSize is rerouted to a top-level VertexShapeFunction (it is a
   no-op inside a Style[] highlight spec), so it must reach the produced
   options. *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    ! FreeQ[
      Options @ ProtoSubstrateHighlight[ g,
        { <| 1 -> 1, 6 -> 1, 11 -> 1 |> -> Directive[ Blue, AbsolutePointSize[ 25 ] ] } ],
      AbsolutePointSize[ 25 ] ]
  ],
  True,
  TestID -> "ProtoSubstrateHighlight-rule-directive-pointsize-override"
]

(* Per-object style override via Style[obj, dirs__]: equivalent to the
   Rule -> Directive[...] form. *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    ! FreeQ[
      Options @ ProtoSubstrateHighlight[ g,
        { Style[ <| 1 -> 1, 6 -> 1 |>, Green, AbsolutePointSize[ 30 ] ] } ],
      AbsolutePointSize[ 30 ] ]
  ],
  True,
  TestID -> "ProtoSubstrateHighlight-style-wrapper-pointsize-override"
]

(* Edge-level override: AbsoluteThickness on ProtoSegment must reach the
   produced EdgeStyle directive. *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    With[ { styles = EdgeStyle /. Options @ ProtoSubstrateHighlight[ g,
          { geodesicGraph @ { 1, 2, 3, 4 } -> Directive[ Orange, AbsoluteThickness[ 8 ] ] } ] },
      ! FreeQ[ styles, AbsoluteThickness[ 8 ] ]
    ]
  ],
  True,
  TestID -> "ProtoSubstrateHighlight-rule-directive-thickness-override"
]

(* An explicit Opacity directive overrides the on-by-default "OpacityRange"
   count-diffusion: only the user's opacity is emitted on each edge, so no
   gradient-induced opacity values appear alongside it. *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    With[ { styles = GraphHighlightStyle /. Options @ ProtoSubstrateHighlight[ g,
          { geodesicGraph @ { 1, 2, 3, 4 } -> Directive[ Orange, Opacity[ 0.3 ] ] } ] },
      ! FreeQ[ styles, Opacity[ 0.3 ] ] &&
      Cases[ styles, Opacity[ x_ ] /; x =!= 0.3, Infinity ] === { }
    ]
  ],
  True,
  TestID -> "ProtoSubstrateHighlight-explicit-opacity-overrides-opacityrange"
]

(* Regression test for the Flatten level bug: edges must actually be
   highlighted on a graph whose vertices are 2-lists.  Pre-fix, the bare
   Flatten call inside ProtoSubstrateHighlight collapsed list-named vertices
   to scalars and HighlightGraph silently received malformed edges, so
   GraphHighlightStyle ended up empty of EdgeStyle entries. *)
VerificationTest[
  With[ {
      g = MeshConnectivityGraph @ DiscretizeRegion[
        Rectangle[], MaxCellMeasure -> 0.1 ] },
    With[ {
        vs  = VertexList @ g,
        seg = RandomProtoSegment[ g,
          First @ VertexList @ g, Last @ VertexList @ g, All ] },
      MatchQ[ First @ vs, { _, _ } ] &&
      Length @ Cases[
        EdgeStyle /. Options @ ProtoSubstrateHighlight[ g, { seg -> Red } ],
        ( UndirectedEdge[ { _, _ }, { _, _ } ] -> _ ), Infinity ] > 0
    ]
  ],
  True,
  TestID -> "ProtoSubstrateHighlight-list-vertex-edges-actually-highlighted"
]

(* Structured per-object spec: a flat option list is auto-sorted into the
   vertex / edge / diffusion channels.  EdgeStyle and VertexSize must reach
   the produced top-level Graph options (not just the Style[] highlight
   specs), and "ThicknessRange" must scale the per-edge thickness there. *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    With[ {
        opts = Options @ ProtoSubstrateHighlight[ g, {
          geodesicGraph @ { 1, 2, 3, 4, 5 } -> {
            VertexStyle      -> Red,
            VertexSize       -> Large,
            EdgeStyle        -> Directive[ Blue, AbsoluteThickness[ 7 ] ],
            "ThicknessRange" -> { 1, 9 } } } ] },
      ! FreeQ[ Cases[ opts, HoldPattern[ EdgeStyle -> e_ ] :> e, Infinity ], AbsoluteThickness[ 7 ] ] &&
      Cases[ opts, HoldPattern[ VertexSize -> _ ], Infinity ] =!= { }
    ]
  ],
  True,
  TestID -> "ProtoSubstrateHighlight-structured-spec-toplevel-routing"
]

(* "PointSizeRange" opt-in reroutes vertex sizing to top-level
   VertexShapeFunction rules (HighlightGraph ignores AbsolutePointSize in
   Style[] highlight specs). *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    Cases[
      Options @ ProtoSubstrateHighlight[ g,
        { geodesicGraph @ { 1, 2, 3, 4, 5 } -> { "PointSizeRange" -> { 8, 20 } } } ],
      HoldPattern[ VertexShapeFunction -> _ ], Infinity ] =!= { }
  ],
  True,
  TestID -> "ProtoSubstrateHighlight-pointsizerange-reroutes-to-vsf"
]

(* VertexSize is a plain graph-coordinate passthrough for every value: a
   numeric per-entry VertexSize stays on the top-level VertexSize channel (no
   AbsolutePointSize reroute), exactly like a symbolic one. *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    With[ { opts = Options @ ProtoSubstrateHighlight[ g,
          { 13 -> { VertexStyle -> Blue, VertexSize -> 12 } } ] },
      Cases[ opts, HoldPattern[ VertexSize -> _ ], Infinity ] =!= { } &&
      FreeQ[ opts, AbsolutePointSize ]
    ]
  ],
  True,
  TestID -> "ProtoSubstrateHighlight-numeric-vertexsize-stays-graphcoord"
]

(* AbsolutePointSize[n] is the explicit constant-on-screen-size path: it
   reroutes to a top-level VertexShapeFunction (HighlightGraph drops point
   sizing inside Style[] specs) and suppresses the "PointSizeRange" diffusion. *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    With[ { opts = Options @ ProtoSubstrateHighlight[ g,
          { 13 -> { Blue, AbsolutePointSize[ 12 ],
            "PointSizeRange" -> { 4, 30 } } } ] },
      Cases[ opts, HoldPattern[ VertexShapeFunction -> _ ], Infinity ] =!= { } &&
      ! FreeQ[ opts, AbsolutePointSize[ 12 ] ] &&
      FreeQ[ opts, AbsolutePointSize[ 4 ] | AbsolutePointSize[ 30 ] ]
    ]
  ],
  True,
  TestID -> "ProtoSubstrateHighlight-abspointsize-overrides-pointsizerange"
]

(* Scalar "ThicknessRange" is the base, the thickness at the lightest mass.  On CycleGraph[4] the two geodesics
   1-2-3 and 1-4-3 use every edge once, so every edge is at the base. *)
VerificationTest[
  With[ { g = CycleGraph[ 4 ] },
    Union @ Cases[ EdgeStyle /. Options @ ProtoSubstrateHighlight[ g,
      { RandomProtoSegment[ g, 1, 3, All ] }, "ThicknessRange" -> 8 ], AbsoluteThickness[ t_ ] :> t, Infinity ] ],
  { 8 },
  TestID -> "ProtoSubstrateHighlight-scalar-thickness-is-the-base"
]

(* A crisp single-realisation object carries the full base measure. *)
VerificationTest[
  With[ { g = PathGraph[ Range[ 4 ] ] },
    ! FreeQ[
      Options @ ProtoSubstrateHighlight[ g,
        { geodesicGraph @ { 1, 2, 3, 4 } }, "ThicknessRange" -> 8 ],
      AbsoluteThickness[ 8 ] ]
  ],
  True,
  TestID -> "ProtoSubstrateHighlight-scalar-thickness-crisp-full-measure"
]

(* Default point sizing: a fuzzy ProtoPoint distributes the base point measure
   over its candidate vertices (two candidates -> half each), a crisp one gets
   the whole measure.  Stated as the ratio, so the palette may retune the base. *)
VerificationTest[
  With[ { g = GridGraph[ { 7, 7 } ] },
    { (* a UNIFORM effective point (here a ball) is uniformly bright: its diffuseness
         is its extent, not a per-vertex fade *)
      Union @ dotScales @ Options @ ProtoSubstrateHighlight[ g, { ProtoMeasurement[ g, Keys @ ProtoMeasurement[ g, ProtoBall[25, 2], "VertexDensity" ], "VertexDensity" ] } ],
      (* a NON-uniform effective point draws its lightest vertex at the substrate's size and its heaviest at the top *)
      MinMax @ dotScales @ Options @ ProtoSubstrateHighlight[ g, { ProtoMeasurement[ g, ProtoSegment[ 1, 49 ], "Midpoint" ] } ] } ],
  { { 1 }, { 1, 3 } },
  TestID -> "ProtoSubstrateHighlight-density-relative-mass"
]

(* A highlighted walk is drawn as ONE joined stroke through its vertices, not as a
   chain of separately butt-capped edges: a bend must not bite a wedge of background
   out of the ribbon. *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    Cases[ Options @ ProtoSubstrateHighlight[ g, { walkGraph /@ { { 1, 2, 6, 10, 11 } } } ],
      Line[ q_ ] :> q, Infinity ] === { GraphEmbedding[ g ][[ { 1, 2, 6, 10, 11 } ]] }
  ],
  True,
  TestID -> "ProtoSubstrateHighlight-walk-is-one-stroke"
]

(* A walk that repeats an edge still paints every step: an edge whose shape function
   draws nothing has to lie on one of the joined strokes. *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    { opts = Options @ ProtoSubstrateHighlight[ g, { walkGraph /@ { { 1, 2, 6, 2, 3, 7 } } } ],
      xy   = AssociationThread[ VertexList[ g ] -> GraphEmbedding[ g ] ] },
    { stroked = Union @ Catenate[ Sort /@ Partition[ #, 2, 1 ] & /@ Cases[ opts, Line[ q_ ] :> q, Infinity ] ],
      blank   = Cases[ opts, ( e_UndirectedEdge -> f_Function ) /; FreeQ[ f, _Line ] :> Sort[ xy /@ List @@ e ], Infinity ] },
    blank =!= { } && SubsetQ[ stroked, blank ]
  ],
  True,
  TestID -> "ProtoSubstrateHighlight-repeated-edge-walk-keeps-every-step"
]

(* The Automatic point-size default is on for everything that is not a line: a set
   highlight emits a VertexShapeFunction, one dot per vertex. *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    Cases[
      Options @ ProtoSubstrateHighlight[ g,
        { { Keys @ ProtoMeasurement[ g, ProtoShell[ 1, { 1, 2 } ], "VertexDensity" ] } } ],
      HoldPattern[ VertexShapeFunction -> _ ], Infinity ] =!= { }
  ],
  True,
  TestID -> "ProtoSubstrateHighlight-automatic-pointsize-on-for-sets"
]

(* A symbolic per-entry VertexSize (Large / Tiny / Scaled[..]) stays on the
   graph-coordinate HighlightGraph VertexSize channel. *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    Cases[
      Options @ ProtoSubstrateHighlight[ g,
        { 13 -> { VertexSize -> Large } } ],
      HoldPattern[ VertexSize -> _ ], Infinity ] =!= { }
  ],
  True,
  TestID -> "ProtoSubstrateHighlight-symbolic-vertexsize-stays-graphcoord"
]


(* ===== point-layer highlight objects ===== *)

(* a vertex List that is no induced path is a set: dots at the substrate's own size, and its induced edges faint, at
   the bottom of the opacity range and at the base thickness.  On the 4x4 grid the ball of radius 1 about 6 is
   { 2, 5, 6, 7, 10 }, whose induced subgraph is the four spokes. *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    With[ { opts = Options @ ProtoSubstrateHighlight[ g, { { Keys @ ProtoMeasurement[ g, ProtoBall[6, 1], "VertexDensity" ] } -> Red } ] },
      { Length @ Cases[ EdgeStyle /. opts, _UndirectedEdge -> _, Infinity ],
        Union @ Cases[ EdgeStyle /. opts, ( _UndirectedEdge -> d_ ) :> Cases[ d, _AbsoluteThickness | _Opacity ], Infinity ],
        dotScales @ opts } ] ],
  { 4, { { Opacity[ 0.4 ], AbsoluteThickness[ 1. ] } }, { 1, 1, 1, 1, 1 } },
  TestID -> "ProtoSubstrateHighlight-vertex-list-is-dots-with-faint-edges"
]

(* and its DENSITY is the point family: dots, no edges.  ProtoMeasurement is the one
   coercion, so promoting a set to points needs no new option. *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    With[ { opts = Options @ ProtoSubstrateHighlight[ g, { ProtoMeasurement[ g, { 3, 9 }, "VertexDensity" ] -> Red } ] },
      { Length @ Cases[ EdgeStyle /. opts, _UndirectedEdge -> _, Infinity ],
        dotScales @ opts } ] ],
  { 0, { 1, 1 } },
  TestID -> "ProtoSubstrateHighlight-density-is-a-point-family"
]

(* A CHAIN of open walks is a polyline, read off the shape: consecutive legs share
   their endpoint.  It draws as ONE joined stroke through the concatenated sequence,
   with the knots as points on top so the subdivision is visible.  Four legs over
   Range[11] give five knots. *)
VerificationTest[
  With[ { g = PathGraph @ Range[ 11 ] },
    With[ { legs = FindProtoPolylineSubdivision[ g, Range[ 11 ], "MaxLength" -> 3 ] },
      { Length @ legs,
        Cases[ Options @ ProtoSubstrateHighlight[ g, { legs } ], Line[ q_ ] :> q, Infinity ] ===
          { GraphEmbedding[ g ] },
        dotScales @ Options @ ProtoSubstrateHighlight[ g, { legs } ] } ] ],
  { 4, True, { 1, 1, 1, 1, 1 } },
  TestID -> "ProtoSubstrateHighlight-polyline-is-one-stroke-with-knots"
]

(* a CLOSED chain is a polygon: its corner set drops the repeated closing knot,
   so a triangle draws three corner dots, not four *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    With[ { sides = geodesicGraph /@ { RandomProtoSegment[ g, 1, 4 ], RandomProtoSegment[ g, 4, 13 ], RandomProtoSegment[ g, 13, 1 ] } },
      Length @ dotScales @ Options @ ProtoSubstrateHighlight[ g, { sides } ] ] ],
  3,
  TestID -> "ProtoSubstrateHighlight-polygon-corners-drop-the-closure"
]

(* the knots are painted right after their own chain, in the chain's colour: one chain, knot 4 *)
VerificationTest[
  With[ { g = PathGraph @ Range[ 11 ] },
    With[ { opts = Options @ ProtoSubstrateHighlight[ g, { FindProtoPolylineSubdivision[ g, Range[ 11 ], "MaxLength" -> 3 ] } ] },
      First @ Cases[ VertexShapeFunction /. opts, ( 4 -> f_ ) :> First @ Cases[ f, _RGBColor, Infinity ] ] ] ],
  First @ strikeOutPalette,
  TestID -> "ProtoSubstrateHighlight-knots-take-their-object-colour"
]

(* a bundle of geodesics between the same two points does NOT chain -- every leg
   runs p -> q -- so it inks as a walk bundle and gets no knots *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    Cases[ Options @ ProtoSubstrateHighlight[ g, { RandomProtoSegment[ g, 1, 16, UpTo[ 3 ] ] } ],
      AbsolutePointSize[ s_ ] :> s, Infinity ] ],
  { },
  TestID -> "ProtoSubstrateHighlight-same-endpoint-bundle-is-not-a-polyline"
]

(* no weight exceeds 1, whatever the shape: a fraction above 1 would lerp the
   opacity past opaque.  The degenerate triangle 1 -> 5 -> 25 on the 5x5 grid
   retraces its third side, so its vertices carry mass 2. *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    With[ { objects = { geodesicGraph /@ { RandomProtoSegment[ g, 1, 5 ], RandomProtoSegment[ g, 5, 25 ],
                Reverse @ Join[ RandomProtoSegment[ g, 1, 5 ], Rest @ RandomProtoSegment[ g, 5, 25 ] ] },
              ProtoSegment[ 1, 5, 25, 1 ],
              RandomProtoSegment[ g, 1, 25, All ],
              { Keys @ ProtoMeasurement[ g, ProtoShell[ 13, 2 ], "VertexDensity" ] },
              Keys @ ProtoMeasurement[ g, ProtoBall[13, 2], "VertexDensity" ] } },
      Union @ Cases[ Options @ ProtoSubstrateHighlight[ g, objects ],
        Opacity[ x_ ] :> x <= 1, Infinity ] ] ],
  { True },
  TestID -> "ProtoSubstrateHighlight-no-weight-exceeds-one"
]

(* a bare vertex is a legal highlight object *)
VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    dotScales @ Options @ ProtoSubstrateHighlight[ g, { 7 -> Red } ] ],
  { 1 },
  TestID -> "ProtoSubstrateHighlight-bare-vertex"
]

(* a dot at density 1 is the substrate's own vertex, coloured, on every graph *)
VerificationTest[
  DeleteDuplicates[ ( graph |-> dotScales @ Options @ ProtoSubstrateHighlight[ graph, { First @ VertexList @ graph } ] ) /@
    { PathGraph @ Range @ 5, GridGraph[ { 6, 6 } ], PetersenGraph[ ] } ],
  { { 1 } },
  TestID -> "ProtoSubstrateHighlight-dot-at-density-one-is-the-substrate-vertex"
]

VerificationTest[
  { ProtoGeometry`PackageScope`$ProtoPointSizes, ProtoGeometry`PackageScope`$ProtoAccentPointSize },
  { <| Small -> 4, Medium -> 7, Large -> 10 |>, 12 },
  TestID -> "ProtoPointSizes-closed-table"
]

(* the head is asked for by a directive and drawn as an Epilog, over the dots: none without the directive, one open head
   per walk with Arrowheads[Automatic], no polygon anywhere *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] }, With[ { seg = geodesicGraph @ RandomProtoSegment[ g, 1, 25 ] },
    { FreeQ[ Options @ ProtoSubstrateHighlight[ g, { seg } ], Epilog | _Polygon ],
      Length @ headsOf @ ProtoSubstrateHighlight[ g, { seg -> Arrowheads[ Automatic ] } ],
      FreeQ[ Options @ ProtoSubstrateHighlight[ g, { seg -> Arrowheads[ Automatic ] } ], _Polygon ] } ] ],
  { True, 1, True },
  TestID -> "ProtoSubstrateHighlight-Arrowheads-off-by-default-drawn-by-the-directive"
]

(* directives only: ProtoSubstrateHighlight has no "Arrowheads" option, so neither has a symbol that takes its options *)
VerificationTest[
  MemberQ[ Keys @ Options @ #, "Arrowheads" ] & /@ { ProtoSubstrateHighlight, ProtoScenePlot, ProtoFiberedGraphHighlight },
  { False, False, False },
  TestID -> "ProtoSubstrateHighlight-Arrowheads-no-option"
]

(* the head is as broad as the stroke, thickness t, and its barbs are 14 + 2 t printer points long, behind the tip *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    ( t |-> With[ { head = First @ headsOf @ ProtoSubstrateHighlight[ g, { ProtoWalk[ { 1, 2, 3 } ] -> Arrowheads[ Automatic ] }, "ThicknessRange" -> t ] },
      { head[[ 2 ]], - Min @ Cases[ head[[ 3 ]], Offset[ d_, _ ] :> Last @ d, Infinity ] } ] ) /@ { Automatic, 2, 9 } ],
  { { 1, 16 }, { 2, 18 }, { 9, 32 } },
  SameTest -> Equal,
  TestID -> "ProtoSubstrateHighlight-Arrowheads-scaled-to-the-stroke"
]

(* the head is in a darker shade of the walk's own colour *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    ( c |-> First @ First @ headsOf @ ProtoSubstrateHighlight[ g, { ProtoWalk[ { 1, 2, 3 } ] -> { c, Arrowheads[ Automatic ] } } ] ) /@
      { StandardYellow, strikeOutPalette[[ 2 ]] } ],
  Darker /@ { StandardYellow, strikeOutPalette[[ 2 ]] },
  TestID -> "ProtoSubstrateHighlight-Arrowheads-in-the-walks-colour"
]

(* each head is one stroke of its barbs, no contour: Darker of the walk's colour, so the head reads where it lies on its
   own walk, exactly as broad as the walk's edge, with no minimum breadth *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    ( t |-> With[ { drawing = ProtoSubstrateHighlight[ g, { ProtoWalk[ { 1, 2, 3 } ] -> { StandardBlue, Arrowheads[ Automatic ] } }, "ThicknessRange" -> t ] },
      { Count[ Epilog /. Options[ drawing, Epilog ], _BezierCurve, Infinity ],
        FreeQ[ Epilog /. Options[ drawing, Epilog ], Black ],
        First @ First @ headsOf @ drawing,
        First[ headsOf @ drawing ][[ 2 ]],
        Union @ Cases[ EdgeStyle /. Options[ drawing, EdgeStyle ], ( UndirectedEdge[ 2, 3 ] -> d_ ) :> First @ Cases[ d, AbsoluteThickness[ w_ ] :> w, Infinity ], Infinity ] } ] ) /@ { Automatic, 0.5, 3 } ],
  { { 1, True, Darker[ StandardBlue ], 1, { 1 } }, { 1, True, Darker[ StandardBlue ], 0.5, { 0.5 } }, { 1, True, Darker[ StandardBlue ], 3, { 3 } } },
  SameTest -> Equal,
  TestID -> "ProtoSubstrateHighlight-Arrowheads-one-darker-stroke-at-the-edges-breadth"
]

(* the tip is the last vertex; the walk turns by a right angle before it, so the head points along the last edge:
   the barbs are symmetric about the direction from the second-last vertex to the tip *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    With[ { head = First @ headsOf @ ProtoSubstrateHighlight[ g, { ProtoWalk[ { 1, 2, 3, 8 } ] -> Arrowheads[ Automatic ] } ],
            c    = AssociationThread[ VertexList @ g -> GraphEmbedding @ g ] },
      { head[[ 3, 1, 3 ]] == c[ 8 ],
        Norm[ Normalize @ Total @ Cases[ head[[ 3 ]], Offset[ d_, _ ] :> d, Infinity ][[ { 1, -1 } ]] + Normalize[ c[ 8 ] - c[ 3 ] ] ] < 10^-9 } ] ],
  { True, True },
  TestID -> "ProtoSubstrateHighlight-Arrowheads-along-the-walk"
]

(* a one-step walk is drawn with its head, so a 1-cochain edge shows its orientation: one head, its tip at v *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    With[ { heads = headsOf @ ProtoSubstrateHighlight[ g, { ProtoWalk[ { 1, 2 } ] -> Arrowheads[ Automatic ] } ] },
      { Length @ heads, heads[[ 1, 3, 1, 3 ]] } ] ],
  { 1, { 1., 2. } },
  TestID -> "ProtoSubstrateHighlight-Arrowheads-one-step-walk"
]

(* an object carries its own head: obj -> Arrowheads[Automatic] arms that object alone, a Directive every object after
   it, and an object's own Arrowheads[{}] disarms it, as it draws no head on Arrow.  One open head per armed path object,
   for Arrowheads[Automatic] and for a sized spec alike. *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    With[ { a = geodesicGraph @ RandomProtoSegment[ g, 1, 5 ], b = geodesicGraph @ RandomProtoSegment[ g, 21, 25 ] },
      { Length @ headsOf @ ProtoSubstrateHighlight[ g, { a -> Arrowheads[ Automatic ], b } ],
        Length @ headsOf @ ProtoSubstrateHighlight[ g, { Style[ a, Arrowheads[ 0.09 ] ], b } ],
        Length @ headsOf @ ProtoSubstrateHighlight[ g, { Directive[ Arrowheads[ Automatic ] ], a, b } ],
        Length @ headsOf @ ProtoSubstrateHighlight[ g, { Directive[ Arrowheads[ Automatic ] ], a, b -> Arrowheads[ { } ] } ] } ] ],
  { 1, 1, 2, 1 },
  TestID -> "ProtoSubstrateHighlight-Arrowheads-per-object"
]

(* the directive arms the object and never reaches its stroke or dot directives *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    FreeQ[ Options[ ProtoSubstrateHighlight[ g, { ProtoWalk[ { 1, 2, 3 } ] -> { StandardBlue, Arrowheads[ Automatic ] } } ],
      { EdgeStyle, VertexShapeFunction } ], _Arrowheads ] ],
  True,
  TestID -> "ProtoSubstrateHighlight-Arrowheads-directive-not-in-the-stroke-style"
]

(* the head joins an Epilog the caller passes instead of replacing it *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    With[ { drawing = ProtoSubstrateHighlight[ g, { ProtoWalk[ { 1, 2, 3 } ] -> Arrowheads[ Automatic ] }, Epilog -> { Red, Disk[ ] } ] },
      { Length @ headsOf @ drawing, Count[ Epilog /. Options[ drawing, Epilog ], _Disk, Infinity ] } ] ],
  { 1, 1 },
  TestID -> "ProtoSubstrateHighlight-Arrowheads-keep-the-callers-Epilog"
]

(* an object's own spec overrides a Directive's for that object: its head is sized by the spec, with no head at the
   absolute size of Arrowheads[Automatic] *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    With[ { seg = geodesicGraph @ RandomProtoSegment[ g, 1, 5 ] },
      With[ { epilog = Epilog /. Options[ ProtoSubstrateHighlight[ g, { Directive[ Arrowheads[ Automatic ] ], seg -> Arrowheads[ 0.09 ] } ], Epilog ] },
        { Cases[ epilog, Arrowheads[ l_List ] :> l[[ All, 1 ]], Infinity ], Count[ epilog, _Offset, Infinity ] } ] ] ],
  { { { 0.09 } }, 0 },
  TestID -> "ProtoSubstrateHighlight-Arrowheads-object-overrides-directive"
]

(* the head is opaque on a substrate whose vertices are drawn translucent: an Epilog is outside the vertex style *)
VerificationTest[
  With[ { g = Graph[ GridGraph[ { 5, 5 } ], VertexStyle -> Directive[ GrayLevel[ 0.62 ], Opacity[ 0.45 ] ] ] },
    { Length @ headsOf @ ProtoSubstrateHighlight[ g, { ProtoWalk[ { 1, 2, 3 } ] -> Arrowheads[ Automatic ] } ],
      FreeQ[ Epilog /. Options[ ProtoSubstrateHighlight[ g, { ProtoWalk[ { 1, 2, 3 } ] -> Arrowheads[ Automatic ] } ], Epilog ], _Opacity ] } ],
  { 1, True },
  TestID -> "ProtoSubstrateHighlight-Arrowheads-opaque-on-a-styled-substrate"
]

(* a sized Arrowheads spec, in a style list, alone, in a Directive or in Style, draws the same open head through
   Wolfram's Arrow, its size handed to Arrowheads untouched: one head per walk, no filled polygon, no head on the stroke *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ], w = ProtoWalk[ { 1, 2, 3 } ] },
    ( drawing |-> With[ { opts = Options @ drawing },
        { Cases[ Epilog /. opts, Arrowheads[ l_List ] :> l[[ All, 1 ]], Infinity ], Length @ headsOf @ drawing,
          FreeQ[ opts, _Polygon ], FreeQ[ EdgeShapeFunction /. opts, _Arrowheads ] } ] ) /@ {
      ProtoSubstrateHighlight[ g, { w -> { StandardBlue, Arrowheads[ 0.05 ] } } ],
      ProtoSubstrateHighlight[ g, { w -> Arrowheads[ Small ] } ],
      ProtoSubstrateHighlight[ g, { Directive[ Arrowheads[ Large ] ], w } ],
      ProtoSubstrateHighlight[ g, { Style[ w, Arrowheads[ Medium ] ] } ] } ],
  { { { { 0.05 } }, 1, True, True }, { { { Small } }, 1, True, True }, { { { Large } }, 1, True, True }, { { { Medium } }, 1, True, True } },
  TestID -> "ProtoSubstrateHighlight-Arrowheads-spec-sizes-the-open-head"
]

(* the head rides on an Arrow whose shaft is invisible, Opacity[0]; the head graphic restores full opacity and is the
   same one stroke, Darker of the walk's colour at the walk's breadth *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    With[ { drawing = ProtoSubstrateHighlight[ g, { ProtoWalk[ { 1, 2, 3 } ] -> { StandardRed, Arrowheads[ Large ] } } ] },
      { Length @ Cases[ Epilog /. Options[ drawing, Epilog ],
          { Opacity[ 0 ], Arrowheads[ { { _, _, Graphics[ { Opacity[ 1 ], __ } ] } } ], _Arrow }, Infinity ],
        First[ headsOf @ drawing ][[ { 1, 2 } ]] } ] ],
  { 1, { Darker[ StandardRed ], 1 } },
  SameTest -> Equal,
  TestID -> "ProtoSubstrateHighlight-Arrowheads-spec-invisible-shaft"
]

(* the Arrow leaves out the vertex before the tip when the last two edges run straight on, and keeps it at a corner,
   so its head points as the absolute head does *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    With[ { c = AssociationThread[ VertexList @ g -> GraphEmbedding @ g ] },
      ( { walk, shaft } |-> Cases[ Epilog /. Options[ ProtoSubstrateHighlight[ g, { ProtoWalk[ walk ] -> Arrowheads[ Small ] } ], Epilog ],
        Arrow[ points_ ] :> points == Lookup[ c, shaft ], Infinity ] ) @@@ { { { 1, 2, 3, 4 }, { 1, 2, 4 } }, { { 1, 2, 3, 8 }, { 1, 2, 3, 8 } } } ] ],
  { { True }, { True } },
  TestID -> "ProtoSubstrateHighlight-Arrowheads-spec-along-the-walk"
]

(* a list of specs places one head per spec as Arrow does: plain sizes evenly from tail to tip, a negative one reversed,
   {s, pos} at pos *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ], w = ProtoWalk[ { 1, 2, 3 } ] },
    ( spec |-> With[ { drawing = ProtoSubstrateHighlight[ g, { w -> spec } ] },
        { Length @ headsOf @ drawing, Cases[ Epilog /. Options[ drawing, Epilog ], Arrowheads[ l_List ] :> l[[ All, { 1, 2 } ]], Infinity ] } ] ) /@
      { Arrowheads[ { -0.05, 0.05 } ], Arrowheads[ { { 0.05, 0.5 } } ], Arrowheads[ { 0.05, { Small, 0.3 }, 0.05 } ] } ],
  { { 2, { { { -0.05, Automatic }, { 0.05, Automatic } } } },
    { 1, { { { 0.05, 0.5 } } } },
    { 3, { { { 0.05, Automatic }, { Small, 0.3 }, { 0.05, Automatic } } } } },
  TestID -> "ProtoSubstrateHighlight-Arrowheads-list-of-specs"
]

(* a spec carrying its own head graphic is Wolfram's, drawn as given: Arrow on the walk's last stroke, no open head *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ], spec = Arrowheads[ { { 0.1, 1, Graphics[ Disk[ ] ] } } ] },
    With[ { opts = Options @ ProtoSubstrateHighlight[ g, { ProtoWalk[ { 1, 2, 3 } ] -> spec } ] },
      { DeleteDuplicates @ Cases[ EdgeShapeFunction /. opts, _Arrowheads, Infinity ] === { spec }, FreeQ[ opts, Epilog ] } ] ],
  { True, True },
  TestID -> "ProtoSubstrateHighlight-Arrowheads-own-graphic-drawn-as-given"
]

(* drawn, the head's size means what it means to Arrow: Small is smaller than Large, both absolute, while a number is a
   fraction of the width, so its head doubles with the ImageSize; read off the pixels the head changes against the same
   drawing without it *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    { pixels = { style, size } |-> ImageData[ Rasterize[
        ProtoSubstrateHighlight[ g, { ProtoWalk[ { 7, 8, 9 } ] -> style }, ImageSize -> size ],
        "Image", Background -> White, ImageResolution -> 72 ], "Byte" ] },
    { ink = { spec, size } |-> Count[ Map[ Max, Abs[ pixels[ { StandardBlue, spec }, size ] - pixels[ StandardBlue, size ] ], { 2 } ], d_ /; d > 40, { 2 } ] },
    { 0 < ink[ Arrowheads[ Small ], 300 ] < ink[ Arrowheads[ Large ], 300 ],
      ink[ Arrowheads[ Large ], 600 ] < 1.25 ink[ Arrowheads[ Large ], 300 ],
      ink[ Arrowheads[ 0.1 ], 600 ] > 1.6 ink[ Arrowheads[ 0.1 ], 300 ] } ],
  { True, True, True },
  TestID -> "ProtoSubstrateHighlight-Arrowheads-spec-drawn-at-Arrows-size"
]

(* in 3D an Arrowheads directive, Automatic among them, goes as given to Wolfram's own head on the last stroke *)
VerificationTest[
  With[ { g = Graph[ GridGraph[ { 3, 3, 3 } ], VertexCoordinates -> Tuples[ Range[ 3 ], 3 ] ] },
    ( spec |-> With[ { opts = Options @ ProtoSubstrateHighlight[ g, { ProtoWalk[ { 1, 2, 3 } ] -> spec } ] },
        { DeleteDuplicates @ Cases[ EdgeShapeFunction /. opts, _Arrowheads, Infinity ], FreeQ[ opts, Epilog ] } ] ) /@
      { Arrowheads[ Automatic ], Arrowheads[ Small ] } ],
  { { { Arrowheads[ Automatic ] }, True }, { { Arrowheads[ Small ] }, True } },
  TestID -> "ProtoSubstrateHighlight-Arrowheads-3D-drawn-by-Arrow"
]

(* the stroke rules are keyed as the graph stores its edges, so a run whose first edge is stored reversed keeps its stroke *)
VerificationTest[
  With[ { g = Graph[ { UndirectedEdge[ 2, 1 ], UndirectedEdge[ 3, 2 ], UndirectedEdge[ 3, 4 ], UndirectedEdge[ 1, 4 ] } ] },
    { opts = Options @ ProtoSubstrateHighlight[ g, { ProtoWalk[ { 1, 2, 3, 4 } ] } ] },
    { SubsetQ[ EdgeList @ g, Keys[ EdgeShapeFunction /. opts ] ],
      SubsetQ[ EdgeList @ g, Cases[ EdgeStyle /. opts, ( e_ -> _ ) :> e ] ],
      FreeQ[ UndirectedEdge[ 2, 1 ] /. ( EdgeShapeFunction /. opts ), Line ] } ],
  { True, True, False },
  TestID -> "ProtoSubstrateHighlight-stroke-rules-keyed-as-the-graph-stores-its-edges"
]

(* StrikeOutPalette: colour follows ADDITION ORDER, not object type. *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    With[ { a = RandomProtoSegment[ g, 1, 25 ], b = Keys @ ProtoMeasurement[ g, ProtoBall[13, 1], "VertexDensity" ] },
      Module[ { c1, c2 },
        c1 = Cases[ ToBoxes @ ProtoSubstrateHighlight[ g, { a, b } ], _RGBColor, Infinity ];
        c2 = Cases[ ToBoxes @ ProtoSubstrateHighlight[ g, { b, a } ], _RGBColor, Infinity ];
        { MemberQ[ c1, First @ strikeOutPalette ], c1 =!= c2 } ] ] ],
  { True, True },
  TestID -> "ProtoSubstrateHighlight-Palette-follows-addition-order"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    With[ { seg = RandomProtoSegment[ g, 1, 25 ] },
      MemberQ[ Cases[ ToBoxes @ ProtoSubstrateHighlight[ g, { seg -> RGBColor[ 0, 1, 0 ] } ], _RGBColor, Infinity ],
        RGBColor[ 0, 1, 0 ] ] ] ],
  True,
  TestID -> "ProtoSubstrateHighlight-Palette-explicit-colour-still-wins"
]

VerificationTest[
  { Length @ strikeOutPalette, First @ strikeOutPalette === First @ ColorData[ 112, "ColorList" ] },
  { 15, True },
  TestID -> "ProtoStrikeOutPalette-is-ColorData-112"
]


(* ===== the ink: every object a vertex and an edge density ===== *)

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    ( x |-> Values @ KeyTake[ protoInk[ g, x ], { "EdgeDensity", "Walk" } ] ) /@ {
      7,
      <| 1 -> 2, 7 -> 1 |>,
      ProtoWalk[ { 1, 2, 7 } ],
      { 7, 8 },
      { 7, 9 },
      walkGraph @ { 1, 2, 7 } } ],
  { { <| |>, None },
    { <| |>, None },
    { <| UndirectedEdge[ 1, 2 ] -> 1, UndirectedEdge[ 2, 7 ] -> 1 |>, { 1, 2, 7 } },
    { <| UndirectedEdge[ 7, 8 ] -> 1 |>, { 7, 8 } },
    { <| |>, None },
    { <| UndirectedEdge[ 1, 2 ] -> 1, UndirectedEdge[ 2, 7 ] -> 1 |>, { 1, 2, 7 } } },
  TestID -> "protoInk-one-row-per-object"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    AllTrue[
      { 7, <| 1 -> 2, 7 -> 1 |>, Keys @ ProtoMeasurement[ g, ProtoBall[13, 1], "VertexDensity" ], { Keys @ ProtoMeasurement[ g, ProtoShell[ 13, 2 ], "VertexDensity" ] },
        walkGraph @ { 1, 2, 7 }, geodesicCycleGraph @ { 1, 2, 7, 6 }, walkGraph /@ { { 1, 2, 7 }, { 1, 6, 7 } } },
      x |-> protoInk[ g, x ][ "VertexDensity" ] === ProtoMeasurement[ g, x, "VertexDensity" ] ] ],
  True,
  TestID -> "protoInk-vertex-column-is-ProtoMeasurement"
]

VerificationTest[
  ( { g, h } |-> With[ { ink = protoInk[ g, h ] },
      { ink[ "VertexDensity" ] === ProtoMeasurement[ g, h, "VertexDensity" ],
        Total @ ink[ "EdgeDensity" ] === Total @ ProtoMeasurement[ g, h, "EdgeDensity" ],
        Sort @ Keys @ ink[ "EdgeDensity" ] ===
          Union[ UndirectedEdge @@ Sort @ # & /@ Catenate[ Partition[ #, 2, 1 ] & /@ Replace[ h, { token_ProtoPoint :> RandomProtoPoint[ g, token, All ], token_ProtoSegment :> RandomProtoSegment[ g, token, All ], token_ProtoHalfLine :> RandomProtoHalfLine[ g, token, All ], token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ g, token, All ], token_ProtoCircle :> RandomProtoCircle[ g, token, All ], token_ProtoArc :> RandomProtoArc[ g, token, All ], token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ g, token, All ], token_ProtoPlane :> RandomProtoPlane[ g, token, All ], token_ProtoBall :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoShell :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSphere :> RandomProtoSphere[ g, token, All ], token_ProtoTube :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCylinder :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoCone :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoBallHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoQuadric :> { Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] }, token_ProtoWalk :> RandomProtoWalk[ g, token, All ], token_ProtoGeodesic :> RandomProtoGeodesic[ g, token, All ], token_ProtoEllipse :> RandomProtoEllipse[ g, token, All ], token_ProtoIntersection :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ], token_ProtoUnion :> Keys @ ProtoMeasurement[ g, token, "VertexDensity" ] } ] ] ] } ] ) @@@
    { { CycleGraph[ 6 ], ProtoSegment[ 1, 4 ] }, { GridGraph[ { 5, 5 } ], ProtoSegment[ 1, 13 ] } },
  { { True, True, True }, { True, True, True } },
  TestID -> "ProtoSubstrateHighlight-head-ink-is-its-measurement"
]

(* the segment draws no chord; the list 1, 2, 3, 4 has the chords 1-3 and 2-4, so it is no line and draws no
   counted edge either, only its dots and its faint induced edges *)
VerificationTest[
  With[ { g = Graph[ { 1 <-> 2, 1 <-> 3, 2 <-> 3, 2 <-> 4, 3 <-> 4 } ] },
    KeyExistsQ[ protoInk[ g, # ][ "EdgeDensity" ], UndirectedEdge[ 2, 3 ] ] & /@ { ProtoSegment[ 1, 4 ], { 1, 2, 3, 4 } } ],
  { False, False },
  TestID -> "ProtoSubstrateHighlight-head-draws-no-chords"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    { protoInk[ g, ProtoSegment[ 1, 5 ] ][ "Walk" ],
      protoInk[ g, ProtoArc[ 13, { 12, 12 }, "RadiusDelta" -> 1 ] ][ "Walk" ],
      protoInk[ g, ProtoSegment[ 1, 7 ] ][ "Walk" ],
      protoInk[ g, ProtoMeasurement[ g, ProtoSegment[ 1, 25 ], "Graph" ] ][ "Walk" ],
      protoInk[ g, walkGraph @ { 1, 2, 7, 2, 3 } ][ "Walk" ] } ],
  { { 1, 2, 3, 4, 5 }, { 8, 7, 12, 17, 18, 19, 14, 9, 8 }, None, None, { 1, 2, 7, 2, 3 } },
  TestID -> "protoInk-one-member-keeps-its-order"
]

VerificationTest[
  With[ { g = CycleGraph[ 6 ] },
    { Sort @ Keys @ protoInk[ g, geodesicCycleGraph @ Range[ 6 ] ][ "EdgeDensity" ],
      protoInk[ g, ProtoWalk[ { 1, 2, 3, 4, 5, 6, 1 } ] ][ "VertexDensity" ],
      Cases[ Options @ ProtoSubstrateHighlight[ g, { ProtoWalk[ { 1, 2, 3, 4, 5, 6, 1 } ] } ], Line[ q_ ] :> q, Infinity ] } ],
  { Sort[ UndirectedEdge @@@ { { 1, 2 }, { 2, 3 }, { 3, 4 }, { 4, 5 }, { 5, 6 }, { 1, 6 } } ],
    AssociationThread[ Range[ 6 ] -> 1 ],
    { GraphEmbedding[ CycleGraph[ 6 ] ][[ { 1, 2, 3, 4, 5, 6, 1 } ]] } },
  TestID -> "ProtoSubstrateHighlight-closed-ProtoWalk-closes-the-stroke"
]

(* a closed polyline ProtoSegment[p, ..., p] is a polygon: its members return to p, which
   the measurement counts twice and the ink once, so the hexagon draws at full strength *)
VerificationTest[
  With[ { g = CycleGraph[ 6 ], hexagon = ProtoSegment[ 1, 3, 5, 1 ] },
    { ProtoMeasurement[ g, hexagon, "VertexDensity" ][ 1 ],
      protoInk[ g, hexagon ][ "VertexDensity" ],
      protoInk[ g, hexagon ][ "Walk" ],
      Union @ Cases[ EdgeStyle /. Options @ ProtoSubstrateHighlight[ g, { hexagon } ], AbsoluteThickness[ t_ ] :> t, Infinity ] } ],
  { 2, AssociationThread[ Range[ 6 ] -> 1 ], { 1, 2, 3, 4, 5, 6, 1 }, { 1. } },
  TestID -> "ProtoSubstrateHighlight-closed-polyline-counts-its-return-once"
]

VerificationTest[
  With[ { listLabelled = MeshConnectivityGraph @ DiscretizeRegion[ Rectangle[], MaxCellMeasure -> 0.1 ] },
    { protoInk[ listLabelled, First @ VertexList @ listLabelled ][ "EdgeDensity" ],
      protoInk[ GridGraph[ { 5, 5 } ], { 1, 2 } ][ "EdgeDensity" ] } ],
  { <| |>, <| UndirectedEdge[ 1, 2 ] -> 1 |> },
  TestID -> "protoInk-substrate-separates-point-from-region"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    protoInk[ g, # ][ "Knots" ] & /@ {
      geodesicGraph /@ { RandomProtoSegment[ g, 1, 4 ], RandomProtoSegment[ g, 4, 21 ], RandomProtoSegment[ g, 21, 1 ] },
      RandomProtoSegment[ g, 1, 25, UpTo[ 4 ] ],
      { RandomProtoSegment[ g, 1, 25 ] },
      RandomProtoCircle[ g, ProtoCircle[ 13, 2 ], UpTo[ 2 ] ] } ],
  { { 1, 4, 21 }, { }, { }, { } },
  TestID -> "protoInk-chain-has-knots-bundle-has-none"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    With[ { styles = EdgeStyle /. Options @ ProtoSubstrateHighlight[ g,
          { ProtoWalk[ { 1, 2, 3 } ], Directive[ Red ], ProtoWalk[ { 21, 22, 23 } ], ProtoWalk[ { 11, 12, 13 } ] } ] },
      First @ Cases[ Lookup[ styles, # ], _RGBColor ] & /@ { UndirectedEdge[ 1, 2 ], UndirectedEdge[ 21, 22 ], UndirectedEdge[ 11, 12 ] } ] ],
  { First @ strikeOutPalette, Red, Red },
  TestID -> "ProtoSubstrateHighlight-Directive-styles-the-objects-after-it"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    With[ {
        once  = Lookup[ EdgeStyle /. Options @ ProtoSubstrateHighlight[ g, { ProtoSegment[ 1, 7 ] }, "ThicknessRange" -> 8 ], UndirectedEdge[ 1, 2 ] ],
        twice = Lookup[ EdgeStyle /. Options @ ProtoSubstrateHighlight[ g, { ProtoSegment[ 1, 7 ], ProtoSegment[ 1, 7 ] }, "ThicknessRange" -> 8 ], UndirectedEdge[ 1, 2 ] ] },
      { Cases[ once, _AbsoluteThickness ], Cases[ twice, _AbsoluteThickness ], First @ Cases[ twice, _RGBColor ] === strikeOutPalette[[ 2 ]] } ] ],
  { { AbsoluteThickness[ 8 ] }, { AbsoluteThickness[ 8 ] }, True },
  TestID -> "ProtoSubstrateHighlight-overlap-last-object-wins-colour"
]

(* objects are painted in list order: where they overlap, the colour drawn is the last object's, never a blend *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    ( items |-> With[ { opts = Options @ ProtoSubstrateHighlight[ g, items ] },
        { First @ Cases[ Lookup[ EdgeStyle /. opts, # ], _?ColorQ ] & /@ { UndirectedEdge[ 1, 2 ], UndirectedEdge[ 2, 3 ], UndirectedEdge[ 3, 4 ] },
          First @ Cases[ # /. ( GraphHighlightStyle /. opts ), _?ColorQ, Infinity ] & /@ { 1, 2, 3, 4 } } ] ) /@
      { { ProtoWalk[ { 1, 2, 3 } ] -> Red, ProtoWalk[ { 2, 3, 4 } ] -> Blue },
        { ProtoWalk[ { 2, 3, 4 } ] -> Blue, ProtoWalk[ { 1, 2, 3 } ] -> Red } } ],
  { { { Red, Blue, Blue }, { Red, Blue, Blue, Blue } },
    { { Red, Red, Blue }, { Red, Red, Red, Blue } } },
  TestID -> "ProtoSubstrateHighlight-last-object-wins-explicit-colours"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    With[ { opts = Options @ ProtoSubstrateHighlight[ g, { ProtoWalk[ { 1, 2, 3 } ], ProtoWalk[ { 2, 3, 4 } ] } ] },
      { First @ Cases[ Lookup[ EdgeStyle /. opts, # ], _?ColorQ ] & /@ { UndirectedEdge[ 1, 2 ], UndirectedEdge[ 2, 3 ] },
        First @ Cases[ # /. ( GraphHighlightStyle /. opts ), _?ColorQ, Infinity ] & /@ { 1, 2 } } ] ],
  { strikeOutPalette[[ { 1, 2 } ]], strikeOutPalette[[ { 1, 2 } ]] },
  TestID -> "ProtoSubstrateHighlight-last-object-wins-palette-colours"
]

(* a later dot covers an earlier one completely: its colour, its own size, nothing of the earlier dot left *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    With[ { f = 13 /. ( VertexShapeFunction /. Options @ ProtoSubstrateHighlight[ g, { <| 12 -> 1, 13 -> 3 |> -> Red, <| 13 -> 1 |> -> Blue } ] ) },
      { Cases[ f[ { 0, 0 }, 13, { 1, 1 } ], _?ColorQ, Infinity ], Cases[ f[ { 0, 0 }, 13, { 1, 1 } ], Disk[ _, { r_, _ } ] :> r, Infinity ] } ] ],
  { { Blue }, { 1 } },
  TestID -> "ProtoSubstrateHighlight-last-object-wins-on-a-dot"
]

(* a chain's knots wear the chain's colour, not a palette one, at the base size however many chains share them;
   a later object paints over them like over any vertex *)
VerificationTest[
  With[ { g = PathGraph @ Range[ 11 ] },
    With[ { legs = FindProtoPolylineSubdivision[ g, Range[ 11 ], "MaxLength" -> 3 ] },
      { styled = Options @ ProtoSubstrateHighlight[ g, { Directive[ StandardGreen ], legs } ],
        twice  = Options @ ProtoSubstrateHighlight[ g, { legs, legs } ],
        under  = Options @ ProtoSubstrateHighlight[ g, { legs -> Red, ProtoWalk[ Range[ 11 ] ] -> Blue } ] },
      { Union @ Cases[ VertexShapeFunction /. styled, ( _ -> f_Function ) :> Splice @ Cases[ f, _?ColorQ, Infinity ] ],
        Union @ Cases[ VertexShapeFunction /. twice, ( _ -> f_Function ) :> Splice @ Cases[ f, _?ColorQ, Infinity ] ],
        Union @ dotScales @ twice,
        FreeQ[ under, Red ] } ] ],
  { { StandardGreen }, { strikeOutPalette[[ 2 ]] }, { 1 }, True },
  TestID -> "ProtoSubstrateHighlight-knots-in-their-object-colour-and-place"
]

(* a family of geodesics under a family of midpoints: the midpoints in exactly their own colour, the endpoints in the geodesics' *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    With[ { mids = RandomProtoMidpoint[ g, 1, 13, All ] },
      { opts = Options @ ProtoSubstrateHighlight[ g, { Directive[ StandardBlue ], Splice @ RandomProtoSegment[ g, 1, 13, All ],
          Directive[ StandardRed, AbsolutePointSize[ 9 ] ], mids } ] },
      { Union @ Cases[ Lookup[ VertexShapeFunction /. opts, mids ], _?ColorQ, Infinity ],
        Union @ Cases[ { 1, 13 } /. ( GraphHighlightStyle /. opts ), _?ColorQ, Infinity ],
        Union @ Cases[ EdgeStyle /. opts, _?ColorQ, Infinity ] } ] ],
  { { StandardRed }, { StandardBlue }, { StandardBlue } },
  TestID -> "ProtoSubstrateHighlight-midpoints-over-geodesics-keep-their-colour"
]

(* a list of heads, or of walks, as one entry is a family: its ink is the sum of its members' inks *)
VerificationTest[
  With[{g = GridGraph[{5, 5}], a = ProtoSegment[1, 13], b = ProtoSegment[7, 19]},
    {one = protoInk[g, {a, b}], ia = protoInk[g, a], ib = protoInk[g, b]},
    one["VertexDensity"] === KeySort[Merge[{ia["VertexDensity"], ib["VertexDensity"]}, Total]] &&
      one["EdgeDensity"] === KeySort[Merge[{ia["EdgeDensity"], ib["EdgeDensity"]}, Total]]],
  True,
  TestID -> "protoInk-list-of-heads-is-the-sum"
]

VerificationTest[
  With[{g = GridGraph[{5, 5}]},
    {Head @ ProtoSubstrateHighlight[g, {{ProtoSegment[1, 13], ProtoSegment[7, 19]}}],
     Head @ ProtoSubstrateHighlight[g, {{ProtoWalk[{1, 2, 3}], ProtoWalk[{3, 8, 13}]}}]}],
  {Graph, Graph},
  TestID -> "ProtoSubstrateHighlight-list-of-heads-or-walks-is-one-object"
]


(* ===== ink by kind: lines by edge counts, everything else as dots with faint edges ===== *)

(* a vertex list is a line iff it is an induced path, or an induced cycle, in its own order: a geodesic, a row,
   the square 1, 2, 7, 6 given open and closed; the walk 1, 2, 7, 6, 11 has the chord 1-6 and the sorted ball is no
   walk, so both are sets *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    protoInk[ g, # ][ "Walk" ] & /@ {
      { 1, 2, 3, 8, 13 }, { 1, 2, 3, 4, 5 }, { 1, 2, 7, 6 }, { 1, 2, 7, 6, 1 }, { 1, 2, 7, 6, 11 },
      Keys @ ProtoMeasurement[ g, ProtoBall[ 13, 1 ], "VertexDensity" ] } ],
  { { 1, 2, 3, 8, 13 }, { 1, 2, 3, 4, 5 }, { 1, 2, 7, 6, 1 }, { 1, 2, 7, 6, 1 }, None, None },
  TestID -> "protoInk-line-test-induced-path-or-cycle"
]

(* the regions, an intersection and a union with a set among its parts carry no counted edges: they are dots *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    protoInk[ g, # ][ "EdgeDensity" ] & /@ {
      ProtoBall[ 13, 1 ], ProtoShell[ 13, 1 ], ProtoTube[ ProtoSegment[ 11, 15 ], 1 ],
      ProtoIntersection[ ProtoSegment[ 1, 25 ], ProtoSegment[ 5, 21 ] ],
      ProtoUnion[ ProtoBall[ 13, 1 ], ProtoSegment[ 1, 5 ] ] } ],
  { <| |>, <| |>, <| |>, <| |>, <| |> },
  TestID -> "protoInk-regions-intersections-mixed-unions-are-dots"
]

(* a union of lines is a line, the sum of its parts, and its counted edges are its measured edge density *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ], a = ProtoSegment[ 1, 25 ], b = ProtoSegment[ 5, 21 ] },
    { protoInk[ g, ProtoUnion[ a, b ] ] === protoInk[ g, { a, b } ],
      Total @ protoInk[ g, ProtoUnion[ a, b ] ][ "EdgeDensity" ] === Total @ ProtoMeasurement[ g, ProtoUnion[ a, b ], "EdgeDensity" ],
      ! FreeQ[ Options @ ProtoSubstrateHighlight[ g, { ProtoUnion[ a, b ] } ], AbsoluteThickness ] } ],
  { True, True, True },
  TestID -> "ProtoSubstrateHighlight-union-of-lines-is-a-line"
]

(* a density draws dots sized by its masses and the edge between them faint *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    With[ { opts = Options @ ProtoSubstrateHighlight[ g, { <| 12 -> 2, 13 -> 1 |> } ] },
      { Cases[ EdgeStyle /. opts, ( e_UndirectedEdge -> _ ) :> e, Infinity ],
        Sort @ dotScales @ opts } ] ],
  { { UndirectedEdge[ 12, 13 ] }, { 1, 3 } },
  TestID -> "ProtoSubstrateHighlight-density-dots-and-faint-edges"
]

(* where a line and a set share an edge the line's stroke wins; the set's other edges stay faint *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    With[ { styles = EdgeStyle /. Options @ ProtoSubstrateHighlight[ g, { ProtoSegment[ 11, 15 ], ProtoBall[ 13, 1 ] } ] },
      Cases[ Lookup[ styles, # ], _Opacity ] & /@ { UndirectedEdge[ 12, 13 ], UndirectedEdge[ 8, 13 ] } ] ],
  { { Opacity[ 1 ] }, { Opacity[ 0.4 ] } },
  TestID -> "ProtoSubstrateHighlight-line-stroke-beats-faint-edge"
]

(* an explicit style still wins on the faint edges of a set *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    Union @ Cases[
      EdgeStyle /. Options @ ProtoSubstrateHighlight[ g, { ProtoBall[ 13, 1 ] -> Directive[ Red, AbsoluteThickness[ 3 ], Opacity[ 0.7 ] ] } ],
      ( _UndirectedEdge -> d_ ) :> Cases[ d, _AbsoluteThickness | _Opacity ], Infinity ] ],
  { { AbsoluteThickness[ 3 ], Opacity[ 0.7 ] } },
  TestID -> "ProtoSubstrateHighlight-explicit-style-wins-on-faint-edges"
]


(* ===== sizes: the base, the range, the precedence ===== *)

(* density 1 draws at the substrate's own thickness; the lightest count of a bundle at the base, the heaviest at the top *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    { Union @ Cases[ EdgeStyle /. Options @ ProtoSubstrateHighlight[ g, { ProtoWalk[ { 1, 2, 3, 8 } ] } ], AbsoluteThickness[ t_ ] :> t, Infinity ],
      MinMax @ Cases[ EdgeStyle /. Options @ ProtoSubstrateHighlight[ g, { ProtoSegment[ 1, 13 ] } ], AbsoluteThickness[ t_ ] :> t, Infinity ] } ],
  { { 1. }, { 1., 4. } },
  TestID -> "ProtoSubstrateHighlight-base-and-range"
]

(* a directive on one object beats the option, which beats the default *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    With[ { styles = EdgeStyle /. Options @ ProtoSubstrateHighlight[ g,
          { ProtoWalk[ { 1, 2, 3 } ] -> AbsoluteThickness[ 2 ], ProtoWalk[ { 11, 12, 13 } ] }, "ThicknessRange" -> 5 ] },
      Cases[ Lookup[ styles, # ], _AbsoluteThickness ] & /@ { UndirectedEdge[ 1, 2 ], UndirectedEdge[ 11, 12 ] } ] ],
  { { AbsoluteThickness[ 2 ] }, { AbsoluteThickness[ 5 ] } },
  TestID -> "ProtoSubstrateHighlight-object-beats-option-beats-default"
]

VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    Internal`InheritedBlock[ { ProtoSubstrateHighlight },
      SetOptions[ ProtoSubstrateHighlight, "ThicknessRange" -> 3 ];
      Union @ Cases[ EdgeStyle /. Options @ ProtoSubstrateHighlight[ g, { ProtoWalk[ { 1, 2, 3 } ] } ], AbsoluteThickness[ t_ ] :> t, Infinity ] ] ],
  { 3 },
  TestID -> "ProtoSubstrateHighlight-SetOptions-sets-the-global-base"
]

(* a walk that reuses an edge is one opaque path: its doubled edge is thicker, never fainter *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    With[ { styles = EdgeStyle /. Options @ ProtoSubstrateHighlight[ g, { ProtoWalk[ { 1, 2, 7, 2, 3 } ] } ] },
      { Union @ Cases[ styles, _Opacity, Infinity ],
        Cases[ Lookup[ styles, # ], _AbsoluteThickness ] & /@ { UndirectedEdge[ 1, 2 ], UndirectedEdge[ 2, 7 ] } } ] ],
  { { Opacity[ 1 ] }, { { AbsoluteThickness[ 1. ] }, { AbsoluteThickness[ 4. ] } } },
  TestID -> "ProtoSubstrateHighlight-walk-reusing-edges-is-one-opaque-path"
]

(* the option sizes the dots of the objects without edges; a line gets dots only from its own style *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    { Cases[ Options @ ProtoSubstrateHighlight[ g, { ProtoWalk[ { 1, 2, 3 } ], 13 }, "PointSizeRange" -> 10 ], AbsolutePointSize[ s_ ] :> s, Infinity ],
      Cases[ Options @ ProtoSubstrateHighlight[ g, { ProtoWalk[ { 1, 2, 3 } ] -> { "PointSizeRange" -> 10 } } ], AbsolutePointSize[ s_ ] :> s, Infinity ] } ],
  { { 10 }, { 10, 10, 10 } },
  TestID -> "ProtoSubstrateHighlight-option-sizes-dots-not-lines"
]

(* a line's vertex masses size no dot: a set on the ends of a bundle stays at its base *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    Union @ Cases[ Options @ ProtoSubstrateHighlight[ g, { ProtoSegment[ 1, 13 ], { 1, 13 } }, "PointSizeRange" -> 10 ],
      AbsolutePointSize[ s_ ] :> s, Infinity ] ],
  { 10 },
  TestID -> "ProtoSubstrateHighlight-line-masses-size-no-dot"
]


(* ===== signed densities: a filled dot for a positive mass, an empty ring for a negative one ===== *)

(* on a signed density every opacity lies in [0, 1] and every size is positive, in both dot branches *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ], d = <| 7 -> 3, 8 -> -1, 12 -> -3, 13 -> 2, 19 -> -2 |> },
    ( opts |-> With[ { sizes = Catenate @ Cases[ VertexShapeFunction /. opts,
          ( _ -> f_Function ) :> Cases[ f[ { 0, 0 }, None, { 1, 1 } ],
            ( Disk | Circle )[ _, { r_, _ } | Offset[ { r_, _ } ] ] | AbsolutePointSize[ r_ ] :> r, Infinity ], { 1 } ] },
        { AllTrue[ Cases[ opts, Opacity[ x_ ] :> x, Infinity ], 0 <= # <= 1 & ], Length @ sizes, AllTrue[ sizes, # > 0 & ] } ] ) /@
      { Options @ ProtoSubstrateHighlight[ g, { d } ], Options @ ProtoSubstrateHighlight[ g, { d }, "PointSizeRange" -> 10 ] } ],
  { { True, 5, True }, { True, 5, True } },
  TestID -> "ProtoSubstrateHighlight-signed-opacities-and-sizes-in-range"
]

(* the rings sit exactly at the negative masses: in the default dot branch, at a point size, and at a VertexSize *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ], d = <| 7 -> 3, 8 -> -1, 12 -> -3, 13 -> 2, 19 -> -2 |> },
    KeySort @ shapesAt @ Options @ ProtoSubstrateHighlight[ g, { d -> # } ] & /@ { { }, { "PointSizeRange" -> 10 }, { VertexSize -> 0.4 } } ],
  { <| 7 -> { Disk }, 8 -> { Circle }, 12 -> { Circle }, 13 -> { Disk }, 19 -> { Circle } |>,
    <| 7 -> { Point }, 8 -> { Circle }, 12 -> { Circle }, 13 -> { Point }, 19 -> { Circle } |>,
    <| 8 -> { Circle }, 12 -> { Circle }, 19 -> { Circle } |> },
  TestID -> "ProtoSubstrateHighlight-rings-exactly-at-the-negative-masses"
]

(* size and opacity read the absolute mass: the rings of -d are the dots of d, and a unit boundary draws both at the base, opaque *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ], d = <| 7 -> 3, 8 -> 1, 12 -> 2 |> },
    { pos = Options @ ProtoSubstrateHighlight[ g, { d } ],
      neg = Options @ ProtoSubstrateHighlight[ g, { - d } ],
      unit = Options @ ProtoSubstrateHighlight[ g, { <| 12 -> 1, 14 -> -1 |> } ],
      peak = Options @ ProtoSubstrateHighlight[ g, { <| 12 -> 1, 14 -> -3 |> } ] },
    { ringScales @ neg === dotScales @ pos,
      Cases[ neg, _Opacity, Infinity ] === Cases[ pos, _Opacity, Infinity ],
      { dotScales @ unit, ringScales @ unit, Union @ Cases[ VertexShapeFunction /. unit, Opacity[ x_ ] :> x, Infinity ] },
      { dotScales @ peak, ringScales @ peak } } ],
  { True, True, { { 1 }, { 1 }, { 1. } }, { { 1 }, { 3 } } },
  TestID -> "ProtoSubstrateHighlight-ring-sized-by-the-absolute-mass"
]

(* two objects on one vertex: the positive one draws its dot, the negative one its ring, each in its own colour *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    With[ { opts = Options @ ProtoSubstrateHighlight[ g, { <| 12 -> 2, 13 -> 1 |>, <| 13 -> -1, 14 -> -3 |> } ] },
      { KeySort @ shapesAt @ opts,
        Cases[ ( 13 /. ( VertexShapeFunction /. opts ) )[ { 0, 0 }, 13, { 1, 1 } ],
          { c_?ColorQ, ___, ( h : Disk | Circle )[ ___ ] } :> h -> c, Infinity ] } ] ],
  { <| 12 -> { Disk }, 13 -> { Circle, Disk }, 14 -> { Circle } |>, { Disk -> strikeOutPalette[[ 1 ]], Circle -> strikeOutPalette[[ 2 ]] } },
  TestID -> "ProtoSubstrateHighlight-dot-and-ring-on-one-vertex"
]

(* a zero mass is not drawn, and neither are the faint edges at it: an explicit zero, a cancelled mass, a density of zeros *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    { opts = Options @ ProtoSubstrateHighlight[ g, { <| 12 -> 0, 13 -> 1, 14 -> 2 |> } ],
      cancel = Options @ ProtoSubstrateHighlight[ g, { ProtoUnion[ <| 12 -> 1, 13 -> 1 |>, <| 13 -> -1 |> ] } ] },
    { Keys @ KeySort @ shapesAt @ opts,
      FreeQ[ { VertexStyle, VertexSize } /. opts, 12 ],
      Cases[ EdgeStyle /. opts, ( e_UndirectedEdge -> _ ) :> e, { 1 } ],
      Sort @ dotScales @ opts,
      Keys @ shapesAt @ cancel,
      Options @ ProtoSubstrateHighlight[ g, { <| 12 -> 0, 13 -> 0 |> } ] === Options @ HighlightGraph[ g, { } ] } ],
  { { 13, 14 }, True, { UndirectedEdge[ 13, 14 ] }, { 1, 3 }, { 12 }, True },
  TestID -> "ProtoSubstrateHighlight-zero-mass-not-drawn"
]

(* edges stay unsigned: a signed density draws the edges of its absolute value *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ], d = <| 7 -> 2, 8 -> -1, 12 -> -3, 13 -> 1 |> },
    { styles = EdgeStyle /. Options @ ProtoSubstrateHighlight[ g, { d } ] },
    { styles === ( EdgeStyle /. Options @ ProtoSubstrateHighlight[ g, { Abs /@ d } ] ), Length @ styles } ],
  { True, 4 },
  TestID -> "ProtoSubstrateHighlight-signed-density-edges-are-unsigned"
]

(* the union of signed densities draws their sum and the intersection their product *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ], d1 = <| 7 -> 1, 12 -> 1, 13 -> 2 |>, d2 = <| 7 -> -1, 13 -> -3, 14 -> -1 |> },
    { Options @ ProtoSubstrateHighlight[ g, { ProtoUnion[ d1, d2 ] } ] ===
        Options @ ProtoSubstrateHighlight[ g, { <| 12 -> 1, 13 -> -1, 14 -> -1 |> } ],
      Options @ ProtoSubstrateHighlight[ g, { ProtoIntersection[ d1, d2 ] } ] ===
        Options @ ProtoSubstrateHighlight[ g, { <| 7 -> -1, 13 -> -6 |> } ] } ],
  { True, True },
  TestID -> "ProtoSubstrateHighlight-signed-union-sum-intersection-product"
]

(* an explicit VertexShapeFunction wins on a negative mass too *)
VerificationTest[
  With[ { g = GridGraph[ { 5, 5 } ] },
    Sort[ VertexShapeFunction /. Options @ ProtoSubstrateHighlight[ g, { <| 12 -> -1, 13 -> 2 |> -> { VertexShapeFunction -> "Square" } } ] ] ],
  { 12 -> "Square", 13 -> "Square" },
  TestID -> "ProtoSubstrateHighlight-explicit-shape-wins-on-a-negative-mass"
]


(* ===== only a path or a cycle is a walk: a DAG, a list of DAGs, a digraph with cycles draw as densities ===== *)

(* two branching DAGs end to start: each counts its source-to-sink paths, and the list is their sum, not a polyline *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], dags = { Graph[ { 1 -> 2, 1 -> 4, 2 -> 5, 4 -> 5 } ], Graph[ { 5 -> 6, 5 -> 8, 6 -> 9, 8 -> 9 } ] } },
    { ink = protoInk[ g, dags ] },
    { ink[ "VertexDensity" ], Values @ ink[ "EdgeDensity" ], ink[ "Walk" ], ink[ "Knots" ] } ],
  { <| 1 -> 2, 2 -> 1, 4 -> 1, 5 -> 4, 6 -> 1, 8 -> 1, 9 -> 2 |>, ConstantArray[ 1, 8 ], None, { } },
  TestID -> "protoInk-list-of-DAGs-is-the-sum-of-path-densities"
]

VerificationTest[
  With[ { g = GridGraph[ { 4, 4 } ] },
    { dags = BeamGraph[ g, 6, 7 ] },
    { Head @ ProtoSubstrateHighlight[ g, { dags } ],
      Total @ protoInk[ g, dags ][ "EdgeDensity" ] === Total @ ProtoMeasurement[ g, ProtoInfiniteLine[ 6, 7 ], "EdgeDensity" ] } ],
  { Graph, True },
  TestID -> "ProtoSubstrateHighlight-list-of-DAGs-draws-the-line"
]

(* a digraph with a cycle that is not itself a cycle has no path density: it draws as its support, every edge once *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ], h = Graph[ { 1 -> 2, 2 -> 3, 1 -> 4, 4 -> 5, 5 -> 2, 2 -> 5, 5 -> 6, 6 -> 3 } ] },
    { ink = protoInk[ g, h ] },
    { Head @ ProtoSubstrateHighlight[ g, { h } ], ink[ "VertexDensity" ], ink[ "EdgeDensity" ], ink[ "Walk" ] } ],
  { Graph, AssociationThread[ Range[ 6 ] -> 1 ],
    AssociationThread[ UndirectedEdge @@@ { { 1, 2 }, { 1, 4 }, { 2, 3 }, { 2, 5 }, { 3, 6 }, { 4, 5 }, { 5, 6 } } -> 1 ], None },
  TestID -> "protoInk-cyclic-digraph-is-its-support"
]

VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    { Head @ ProtoSubstrateHighlight[ g, { PathSubgraph[ g, 1, 3, 4 ] } ], protoInk[ g, Graph[ { 1 -> 2, 2 -> 5, 5 -> 4, 4 -> 1 } ] ][ "Walk" ] } ],
  { Graph, { 1, 2, 5, 4, 1 } },
  TestID -> "ProtoSubstrateHighlight-PathSubgraph-with-detours-and-directed-cycle"
]


(* ===== the geodesic and the ellipse are family heads: their ink is their "VertexDensity" and "EdgeDensity", one member a walk ===== *)

(* on the 3 x 3 grid the maximal shortest paths through 5, 6 are 1, 4, 5, 6, 9 and 1, 2, 5, 6, 9 and their mirrors 7, 4, 5, 6, 3
   and 7, 8, 5, 6, 3: four members through the edge 5 - 6; the readings are ProtoMeasurement's on ProtoGeodesic *)
VerificationTest[
  With[ { g = GridGraph[ { 3, 3 } ] },
    { ink = protoInk[ g, ProtoGeodesic[ { 5, 6 }, Infinity ] ] },
    { Head @ ProtoSubstrateHighlight[ g, { ProtoGeodesic[ { 5, 6 }, Infinity ] } ], ink[ "VertexDensity" ],
      ink[ "EdgeDensity" ][ UndirectedEdge[ 5, 6 ] ], ink[ "Walk" ] } ],
  { Graph, <| 1 -> 2, 2 -> 1, 3 -> 2, 4 -> 2, 5 -> 4, 6 -> 4, 7 -> 2, 8 -> 1, 9 -> 2 |>, 4, None },
  TestID -> "ProtoSubstrateHighlight-ProtoGeodesic-draws-its-family"
]

VerificationTest[
  protoInk[ PathGraph @ Range[ 5 ], ProtoGeodesic[ { 2, 3 }, 2 ] ][ "Walk" ],
  { 1, 2, 3, 4, 5 },
  TestID -> "protoInk-ProtoGeodesic-one-member-is-a-walk"
]

(* with the 2-side of K_{2,3} as foci every vertex has distance sum 2, so the three 4-cycles are the members: 3 through a focus, 2 through
   every other vertex and every edge; on the 6-cycle the one member is drawn closed, and an empty family draws nothing *)
VerificationTest[
  With[ { k = CompleteGraph[ { 2, 3 } ], g = CycleGraph[ 6 ] },
    { ink = protoInk[ k, ProtoEllipse[ { 1, 2 }, 2, Properties -> { } ] ], one = protoInk[ g, ProtoEllipse[ { 1, 4 }, 3, Properties -> { } ] ],
      empty = protoInk[ g, ProtoEllipse[ { 1, 4 }, 1 ] ] },
    { Head @ ProtoSubstrateHighlight[ k, { ProtoEllipse[ { 1, 2 }, 2, Properties -> { } ] } ], ink[ "VertexDensity" ], Values @ ink[ "EdgeDensity" ],
      ink[ "Walk" ], one[ "Walk" ], empty[ "VertexDensity" ], empty[ "EdgeDensity" ] } ],
  { Graph, <| 1 -> 3, 2 -> 3, 3 -> 2, 4 -> 2, 5 -> 2 |>, { 2, 2, 2, 2, 2, 2 }, None, { 1, 2, 3, 4, 5, 6, 1 }, <| |>, <| |> },
  TestID -> "ProtoSubstrateHighlight-ProtoEllipse-draws-its-family"
]

VerificationTest[ GraphQ[ ProtoSubstrateHighlight[ PathGraph[ Range[ 3 ] ], { ProtoMidpoint[ 1, 3 ] } ] ],
  True, TestID -> "ProtoSubstrateHighlight-midpoint-family" ]
VerificationTest[ GraphQ[ ProtoSubstrateHighlight[ CycleGraph[ 4 ], { ProtoPerpendicularBisector[ 1, 3 ] } ] ],
  True, TestID -> "ProtoSubstrateHighlight-bisector-family" ]
VerificationTest[ GraphQ[ ProtoSubstrateHighlight[ PathGraph[ Range[ 3 ] ], { ProtoRegionNearest[ { 1, 3 }, 2 ] } ] ],
  True, TestID -> "ProtoSubstrateHighlight-nearest-family" ]
