ClearAll[ scenePlotA, scenePlotB, scenePlotC, scenePlotSide, scenePlotSet, scenePlotExtra, scenePlotStyle, scenePlotVertex ]

scenePlotScene = ProtoScene[ { scenePlotA, scenePlotB, scenePlotC, scenePlotSide, scenePlotSet }, {
	scenePlotA == ProtoPoint[], scenePlotB == ProtoPoint[], scenePlotC == ProtoPoint[],
	scenePlotSide == ProtoSegment[ scenePlotA, scenePlotB ], scenePlotSet == ProtoBall[ scenePlotA, 1 ] } ]

scenePlotInstance = ProtoSceneInstance[ <| scenePlotA -> 1, scenePlotB -> 3, scenePlotC -> 4,
	scenePlotSide -> { 1, 2, 3 }, scenePlotSet -> { 1, 2, 3 }, scenePlotExtra -> 2 |> ]

SetAttributes[ scenePlotItems, HoldFirst ]
scenePlotItems[ call_ ] := Block[ { ProtoSubstrateHighlight },
	ProtoSubstrateHighlight[ _Graph, items_List, ___ ] := items;
	call ]

VerificationTest[
	Options[ ProtoScenePlot ] === Options[ ProtoSubstrateHighlight ],
	True,
	TestID -> "ProtoScenePlot-inherits-renderer-options"
]

VerificationTest[
	scenePlotItems[ ProtoScenePlot[ scenePlotScene, CycleGraph[ 4 ], scenePlotInstance ] ],
	{ <| 1 -> 1 |>, <| 3 -> 1 |>, <| 4 -> 1 |>, ProtoWalk[ { 1, 2, 3 } ], <| 1 -> 1, 2 -> 1, 3 -> 1 |> },
	TestID -> "ProtoScenePlot-declaration-order-typed-walk-set-no-extra-binding"
]

VerificationTest[
	scenePlotItems[ ProtoScenePlot[ scenePlotScene, CycleGraph[ 4 ], ProtoSceneInstance[ <| scenePlotB -> 3 |> ] ] ],
	{ <| 3 -> 1 |> },
	TestID -> "ProtoScenePlot-default-partial-instance"
]

VerificationTest[
	scenePlotItems[ ProtoScenePlot[ scenePlotScene, CycleGraph[ 4 ], scenePlotInstance,
		{ scenePlotSide, ProtoSegment[ scenePlotA, scenePlotB ], scenePlotExtra } ] ],
	{ ProtoWalk[ { 1, 2, 3 } ], ProtoSegment[ 1, 3 ], <| 2 -> 1 |> },
	TestID -> "ProtoScenePlot-saved-side-versus-full-family-and-initial-binding"
]

VerificationTest[
	scenePlotItems[ ProtoScenePlot[ scenePlotScene, CycleGraph[ 4 ], scenePlotInstance,
		{ { scenePlotSide, scenePlotSet } } ] ],
	{ { ProtoWalk[ { 1, 2, 3 } ], <| 1 -> 1, 2 -> 1, 3 -> 1 |> } },
	TestID -> "ProtoScenePlot-nested-collection-preserves-declared-kinds"
]

VerificationTest[
	With[ { instance = ProtoSceneInstance[ <| scenePlotA -> 1, scenePlotB -> 3, scenePlotC -> 4 |> ] },
		scenePlotItems[ ProtoScenePlot[ scenePlotScene, CycleGraph[ 4 ], instance,
			{ ProtoSegment[ scenePlotA, scenePlotB ], ProtoSegment[ scenePlotB, scenePlotC ], ProtoSegment[ scenePlotC, scenePlotA ] } ] ] ],
	{ ProtoSegment[ 1, 3 ], ProtoSegment[ 3, 4 ], ProtoSegment[ 4, 1 ] },
	TestID -> "ProtoScenePlot-triangle-full-families-from-point-only-instance"
]

VerificationTest[
	With[ { instance = ProtoSceneInstance[ <| scenePlotA -> 1, scenePlotB -> 3 |> ] },
		{ Head[ ProtoScenePlot[ scenePlotScene, CycleGraph[ 4 ], instance, { scenePlotSide } ] ],
			Head[ ProtoScenePlot[ scenePlotScene, CycleGraph[ 4 ], instance, { scenePlotVertex } ] ] } ],
	{ ProtoScenePlot, ProtoScenePlot },
	TestID -> "ProtoScenePlot-requested-missing-and-unknown-name-stay-unevaluated"
]

