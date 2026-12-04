Package[ "ArcheGeometry`" ]

(* ArcheGeometry` :: ArcheFiberBundles/Experimental :: RandomArcheFibration *)

Options[ RandomArcheFibration ] = {
  "VerticalVertices" -> 1,
  "VerticalEdges" -> 0,
  "HorizontalEdgesRadius" -> 1,
  "HorizontalEdgesDensity" -> 1,
  "IsomorphicFibers" -> False,
  RandomSeeding            -> Automatic
}

RandomArcheFibration[ args___ ] /; FreeQ[ { args }, RandomSeeding -> None, { 1 } ] :=
  With[ { result = BlockRandom[
      RandomArcheFibration[ Sequence @@ DeleteCases[ { args }, RandomSeeding -> _ ], RandomSeeding -> None ],
      RandomSeeding -> FirstCase[ { args }, ( RandomSeeding -> seed_ ) :> seed, Automatic ] ] },
    result /; ! MatchQ[ result, HoldPattern[ RandomArcheFibration[ ___, RandomSeeding -> None ] ] ] ]

RandomArcheFibration[ base_Graph, opts : OptionsPattern[] ] /; MemberQ[ Flatten @ { opts }, RandomSeeding -> None ] &&
    ( SubsetQ[ First /@ Options[ RandomArcheFibration ], First /@ Flatten @ { opts } ] &&
    With[ { vertices = OptionValue[ RandomArcheFibration, { opts }, "VerticalVertices" ],
        edges = OptionValue[ RandomArcheFibration, { opts }, "VerticalEdges" ],
        density = OptionValue[ RandomArcheFibration, { opts }, "HorizontalEdgesDensity" ] },
      SimpleGraphQ[ base ] && UndirectedGraphQ[ base ] && ! WeightedGraphQ[ base ] &&
        OptionValue[ RandomArcheFibration, { opts }, "HorizontalEdgesRadius" ] === 1 &&
        MemberQ[ { True, False }, OptionValue[ RandomArcheFibration, { opts }, "IsomorphicFibers" ] ] &&
        ( MatchQ[ vertices, _Integer?Positive ] || MatchQ[ vertices, { lo_Integer?Positive, hi_Integer?Positive } /; lo <= hi ] ) &&
        ( MatchQ[ edges, _Integer?NonNegative ] || MatchQ[ edges, { lo_Integer?NonNegative, hi_Integer?NonNegative } /; lo <= hi ] ) &&
        ( density === All || NumericQ[ density ] && TrueQ[ density > 0 ] ||
          MatchQ[ density, { lo_?NumericQ, hi_?NumericQ } /; 0 < lo <= hi ] ) ] ) :=
  With[ { drawCount = spec |-> If[ IntegerQ[ spec ], spec, RandomInteger[ spec ] ],
      isomorphic = OptionValue[ RandomArcheFibration, { opts }, "IsomorphicFibers" ] },
    { sizes = If[ isomorphic && VertexCount[ base ] > 0,
        ConstantArray[ drawCount @ OptionValue[ RandomArcheFibration, { opts }, "VerticalVertices" ], VertexCount[ base ] ],
        Table[ drawCount @ OptionValue[ RandomArcheFibration, { opts }, "VerticalVertices" ], VertexCount[ base ] ] ] },
    { fibers = AssociationThread[ VertexList[ base ], MapThread[
        { point, count } |-> Table[ { point, index }, { index, count } ], { VertexList[ base ], sizes } ] ] },
    { template = count |-> With[
        { edgeCount = Min[ drawCount @ OptionValue[ RandomArcheFibration, { opts }, "VerticalEdges" ], count ( count - 1 ) / 2 ] },
        If[ edgeCount == 0, { }, EdgeList @ RandomGraph[ { count, edgeCount } ] ] ] },
    { shared = If[ isomorphic && sizes =!= { }, template[ First[ sizes ] ], { } ] },
    { vertical = Catenate @ Map[
        fiber |-> ( UndirectedEdge @@ fiber[[ List @@ # ]] & /@
          If[ isomorphic, shared, template[ Length[ fiber ] ] ] ), Values[ fibers ] ] },
    { horizontal = Catenate @ Map[
        edge |-> With[ { source = Lookup[ fibers, Key[ First[ edge ] ] ], target = Lookup[ fibers, Key[ Last[ edge ] ] ],
            density = Replace[ OptionValue[ RandomArcheFibration, { opts }, "HorizontalEdgesDensity" ], range_List :> RandomReal[ range ] ] },
          { pairs = Tuples[ { Range[ Length[ source ] ], Range[ Length[ target ] ] } ] },
          UndirectedEdge[ source[[ First[ # ] ]], target[[ Last[ # ] ]] ] & /@
            If[ density === All, pairs, Select[ pairs,
              With[ { residue = Mod[ First[ # ] Length[ target ] - Last[ # ] Length[ source ],
                  Length[ source ] Length[ target ] ] },
                residue < density Max[ Length[ source ], Length[ target ] ] ] & ] ] ], EdgeList[ base ] ] },
    { vertices = Catenate[ Values[ fibers ] ] },
    ArcheFiberedGraph[ Graph[ vertices, Join[ vertical, horizontal ] ], AssociationMap[ First, vertices ] ] ]
