Package[ "ArcheGeometry`" ]

(* ArcheGeometry` :: EuclideanArcheGeometry :: ArcheScenePlot *)

Options[ ArcheScenePlot ] := Options[ ArcheSubstrateHighlight ]

ArcheScenePlot[ scene : ArcheScene[ data_Association ], opts : OptionsPattern[] ] /;
    KeyExistsQ[ data, "Bindings" ] && KeyExistsQ[ data, "Substrate" ] :=
  ArcheScenePlot[ scene, data[ "Substrate" ], ArcheSceneInstance[ data[ "Bindings" ] ], opts ]

ArcheScenePlot[ scene : ArcheScene[ data_Association ], objects_List, opts : OptionsPattern[] ] /;
    KeyExistsQ[ data, "Bindings" ] && KeyExistsQ[ data, "Substrate" ] :=
  ArcheScenePlot[ scene, data[ "Substrate" ], ArcheSceneInstance[ data[ "Bindings" ] ], objects, opts ]

ArcheScene /: MakeBoxes[ scene : ArcheScene[ data_Association ], form : ( StandardForm | TraditionalForm ) ] /;
    KeyExistsQ[ data, "Bindings" ] && KeyExistsQ[ data, "Substrate" ] :=
  With[ { graphic = ArcheScenePlot[ scene ] },
    With[ { boxes = MakeBoxes[ graphic, form ] },
      InterpretationBox[ boxes, scene ] ] /; GraphQ[ graphic ] ]

ArcheScenePlot[ scene_ArcheScene, graph_Graph, instance : ArcheSceneInstance[ bindings_Association ], opts : OptionsPattern[] ] /;
	AssociationQ[ First[ scene ] ] && AllTrue[ { opts }, MatchQ[ _Rule | _RuleDelayed ] ] :=
	ArcheScenePlot[ scene, graph, instance, Select[ scene[ "Objects" ], name |-> KeyExistsQ[ bindings, name ] ], opts ]

ArcheScenePlot[ scene_ArcheScene, graph_Graph, ArcheSceneInstance[ bindings_Association ], objects_List, opts : OptionsPattern[] ] /;
	AssociationQ[ First[ scene ] ] :=
	Module[ { kinds, geometryHeads, resolve, available, drawable, draw },
		kinds = Association @ Catenate @ KeyValueMap[
			{ name, expression } |-> With[ { targets = If[ ListQ[ name ], name, { name } ] },
				Thread[ targets -> Which[
					ListQ[ name ] || VertexQ[ graph, expression ], "Point",
					MatchQ[ expression, _ArchePoint | _ArcheMidpoint | _ArcheRegionNearest ], "Point",
					MatchQ[ expression, _ArchePerpendicularBisector | _ArcheEquidistantSet | _ArchePlane | _ArcheBall | _ArcheShell | _ArcheSphere | _ArcheTube | _ArcheCylinder |
						_ArcheCone | _ArcheSolidOfRevolution | _ArcheBallHull | _ArcheConvexHull | _ArcheQuadric | _ArcheIntersection | _ArcheUnion ], "VertexSet",
					MatchQ[ expression, _ArcheEllipse ], "Graph",
					MatchQ[ expression, _ArcheCircle | _ArcheCircleThrough | _ArcheRegularPolygon | ArcheArc[ _, { p_, ___, p_ } | { _ }, ___ ] ], "Cycle",
					MatchQ[ expression, _ArcheSegment | _ArcheHalfLine | _ArcheInfiniteLine | _ArcheArc | _ArcheWalk | _ArcheGeodesic ], "Walk",
					True, "Exact" ] ] ], scene[ "Constructions" ] ];
		geometryHeads = { ArcheWalk, ArcheSegment, ArcheHalfLine, ArcheInfiniteLine, ArcheCircle, ArcheCircleThrough, ArcheArc,
			ArcheMidpoint, ArchePerpendicularBisector, ArcheEquidistantSet, ArcheRegionNearest, ArcheBall, ArcheShell, ArcheSphere, ArcheTube,
			ArcheCylinder, ArcheCone, ArcheSolidOfRevolution, ArcheBallHull, ArcheConvexHull, ArcheQuadric, ArcheIntersection, ArcheUnion,
			ArcheGeodesic, ArcheEllipse };
		resolve[ expression_ ] := Which[
			KeyExistsQ[ bindings, expression ], Lookup[ bindings, Key[ expression ] ],
			VertexQ[ graph, expression ] || AtomQ[ expression ] || GraphQ[ expression ] || AssociationQ[ expression ] ||
				MatchQ[ expression, _Function ], expression,
			True, Map[ resolve, expression ] ];
		available[ expression_ ] := Which[
			KeyExistsQ[ bindings, expression ] || VertexQ[ graph, expression ] || GraphQ[ expression ] || AssociationQ[ expression ] ||
				MatchQ[ expression, _Function ], True,
			AnyTrue[ scene[ "Objects" ], name |-> name === expression ], False,
			AtomQ[ expression ], True,
			True, AllTrue[ List @@ expression, available ] ];
		drawable[ expression_ ] := Which[
			KeyExistsQ[ bindings, expression ], With[ { value = Lookup[ bindings, Key[ expression ] ] },
				VertexQ[ graph, value ] || GraphQ[ value ] || AssociationQ[ value ] ||
				( ListQ[ value ] && MemberQ[ { "Walk", "Cycle", "VertexSet" }, Lookup[ kinds, Key[ expression ], "Exact" ] ] ) ||
				MemberQ[ geometryHeads, Head[ value ] ] ],
			VertexQ[ graph, expression ] || GraphQ[ expression ] || AssociationQ[ expression ] || MatchQ[ expression, _Directive ], True,
			MatchQ[ expression, Style[ _, __ ] | _Rule ], drawable[ First[ expression ] ],
			ListQ[ expression ], AllTrue[ expression, item |-> drawable[ item ] &&
				( KeyExistsQ[ bindings, item ] || VertexQ[ graph, item ] || ! MatchQ[ item, _Style | _Rule | _Directive ] ) ],
			MemberQ[ geometryHeads, Head[ expression ] ], AllTrue[ List @@ expression, available ],
			True, False ];
		draw[ expression_ ] := Which[
			KeyExistsQ[ bindings, expression ], With[ { value = Lookup[ bindings, Key[ expression ] ] },
				Which[
					VertexQ[ graph, value ], Association[ value -> 1 ],
					ListQ[ value ] && Lookup[ kinds, Key[ expression ], "Exact" ] === "Walk", ArcheWalk[ value ],
					ListQ[ value ] && Lookup[ kinds, Key[ expression ], "Exact" ] === "Cycle", ArcheWalk[ closeWalk @ value ],
					ListQ[ value ] && Lookup[ kinds, Key[ expression ], "Exact" ] === "VertexSet", AssociationThread[ value, ConstantArray[ 1, Length[ value ] ] ],
					True, value ] ],
			VertexQ[ graph, expression ], Association[ expression -> 1 ],
			GraphQ[ expression ] || AssociationQ[ expression ] || MatchQ[ expression, _Directive ], expression,
			MatchQ[ expression, Style[ _, __ ] ], MapAt[ draw, expression, 1 ],
			MatchQ[ expression, _Rule ], draw[ First[ expression ] ] -> Last[ expression ],
			ListQ[ expression ], Map[ draw, expression ],
			True, resolve[ expression ] ];
		BlockRandom[ ArcheSubstrateHighlight[ graph, draw /@ objects,
			Sequence @@ FilterRules[ Join[ Flatten[ { opts } ],
				Select[ Options[ ArcheScenePlot ], option |-> ! AnyTrue[ Options[ ArcheSubstrateHighlight ], default |-> default === option ] ] ],
				Options[ ArcheSubstrateHighlight ] ] ] ] /;
			AllTrue[ objects, drawable ]
	]