VerificationTest[
	With[ { graph = VertexReplace[ Graph[ Range[ 4 ], {} ], { 1 -> { 1, 2 }, 2 -> scenePlotVertex[ _Integer ],
		3 -> ( scenePlotA -> scenePlotB ), 4 -> Style[ scenePlotA, Red ] } ] },
		scenePlotItems[ ProtoScenePlot[ scenePlotScene, graph,
			ProtoSceneInstance[ <| scenePlotA -> { 1, 2 }, scenePlotB -> scenePlotVertex[ _Integer ] |> ],
			{ scenePlotA, scenePlotB, scenePlotA -> scenePlotB, Style[ scenePlotA, Red ] } ] ] ],
	{ <| { 1, 2 } -> 1 |>, <| scenePlotVertex[ _Integer ] -> 1 |>,
		<| ( scenePlotA -> scenePlotB ) -> 1 |>, <| Style[ scenePlotA, Red ] -> 1 |> },
	TestID -> "ProtoScenePlot-list-pattern-rule-style-vertex-labels-remain-literal"
]

VerificationTest[
	With[ { graph = Graph[ { scenePlotVertex[ scenePlotB ], 2 }, {} ] },
		scenePlotItems[ ProtoScenePlot[ scenePlotScene, graph,
			ProtoSceneInstance[ <| scenePlotA -> scenePlotVertex[ scenePlotB ], scenePlotB -> 2 |> ], { scenePlotA } ] ] ],
	{ <| scenePlotVertex[ scenePlotB ] -> 1 |> },
	TestID -> "ProtoScenePlot-inserted-binding-is-opaque"
]

VerificationTest[
	scenePlotItems[ ProtoScenePlot[ scenePlotScene, CycleGraph[ 4 ],
		ProtoSceneInstance[ <| scenePlotA -> 1, scenePlotB -> 3, scenePlotSide -> { 1, 2, 3 }, scenePlotStyle -> Red |> ],
		{ Directive[ scenePlotStyle ], Style[ scenePlotSide, scenePlotStyle ], scenePlotSide -> scenePlotStyle } ] ],
	{ Directive[ scenePlotStyle ], Style[ ProtoWalk[ { 1, 2, 3 } ], scenePlotStyle ], ProtoWalk[ { 1, 2, 3 } ] -> scenePlotStyle },
	TestID -> "ProtoScenePlot-only-object-payloads-resolve-in-style-grammar"
]

VerificationTest[
	{ Head[ ProtoScenePlot[ scenePlotScene, CycleGraph[ 4 ],
		ProtoSceneInstance[ <| scenePlotExtra -> { 1, 2, 3 } |> ], { scenePlotExtra } ] ],
		scenePlotItems[ ProtoScenePlot[ scenePlotScene, CycleGraph[ 4 ],
			ProtoSceneInstance[ <| scenePlotExtra -> { 1, 2, 3 } |> ], { ProtoWalk[ scenePlotExtra ] } ] ] },
	{ ProtoScenePlot, { ProtoWalk[ { 1, 2, 3 } ] } },
	TestID -> "ProtoScenePlot-undeclared-list-requires-explicit-walk-interpretation"
]

VerificationTest[
	With[ { plot = ProtoScenePlot[ scenePlotScene, CycleGraph[ 4 ], scenePlotInstance,
		{ Style[ scenePlotSide, Blue ] }, ImageSize -> 321, ImageSize -> 432, PlotLabel -> "Saved" ] },
		{ Head[ plot ], ImageSize /. Options[ plot ], PlotLabel /. Options[ plot ] } ],
	{ Graph, 321, "Saved" },
	TestID -> "ProtoScenePlot-style-rendering-and-native-first-option-precedence"
]

