ClearAll[ scenePlotA, scenePlotB, scenePlotC, scenePlotSide, scenePlotSet, scenePlotExtra, scenePlotStyle, scenePlotVertex ]

scenePlotScene = ArcheScene[ { scenePlotA, scenePlotB, scenePlotC, scenePlotSide, scenePlotSet }, {
	scenePlotA == ArchePoint[], scenePlotB == ArchePoint[], scenePlotC == ArchePoint[],
	scenePlotSide == ArcheSegment[ scenePlotA, scenePlotB ], scenePlotSet == ArcheBall[ scenePlotA, 1 ] } ]

scenePlotInstance = ArcheSceneInstance[ <| scenePlotA -> 1, scenePlotB -> 3, scenePlotC -> 4,
	scenePlotSide -> { 1, 2, 3 }, scenePlotSet -> { 1, 2, 3 }, scenePlotExtra -> 2 |> ]

SetAttributes[ scenePlotItems, HoldFirst ]
scenePlotItems[ call_ ] := Block[ { ArcheSubstrateHighlight },
	ArcheSubstrateHighlight[ _Graph, items_List, ___ ] := items;
	call ]

VerificationTest[
	Options[ ArcheScenePlot ] === Options[ ArcheSubstrateHighlight ],
	True,
	TestID -> "ArcheScenePlot-inherits-renderer-options"
]

VerificationTest[
	scenePlotItems[ ArcheScenePlot[ scenePlotScene, CycleGraph[ 4 ], scenePlotInstance ] ],
	{ <| 1 -> 1 |>, <| 3 -> 1 |>, <| 4 -> 1 |>, ArcheWalk[ { 1, 2, 3 } ], <| 1 -> 1, 2 -> 1, 3 -> 1 |> },
	TestID -> "ArcheScenePlot-declaration-order-typed-walk-set-no-extra-binding"
]

VerificationTest[
	scenePlotItems[ ArcheScenePlot[ scenePlotScene, CycleGraph[ 4 ], ArcheSceneInstance[ <| scenePlotB -> 3 |> ] ] ],
	{ <| 3 -> 1 |> },
	TestID -> "ArcheScenePlot-default-partial-instance"
]

VerificationTest[
	scenePlotItems[ ArcheScenePlot[ scenePlotScene, CycleGraph[ 4 ], scenePlotInstance,
		{ scenePlotSide, ArcheSegment[ scenePlotA, scenePlotB ], scenePlotExtra } ] ],
	{ ArcheWalk[ { 1, 2, 3 } ], ArcheSegment[ 1, 3 ], <| 2 -> 1 |> },
	TestID -> "ArcheScenePlot-saved-side-versus-full-family-and-initial-binding"
]

VerificationTest[
	scenePlotItems[ ArcheScenePlot[ scenePlotScene, CycleGraph[ 4 ], scenePlotInstance,
		{ { scenePlotSide, scenePlotSet } } ] ],
	{ { ArcheWalk[ { 1, 2, 3 } ], <| 1 -> 1, 2 -> 1, 3 -> 1 |> } },
	TestID -> "ArcheScenePlot-nested-collection-preserves-declared-kinds"
]

VerificationTest[
	With[ { instance = ArcheSceneInstance[ <| scenePlotA -> 1, scenePlotB -> 3, scenePlotC -> 4 |> ] },
		scenePlotItems[ ArcheScenePlot[ scenePlotScene, CycleGraph[ 4 ], instance,
			{ ArcheSegment[ scenePlotA, scenePlotB ], ArcheSegment[ scenePlotB, scenePlotC ], ArcheSegment[ scenePlotC, scenePlotA ] } ] ] ],
	{ ArcheSegment[ 1, 3 ], ArcheSegment[ 3, 4 ], ArcheSegment[ 4, 1 ] },
	TestID -> "ArcheScenePlot-triangle-full-families-from-point-only-instance"
]

VerificationTest[
	With[ { instance = ArcheSceneInstance[ <| scenePlotA -> 1, scenePlotB -> 3 |> ] },
		{ Head[ ArcheScenePlot[ scenePlotScene, CycleGraph[ 4 ], instance, { scenePlotSide } ] ],
			Head[ ArcheScenePlot[ scenePlotScene, CycleGraph[ 4 ], instance, { scenePlotVertex } ] ] } ],
	{ ArcheScenePlot, ArcheScenePlot },
	TestID -> "ArcheScenePlot-requested-missing-and-unknown-name-stay-unevaluated"
]

