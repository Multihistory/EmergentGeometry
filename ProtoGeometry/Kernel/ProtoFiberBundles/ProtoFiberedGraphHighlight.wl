Package[ "ProtoGeometry`" ]

(* ProtoGeometry` :: ProtoFiberBundles :: ProtoFiberedGraphHighlight *)

Options[ ProtoFiberedGraphHighlight ] = DeleteDuplicatesBy[ Join[ {
  Method -> "CircularFiber",
  "BaseGraphLayout" -> Automatic,
  "BaseVertexCoordinates" -> Automatic,
  "FiberRadius" -> Automatic
}, Options[ ProtoSubstrateHighlight ], Options[ Graph3D ] ], First ]

ProtoFiberedGraphHighlight[ fib : _[ _Graph, __ ], opts : OptionsPattern[] ] /;
    AllTrue[ { opts }, MatchQ[ #, _Rule | _RuleDelayed ] & ] :=
  ProtoFiberedGraphHighlight[ fib, { }, opts ]

ProtoFiberedGraphHighlight[ fib : _[ _Graph, __ ], object : Except[ _List | _Rule | _RuleDelayed ], opts : OptionsPattern[] ] :=
  ProtoFiberedGraphHighlight[ fib, { object }, opts ]

ProtoFiberedGraphHighlight[ fib : _[ _Graph, __ ], items_List, opts : OptionsPattern[] ] /;
    GraphQ[ ProtoTotalSpace[ fib ] ] && AssociationQ[ ProtoProjection[ fib ] ] &&
      SubsetQ[ First /@ Options[ ProtoFiberedGraphHighlight ], First /@ Flatten[ { opts } ] ] &&
      MemberQ[ { "CircularFiber", "3DFiber", "HighlightFiber" }, OptionValue[ ProtoFiberedGraphHighlight, { opts }, Method ] ] &&
      With[ { coordinates = OptionValue[ ProtoFiberedGraphHighlight, { opts }, "BaseVertexCoordinates" ],
          vertices = VertexList @ ProtoBaseSpace[ fib ] },
        Which[
          coordinates === Automatic, True,
          AssociationQ[ coordinates ], AllTrue[ vertices,
            KeyExistsQ[ coordinates, # ] && MatchQ[ Lookup[ coordinates, Key @ # ], { _?NumericQ, _?NumericQ } ] & ],
          ListQ[ coordinates ] && AllTrue[ coordinates, MatchQ[ #, { _?NumericQ, _?NumericQ } ] & ],
            Length[ coordinates ] === Length[ vertices ],
          ListQ[ coordinates ] && AllTrue[ coordinates, MatchQ[ #, _Rule | _RuleDelayed ] & ],
            With[ { rules = Association @ DeleteDuplicatesBy[ coordinates, First ] },
              AllTrue[ vertices, KeyExistsQ[ rules, # ] && MatchQ[ Lookup[ rules, Key @ # ], { _?NumericQ, _?NumericQ } ] & ] ],
          True, False ] ] &&
      MatchQ[ OptionValue[ ProtoFiberedGraphHighlight, { opts }, "FiberRadius" ], Automatic | _?Positive ] :=
  Module[ { convert, family },
    With[ { total = ProtoTotalSpace @ fib, projection = ProtoProjection @ fib,
            base = ProtoBaseSpace @ fib, method = OptionValue[ ProtoFiberedGraphHighlight, { opts }, Method ] },
      { fibers = GroupBy[ VertexList @ total, Lookup[ projection, Key @ # ] & ],
        palette = ColorData[ 112, "ColorList" ],
        baseCoordinates = If[ method === "HighlightFiber", <| |>,
          With[ { coordinates = OptionValue[ ProtoFiberedGraphHighlight, { opts }, "BaseVertexCoordinates" ] },
            Which[
              coordinates === Automatic, AssociationThread[ VertexList @ base,
                GraphEmbedding @ Graph[ base,
                  GraphLayout -> OptionValue[ ProtoFiberedGraphHighlight, { opts }, "BaseGraphLayout" ] ] ],
              AssociationQ[ coordinates ], coordinates,
              AllTrue[ coordinates, MatchQ[ #, _Rule | _RuleDelayed ] & ],
                Association @ DeleteDuplicatesBy[ coordinates, First ],
              True, AssociationThread[ VertexList @ base, coordinates ] ] ] ] },
      { radius = If[ method === "HighlightFiber", None,
          Replace[ OptionValue[ ProtoFiberedGraphHighlight, { opts }, "FiberRadius" ], Automatic :>
            Min[ Prepend[ Select[
              EuclideanDistance @@ Lookup[ baseCoordinates, Key /@ List @@ # ] & /@ EdgeList @ base, Positive ], 1 ] ] / 3 ] ],
        vertexStyles = Catenate @ MapIndexed[
          { fiber, position } |-> ( # -> Lighter[ palette[[ 1 + Mod[ First @ position - 1, Length @ palette ] ]], .55 ] & /@ fiber ),
          Values @ fibers ] },
      { coordinates = If[ method === "HighlightFiber",
          AssociationThread[ VertexList @ total, GraphEmbedding @ Graph[ total,
            Sequence @@ FilterRules[ Flatten[ { opts } ], Options @ Graph ] ] ],
          Association @ Catenate @ KeyValueMap[
            { point, fiber } |-> With[ { center = Take[ Lookup[ baseCoordinates, Key @ point ], 2 ],
                circle = If[ Length @ fiber === 1, { { 0, 0 } }, CirclePoints @ Length @ fiber ] },
              Thread[ fiber -> If[ method === "3DFiber",
                ( Append[ center, 2 radius ] + radius { First @ #, Last @ # / 3, Last @ # } & /@ circle ),
                ( center + radius # & /@ circle ) ] ] ],
            fibers ] ] },
      family[ object_ ] :=
        Which[
          VertexQ[ total, object ], False,
          MatchQ[ object, _ProtoSection | _ProtoConnection ], True,
          MatchQ[ object, Style[ _, __ ] | _Rule ], family @ First @ object,
          ListQ[ object ], object =!= { } && AllTrue[ object, family ],
          True, False ];
      convert[ object_ ] :=
        Which[
          VertexQ[ total, object ], { object },
          MatchQ[ object, ProtoSection[ _Association ] ],
            { Style[ Subgraph[ total, Values @ First @ object ], "PointSizeRange" -> Automatic ] },
          MatchQ[ object, ProtoConnection[ _List ] ], { First @ object },
          MatchQ[ object, Style[ _, __ ] ],
            With[ { styles = Rest[ List @@ object ] },
              Replace[ #, {
                Style[ drawn_, defaults__ ] :> Style[ drawn, defaults, Sequence @@ styles ],
                drawn_ :> Style[ drawn, Sequence @@ styles ] } ] & /@ convert[ First @ object ] ],
          MatchQ[ object, _Rule ],
            With[ { style = Last @ object },
              Replace[ #, {
                Style[ drawn_, defaults__ ] :> drawn -> Join[ { defaults }, Replace[ style, {
                  Directive[ directives___ ] :> { directives }, list_List :> list, other_ :> { other } } ] ],
                drawn_ :> drawn -> style } ] & /@ convert[ First @ object ] ],
          ListQ[ object ] && family[ object ], Catenate[ convert /@ object ],
          True, { object } ];
      With[ { drawing = If[ method === "3DFiber", Graph3D, Graph ][ total,
          Sequence @@ FilterRules[ Flatten[ { opts } ], Options @ Graph3D ],
          VertexCoordinates -> Normal @ coordinates, VertexStyle -> vertexStyles ] },
        ProtoSubstrateHighlight[ drawing, Catenate[ convert /@ items ],
          Sequence @@ FilterRules[ Flatten[ { opts } ], Options @ ProtoSubstrateHighlight ] ] ] ] ]