VerificationTest[
	With[ { defaults = Options[ ProtoScenePlot ] },
		SetOptions[ ProtoScenePlot, ImageSize -> 234 ];
		With[ { sizes = Map[ plot |-> ImageSize /. Options[ plot ], {
			ProtoScenePlot[ scenePlotScene, CycleGraph[ 4 ], scenePlotInstance ],
			ProtoScenePlot[ scenePlotScene, CycleGraph[ 4 ], scenePlotInstance, ImageSize -> 345 ] } ] },
			Options[ ProtoScenePlot ] = defaults;
			sizes ] ],
	{ 234, 345 },
	TestID -> "ProtoScenePlot-SetOptions-defaults-and-explicit-override"
]

VerificationTest[
	With[ { graph = Graph[ Range[ 4 ], { 1 <-> 2, 2 <-> 3, 3 <-> 4, 4 <-> 1 } ] },
		SeedRandom[ 745 ];
		With[ { expected = RandomInteger[ 10^6, 6 ] },
			SeedRandom[ 745 ];
			ProtoScenePlot[ scenePlotScene, graph, scenePlotInstance, { ProtoSegment[ scenePlotA, scenePlotB ] } ];
			RandomInteger[ 10^6, 6 ] === expected ] ],
	True,
	TestID -> "ProtoScenePlot-ambient-random-sequence-preserved-with-layout"
]

VerificationTest[
	Block[ { RandomProtoSceneInstance, ProtoSceneViewer, RandomProtoSegment },
		RandomProtoSceneInstance[ ___ ] := Throw[ "scene sampler" ];
		ProtoSceneViewer[ ___ ] := Throw[ "scene viewer" ];
		RandomProtoSegment[ ___ ] := Throw[ "segment enumeration" ];
		Catch[ Head[ ProtoScenePlot[ scenePlotScene, CycleGraph[ 4 ], scenePlotInstance,
			{ ProtoSegment[ scenePlotA, scenePlotB ] } ] ] ] ],
	Graph,
	TestID -> "ProtoScenePlot-multi-member-family-does-not-solve-or-enumerate"
]

VerificationTest[
	With[ { scene = ProtoScene[ { scenePlotA, scenePlotB, scenePlotSide }, {
		scenePlotA == ProtoPoint[], scenePlotB == ProtoPoint[], scenePlotSide == ProtoSegment[ scenePlotA, scenePlotB ],
		ProtoMemberQ[ scenePlotSide, 2 ] } ] },
		scenePlotItems[ ProtoScenePlot[ scene, CycleGraph[ 4 ], scenePlotInstance,
			{ scenePlotSide, ProtoSegment[ scenePlotA, scenePlotB ] } ] ] ],
	{ ProtoWalk[ { 1, 2, 3 } ], ProtoSegment[ 1, 3 ] },
	TestID -> "ProtoScenePlot-explicit-family-not-restricted-by-side-assertions"
]

VerificationTest[
	Head[ ProtoScenePlot[ scenePlotScene, CycleGraph[ 4 ], scenePlotInstance, {} ] ],
	Graph,
	TestID -> "ProtoScenePlot-empty-explicit-display-is-substrate"
]

VerificationTest[
	scenePlotItems[ ProtoScenePlot[ scenePlotScene, CycleGraph[ 4 ], scenePlotInstance,
		{ ProtoTube[ ProtoSegment[ scenePlotA, scenePlotB ], Infinity ],
			ProtoTube[ ProtoSegment[ scenePlotA, scenePlotB ], scenePlotA |-> 1 + scenePlotA ] } ] ],
	{ ProtoTube[ ProtoSegment[ 1, 3 ], Infinity ], ProtoTube[ ProtoSegment[ 1, 3 ], scenePlotA |-> 1 + scenePlotA ] },
	TestID -> "ProtoScenePlot-literal-infinite-and-functional-geometry-parameters"
]

VerificationTest[
	Map[ object |-> With[ { plot = ProtoScenePlot[ scenePlotScene, CycleGraph[ 4 ], scenePlotInstance, { object } ] },
		Length[ Cases[ EdgeStyle /. Options[ plot ], _UndirectedEdge -> _, Infinity ] ] ],
		{ scenePlotSide, ProtoSegment[ scenePlotA, scenePlotB ] } ],
	{ 2, 4 },
	TestID -> "ProtoScenePlot-selected-walk-edges-versus-complete-cycle-interval"
]