VerificationTest[
	With[ { graph = VertexReplace[ Graph[ Range[ 4 ], {} ], { 1 -> { 1, 2 }, 2 -> scenePlotVertex[ _Integer ],
		3 -> ( scenePlotA -> scenePlotB ), 4 -> Style[ scenePlotA, Red ] } ] },
		scenePlotItems[ ArcheScenePlot[ scenePlotScene, graph,
			ArcheSceneInstance[ <| scenePlotA -> { 1, 2 }, scenePlotB -> scenePlotVertex[ _Integer ] |> ],
			{ scenePlotA, scenePlotB, scenePlotA -> scenePlotB, Style[ scenePlotA, Red ] } ] ] ],
	{ <| { 1, 2 } -> 1 |>, <| scenePlotVertex[ _Integer ] -> 1 |>,
		<| ( scenePlotA -> scenePlotB ) -> 1 |>, <| Style[ scenePlotA, Red ] -> 1 |> },
	TestID -> "ArcheScenePlot-list-pattern-rule-style-vertex-labels-remain-literal"
]

VerificationTest[
	With[ { graph = Graph[ { scenePlotVertex[ scenePlotB ], 2 }, {} ] },
		scenePlotItems[ ArcheScenePlot[ scenePlotScene, graph,
			ArcheSceneInstance[ <| scenePlotA -> scenePlotVertex[ scenePlotB ], scenePlotB -> 2 |> ], { scenePlotA } ] ] ],
	{ <| scenePlotVertex[ scenePlotB ] -> 1 |> },
	TestID -> "ArcheScenePlot-inserted-binding-is-opaque"
]

VerificationTest[
	scenePlotItems[ ArcheScenePlot[ scenePlotScene, CycleGraph[ 4 ],
		ArcheSceneInstance[ <| scenePlotA -> 1, scenePlotB -> 3, scenePlotSide -> { 1, 2, 3 }, scenePlotStyle -> Red |> ],
		{ Directive[ scenePlotStyle ], Style[ scenePlotSide, scenePlotStyle ], scenePlotSide -> scenePlotStyle } ] ],
	{ Directive[ scenePlotStyle ], Style[ ArcheWalk[ { 1, 2, 3 } ], scenePlotStyle ], ArcheWalk[ { 1, 2, 3 } ] -> scenePlotStyle },
	TestID -> "ArcheScenePlot-only-object-payloads-resolve-in-style-grammar"
]

VerificationTest[
	{ Head[ ArcheScenePlot[ scenePlotScene, CycleGraph[ 4 ],
		ArcheSceneInstance[ <| scenePlotExtra -> { 1, 2, 3 } |> ], { scenePlotExtra } ] ],
		scenePlotItems[ ArcheScenePlot[ scenePlotScene, CycleGraph[ 4 ],
			ArcheSceneInstance[ <| scenePlotExtra -> { 1, 2, 3 } |> ], { ArcheWalk[ scenePlotExtra ] } ] ] },
	{ ArcheScenePlot, { ArcheWalk[ { 1, 2, 3 } ] } },
	TestID -> "ArcheScenePlot-undeclared-list-requires-explicit-walk-interpretation"
]

VerificationTest[
	With[ { plot = ArcheScenePlot[ scenePlotScene, CycleGraph[ 4 ], scenePlotInstance,
		{ Style[ scenePlotSide, Blue ] }, ImageSize -> 321, ImageSize -> 432, PlotLabel -> "Saved" ] },
		{ Head[ plot ], ImageSize /. Options[ plot ], PlotLabel /. Options[ plot ] } ],
	{ Graph, 321, "Saved" },
	TestID -> "ArcheScenePlot-style-rendering-and-native-first-option-precedence"
]

