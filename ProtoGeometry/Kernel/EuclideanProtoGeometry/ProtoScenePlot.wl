Package[ "ProtoGeometry`" ]

(* ProtoGeometry` :: EuclideanProtoGeometry :: ProtoScenePlot *)

Options[ ProtoScenePlot ] := Options[ ProtoSubstrateHighlight ]

ProtoScenePlot[ scene : ProtoScene[ data_Association ], opts : OptionsPattern[] ] /;
    KeyExistsQ[ data, "Bindings" ] && KeyExistsQ[ data, "Substrate" ] :=
  ProtoScenePlot[ scene, data[ "Substrate" ], ProtoSceneInstance[ data[ "Bindings" ] ], opts ]

ProtoScenePlot[ scene : ProtoScene[ data_Association ], objects_List, opts : OptionsPattern[] ] /;
    KeyExistsQ[ data, "Bindings" ] && KeyExistsQ[ data, "Substrate" ] :=
  ProtoScenePlot[ scene, data[ "Substrate" ], ProtoSceneInstance[ data[ "Bindings" ] ], objects, opts ]

ProtoScene /: MakeBoxes[ scene : ProtoScene[ data_Association ], form : ( StandardForm | TraditionalForm ) ] /;
    KeyExistsQ[ data, "Bindings" ] && KeyExistsQ[ data, "Substrate" ] :=
  With[ { graphic = ProtoScenePlot[ scene ] },
    With[ { boxes = MakeBoxes[ graphic, form ] },
      InterpretationBox[ boxes, scene ] ] /; GraphQ[ graphic ] ]

ProtoScenePlot[ scene_ProtoScene, graph_Graph, instance : ProtoSceneInstance[ bindings_Association ], opts : OptionsPattern[] ] /;
	AssociationQ[ First[ scene ] ] && AllTrue[ { opts }, MatchQ[ _Rule | _RuleDelayed ] ] :=
	ProtoScenePlot[ scene, graph, instance, Select[ scene[ "Objects" ], name |-> KeyExistsQ[ bindings, name ] ], opts ]

ProtoScenePlot[ scene_ProtoScene, graph_Graph, ProtoSceneInstance[ bindings_Association ], objects_List, opts : OptionsPattern[] ] /;
	AssociationQ[ First[ scene ] ] :=
	Module[ { kinds, geometryHeads, resolve, available, drawable, draw },
		kinds = Association @ Catenate @ KeyValueMap[
			{ name, expression } |-> With[ { targets = If[ ListQ[ name ], name, { name } ] },
				Thread[ targets -> Which[
					ListQ[ name ] || VertexQ[ graph, expression ], "Point",
					MatchQ[ expression, _ProtoPoint | _ProtoMidpoint | _ProtoRegionNearest ], "Point",
					MatchQ[ expression, _ProtoPerpendicularBisector | _ProtoEquidistantSet | _ProtoPlane | _ProtoBall | _ProtoShell | _ProtoSphere | _ProtoTube | _ProtoCylinder |
						_ProtoCone | _ProtoSolidOfRevolution | _ProtoBallHull | _ProtoConvexHull | _ProtoQuadric | _ProtoIntersection | _ProtoUnion ], "VertexSet",
					MatchQ[ expression, _ProtoEllipse ], "Graph",
					MatchQ[ expression, _ProtoCircle | _ProtoCircleThrough | _ProtoRegularPolygon | ProtoArc[ _, { p_, ___, p_ } | { _ }, ___ ] ], "Cycle",
					MatchQ[ expression, _ProtoSegment | _ProtoHalfLine | _ProtoInfiniteLine | _ProtoArc | _ProtoWalk | _ProtoGeodesic ], "Walk",
					True, "Exact" ] ] ], scene[ "Constructions" ] ];
		geometryHeads = { ProtoWalk, ProtoSegment, ProtoHalfLine, ProtoInfiniteLine, ProtoCircle, ProtoCircleThrough, ProtoArc,
			ProtoMidpoint, ProtoPerpendicularBisector, ProtoEquidistantSet, ProtoRegionNearest, ProtoBall, ProtoShell, ProtoSphere, ProtoTube,
			ProtoCylinder, ProtoCone, ProtoSolidOfRevolution, ProtoBallHull, ProtoConvexHull, ProtoQuadric, ProtoIntersection, ProtoUnion,
			ProtoGeodesic, ProtoEllipse };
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
					ListQ[ value ] && Lookup[ kinds, Key[ expression ], "Exact" ] === "Walk", ProtoWalk[ value ],
					ListQ[ value ] && Lookup[ kinds, Key[ expression ], "Exact" ] === "Cycle", ProtoWalk[ closeWalk @ value ],
					ListQ[ value ] && Lookup[ kinds, Key[ expression ], "Exact" ] === "VertexSet", AssociationThread[ value, ConstantArray[ 1, Length[ value ] ] ],
					True, value ] ],
			VertexQ[ graph, expression ], Association[ expression -> 1 ],
			GraphQ[ expression ] || AssociationQ[ expression ] || MatchQ[ expression, _Directive ], expression,
			MatchQ[ expression, Style[ _, __ ] ], MapAt[ draw, expression, 1 ],
			MatchQ[ expression, _Rule ], draw[ First[ expression ] ] -> Last[ expression ],
			ListQ[ expression ], Map[ draw, expression ],
			True, resolve[ expression ] ];
		BlockRandom[ ProtoSubstrateHighlight[ graph, draw /@ objects,
			Sequence @@ FilterRules[ Join[ Flatten[ { opts } ],
				Select[ Options[ ProtoScenePlot ], option |-> ! AnyTrue[ Options[ ProtoSubstrateHighlight ], default |-> default === option ] ] ],
				Options[ ProtoSubstrateHighlight ] ] ] ] /;
			AllTrue[ objects, drawable ]
	]