VerificationTest[
	scenePlotItems[ ProtoScenePlot[ scenePlotScene, Graph[ { scenePlotA, 1, 2 }, {} ],
		ProtoSceneInstance[ <| scenePlotA -> 2 |> ], { scenePlotA } ] ],
	{ <| 2 -> 1 |> },
	TestID -> "ProtoScenePlot-exact-binding-precedes-literal-vertex"
]

VerificationTest[
	With[ { graph = GridGraph[ { 3, 3 }, VertexStyle -> Red, VertexSize -> 0.17 ],
		instance = ProtoSceneInstance[ <| scenePlotSide -> { 1, 2, 3, 6, 9 } |> ] },
		{ direct = ProtoSubstrateHighlight[ graph, { ProtoWalk[ { 1, 2, 3, 6, 9 } ] } ],
			plot = ProtoScenePlot[ scenePlotScene, graph, instance, { scenePlotSide } ] },
		{ Options[ plot, GraphLayout ] === Options[ direct, GraphLayout ],
			Options[ plot, VertexStyle ] === Options[ direct, VertexStyle ],
			Options[ plot, VertexSize ] === Options[ direct, VertexSize ],
			Options[ plot, FormatType ] === Options[ direct, FormatType ] } ],
	{ True, True, True, True },
	TestID -> "ProtoScenePlot-defaults-preserve-native-layout-styling-and-format"
]

ClearAll[ scenePlotCircle, scenePlotLoop, scenePlotArc, scenePlotSquare, scenePlotTriangle ]

(* a circle, a closed arc and a regular polygon are saved as open vertex lists and drawn closed;
   an open arc stays open and a closed polyline, saved closed, is not closed twice *)
VerificationTest[
	With[ { scene = ProtoScene[
		{ scenePlotA, scenePlotB, scenePlotC, scenePlotCircle, scenePlotLoop, scenePlotArc, scenePlotSquare, scenePlotTriangle }, {
			scenePlotA == ProtoPoint[], scenePlotB == ProtoPoint[], scenePlotC == ProtoPoint[],
			scenePlotCircle == ProtoCircle[ scenePlotA, { 1, 2 } ], scenePlotLoop == ProtoArc[ scenePlotA, { scenePlotB, scenePlotB } ],
			scenePlotArc == ProtoArc[ scenePlotA, { scenePlotB, scenePlotC } ], scenePlotSquare == ProtoRegularPolygon[ { 2 }, 4 ],
			scenePlotTriangle == ProtoSegment[ scenePlotA, scenePlotB, scenePlotC, scenePlotA ] } ] },
		scenePlotItems[ ProtoScenePlot[ scene, GridGraph[ { 3, 3 } ],
			ProtoSceneInstance[ <| scenePlotA -> 5, scenePlotB -> 2, scenePlotC -> 6, scenePlotCircle -> { 1, 2, 3, 6, 9, 8, 7, 4 },
				scenePlotLoop -> { 2, 3, 6, 9, 8, 7, 4, 1 }, scenePlotArc -> { 2, 3, 6 }, scenePlotSquare -> { 1, 2, 5, 4 },
				scenePlotTriangle -> { 5, 2, 3, 6, 5 } |> ],
			{ scenePlotCircle, scenePlotLoop, scenePlotArc, scenePlotSquare, scenePlotTriangle } ] ] ],
	{ ProtoWalk[ { 1, 2, 3, 6, 9, 8, 7, 4, 1 } ], ProtoWalk[ { 2, 3, 6, 9, 8, 7, 4, 1, 2 } ], ProtoWalk[ { 2, 3, 6 } ],
		ProtoWalk[ { 1, 2, 5, 4, 1 } ], ProtoWalk[ { 5, 2, 3, 6, 5 } ] },
	TestID -> "ProtoScenePlot-saved-closed-constructions-drawn-closed"
]

VerificationTest[
	scenePlotItems[ ProtoScenePlot[ scenePlotScene, CycleGraph[ 4 ], scenePlotInstance,
		{ ProtoGeodesic[ { scenePlotA, scenePlotB }, 2 ], ProtoEllipse[ { scenePlotA, scenePlotB }, 2 ] } ] ],
	{ ProtoGeodesic[ { 1, 3 }, 2 ], ProtoEllipse[ { 1, 3 }, 2 ] },
	TestID -> "ProtoScenePlot-geodesic-and-ellipse-tokens-draw-at-the-saved-points"
]