VerificationTest[
	With[ { defaults = Options[ ArcheScenePlot ] },
		SetOptions[ ArcheScenePlot, ImageSize -> 234 ];
		With[ { sizes = Map[ plot |-> ImageSize /. Options[ plot ], {
			ArcheScenePlot[ scenePlotScene, CycleGraph[ 4 ], scenePlotInstance ],
			ArcheScenePlot[ scenePlotScene, CycleGraph[ 4 ], scenePlotInstance, ImageSize -> 345 ] } ] },
			Options[ ArcheScenePlot ] = defaults;
			sizes ] ],
	{ 234, 345 },
	TestID -> "ArcheScenePlot-SetOptions-defaults-and-explicit-override"
]

VerificationTest[
	With[ { graph = Graph[ Range[ 4 ], { 1 <-> 2, 2 <-> 3, 3 <-> 4, 4 <-> 1 } ] },
		SeedRandom[ 745 ];
		With[ { expected = RandomInteger[ 10^6, 6 ] },
			SeedRandom[ 745 ];
			ArcheScenePlot[ scenePlotScene, graph, scenePlotInstance, { ArcheSegment[ scenePlotA, scenePlotB ] } ];
			RandomInteger[ 10^6, 6 ] === expected ] ],
	True,
	TestID -> "ArcheScenePlot-ambient-random-sequence-preserved-with-layout"
]

VerificationTest[
	Block[ { RandomArcheSceneInstance, ArcheSceneViewer, RandomArcheSegment },
		RandomArcheSceneInstance[ ___ ] := Throw[ "scene sampler" ];
		ArcheSceneViewer[ ___ ] := Throw[ "scene viewer" ];
		RandomArcheSegment[ ___ ] := Throw[ "segment enumeration" ];
		Catch[ Head[ ArcheScenePlot[ scenePlotScene, CycleGraph[ 4 ], scenePlotInstance,
			{ ArcheSegment[ scenePlotA, scenePlotB ] } ] ] ] ],
	Graph,
	TestID -> "ArcheScenePlot-multi-member-family-does-not-solve-or-enumerate"
]

VerificationTest[
	With[ { scene = ArcheScene[ { scenePlotA, scenePlotB, scenePlotSide }, {
		scenePlotA == ArchePoint[], scenePlotB == ArchePoint[], scenePlotSide == ArcheSegment[ scenePlotA, scenePlotB ],
		ArcheMemberQ[ scenePlotSide, 2 ] } ] },
		scenePlotItems[ ArcheScenePlot[ scene, CycleGraph[ 4 ], scenePlotInstance,
			{ scenePlotSide, ArcheSegment[ scenePlotA, scenePlotB ] } ] ] ],
	{ ArcheWalk[ { 1, 2, 3 } ], ArcheSegment[ 1, 3 ] },
	TestID -> "ArcheScenePlot-explicit-family-not-restricted-by-side-assertions"
]

VerificationTest[
	Head[ ArcheScenePlot[ scenePlotScene, CycleGraph[ 4 ], scenePlotInstance, {} ] ],
	Graph,
	TestID -> "ArcheScenePlot-empty-explicit-display-is-substrate"
]

VerificationTest[
	scenePlotItems[ ArcheScenePlot[ scenePlotScene, CycleGraph[ 4 ], scenePlotInstance,
		{ ArcheTube[ ArcheSegment[ scenePlotA, scenePlotB ], Infinity ],
			ArcheTube[ ArcheSegment[ scenePlotA, scenePlotB ], scenePlotA |-> 1 + scenePlotA ] } ] ],
	{ ArcheTube[ ArcheSegment[ 1, 3 ], Infinity ], ArcheTube[ ArcheSegment[ 1, 3 ], scenePlotA |-> 1 + scenePlotA ] },
	TestID -> "ArcheScenePlot-literal-infinite-and-functional-geometry-parameters"
]

VerificationTest[
	Map[ object |-> With[ { plot = ArcheScenePlot[ scenePlotScene, CycleGraph[ 4 ], scenePlotInstance, { object } ] },
		Length[ Cases[ EdgeStyle /. Options[ plot ], _UndirectedEdge -> _, Infinity ] ] ],
		{ scenePlotSide, ArcheSegment[ scenePlotA, scenePlotB ] } ],
	{ 2, 4 },
	TestID -> "ArcheScenePlot-selected-walk-edges-versus-complete-cycle-interval"
]

VerificationTest[
	scenePlotItems[ ArcheScenePlot[ scenePlotScene, Graph[ { scenePlotA, 1, 2 }, {} ],
		ArcheSceneInstance[ <| scenePlotA -> 2 |> ], { scenePlotA } ] ],
	{ <| 2 -> 1 |> },
	TestID -> "ArcheScenePlot-exact-binding-precedes-literal-vertex"
]

VerificationTest[
	With[ { graph = GridGraph[ { 3, 3 }, VertexStyle -> Red, VertexSize -> 0.17 ],
		instance = ArcheSceneInstance[ <| scenePlotSide -> { 1, 2, 3, 6, 9 } |> ] },
		{ direct = ArcheSubstrateHighlight[ graph, { ArcheWalk[ { 1, 2, 3, 6, 9 } ] } ],
			plot = ArcheScenePlot[ scenePlotScene, graph, instance, { scenePlotSide } ] },
		{ Options[ plot, GraphLayout ] === Options[ direct, GraphLayout ],
			Options[ plot, VertexStyle ] === Options[ direct, VertexStyle ],
			Options[ plot, VertexSize ] === Options[ direct, VertexSize ],
			Options[ plot, FormatType ] === Options[ direct, FormatType ] } ],
	{ True, True, True, True },
	TestID -> "ArcheScenePlot-defaults-preserve-native-layout-styling-and-format"
]

ClearAll[ scenePlotCircle, scenePlotLoop, scenePlotArc, scenePlotSquare, scenePlotTriangle ]

(* a circle, a closed arc and a regular polygon are saved as open vertex lists and drawn closed;
   an open arc stays open and a closed polyline, saved closed, is not closed twice *)
VerificationTest[
	With[ { scene = ArcheScene[
		{ scenePlotA, scenePlotB, scenePlotC, scenePlotCircle, scenePlotLoop, scenePlotArc, scenePlotSquare, scenePlotTriangle }, {
			scenePlotA == ArchePoint[], scenePlotB == ArchePoint[], scenePlotC == ArchePoint[],
			scenePlotCircle == ArcheCircle[ scenePlotA, { 1, 2 } ], scenePlotLoop == ArcheArc[ scenePlotA, { scenePlotB, scenePlotB } ],
			scenePlotArc == ArcheArc[ scenePlotA, { scenePlotB, scenePlotC } ], scenePlotSquare == ArcheRegularPolygon[ { 2 }, 4 ],
			scenePlotTriangle == ArcheSegment[ scenePlotA, scenePlotB, scenePlotC, scenePlotA ] } ] },
		scenePlotItems[ ArcheScenePlot[ scene, GridGraph[ { 3, 3 } ],
			ArcheSceneInstance[ <| scenePlotA -> 5, scenePlotB -> 2, scenePlotC -> 6, scenePlotCircle -> { 1, 2, 3, 6, 9, 8, 7, 4 },
				scenePlotLoop -> { 2, 3, 6, 9, 8, 7, 4, 1 }, scenePlotArc -> { 2, 3, 6 }, scenePlotSquare -> { 1, 2, 5, 4 },
				scenePlotTriangle -> { 5, 2, 3, 6, 5 } |> ],
			{ scenePlotCircle, scenePlotLoop, scenePlotArc, scenePlotSquare, scenePlotTriangle } ] ] ],
	{ ArcheWalk[ { 1, 2, 3, 6, 9, 8, 7, 4, 1 } ], ArcheWalk[ { 2, 3, 6, 9, 8, 7, 4, 1, 2 } ], ArcheWalk[ { 2, 3, 6 } ],
		ArcheWalk[ { 1, 2, 5, 4, 1 } ], ArcheWalk[ { 5, 2, 3, 6, 5 } ] },
	TestID -> "ArcheScenePlot-saved-closed-constructions-drawn-closed"
]

VerificationTest[
	scenePlotItems[ ArcheScenePlot[ scenePlotScene, CycleGraph[ 4 ], scenePlotInstance,
		{ ArcheGeodesic[ { scenePlotA, scenePlotB }, 2 ], ArcheEllipse[ { scenePlotA, scenePlotB }, 2 ] } ] ],
	{ ArcheGeodesic[ { 1, 3 }, 2 ], ArcheEllipse[ { 1, 3 }, 2 ] },
	TestID -> "ArcheScenePlot-geodesic-and-ellipse-tokens-draw-at-the-saved-points"
]
