Package[ "ProtoGeometry`" ]

(* ProtoGeometry` :: EuclideanProtoGeometry :: ProtoScene *)

PackageScope[ sceneAssertionRules ]
PackageScope[ resolveExpression ]
PackageScope[ extractBranches ]
PackageScope[ capBranches ]
PackageScope[ applySelectOption ]
PackageScope[ constructionPatternQ ]
PackageScope[ selectContext ]
PackageScope[ pointQ ]
PackageScope[ closedWalkQ ]
PackageScope[ positionSpelledQ ]
PackageScope[ walkSequence ]
PackageScope[ walkRealisations ]
PackageScope[ closeWalk ]
PackageScope[ dagGeodesics ]
PackageScope[ walkVertexSet ]
PackageScope[ protoSpread ]
PackageScope[ vertexSet ]
PackageScope[ protoVertexSet ]
PackageScope[ polylineToVertexSeq ]
PackageScope[ embeddingClosestCycles ]
PackageScope[ EmbeddingCircleDistance ]
PackageScope[ resolveEmbeddingCoords ]

sceneAssertionRules[ graph_ ] :=
  { ProtoDistance[ x_, y_, opts___Rule ] :> ProtoDistance[ graph, x, y, opts ],
    ProtoMeasurement[ object_, property_ ] :> ProtoMeasurement[ graph, object, property ],
    assertion_ProtoGeometricAssertion :> ProtoGeometricTest[ graph, assertion ],
    ProtoWalkQ[ w_ ]             :> ProtoWalkQ[ graph, w ],
    ProtoSegmentQ[ s_ ]          :> ProtoSegmentQ[ graph, s ],
    ProtoShellQ[ vs_ ]           :> ProtoShellQ[ graph, vs ],
    ProtoBallQ[ vs_ ]            :> ProtoBallQ[ graph, vs ],
    ProtoPlaneQ[ h_, p1_, p2_ ]  :> ProtoPlaneQ[ graph, h, p1, p2 ],
    ProtoCircleQ[ c_ ]           :> ProtoCircleQ[ graph, c ],
    ProtoInfiniteLineQ[ s_ ]             :> ProtoInfiniteLineQ[ graph, s ],
    ProtoHalfLineQ[ s_ ] :> ProtoHalfLineQ[ graph, s ],
    ProtoParallelQ[ l1_, l2_ ]   :> ProtoParallelQ[ graph, l1, l2 ],
    ProtoIntersectQ[ s1_, s2_ ]  :> IntersectingQ[ s1, s2 ],
    ProtoRegularPolygonQ[ c_, as_ ] :> ProtoRegularPolygonQ[ graph, c, as ],
    ProtoMemberQ[ obj_, vs_ ]    :> ProtoMemberQ[ graph, obj, vs ] }

resolveExpression[ expr_, bindings_Association, graph_Graph ] :=
  Which[
    KeyExistsQ[ bindings, expr ], Lookup[ bindings, Key[ expr ] ],
    VertexQ[ graph, expr ] || AtomQ[ expr ] || GraphQ[ expr ] || MatchQ[ expr, _Function ], expr,
    True, Replace[ Map[ part |-> resolveExpression[ part, bindings, graph ], expr ], sceneAssertionRules[ graph ] ] ]

undecidableAssertions[ assertions_List ] :=
  With[ { decidable = Alternatives @@ Keys @ sceneAssertionRules[ Null ] },
    DeleteDuplicates @ Cases[ assertions,
      token : head_Symbol[ ___ ] /;
        StringMatchQ[ SymbolName[ head ], "Proto" ~~ ___ ~~ "Q" ] &&
          ! MatchQ[ token, decidable ],
      { 0, Infinity } ] ]

extractBranches[ opts_List ] :=
  Lookup[ Association @ opts, "Branches", All ]

constructionPatternQ[ objects_List, h_ ] :=
  MatchQ[ h, ( key_ == rhs_ ) /;
    ( AnyTrue[ objects, object |-> object === key ] ||
      ( ListQ[ key ] && key =!= { } && AllTrue[ key, target |-> AnyTrue[ objects, object |-> object === target ] ] &&
        ! MatchQ[ rhs, _ProtoMidpoint | _ProtoRegionNearest ] ) ) &&
    MatchQ[ rhs, ( ProtoPoint | ProtoSegment | ProtoHalfLine | ProtoInfiniteLine |
      ProtoCircle | ProtoCircleThrough | ProtoArc | ProtoRegularPolygon | ProtoPlane | ProtoBall | ProtoShell | ProtoSphere |
      ProtoTube | ProtoCylinder | ProtoCone | ProtoSolidOfRevolution | ProtoBallHull | ProtoConvexHull | ProtoQuadric |
      ProtoWalk | ProtoGeodesic | ProtoEllipse | ProtoIntersection | ProtoUnion |
      ProtoMidpoint | ProtoPerpendicularBisector | ProtoEquidistantSet | ProtoRegionNearest )[ ___ ] ] ]

capBranches[ paths_List, All ]              :=
  paths
capBranches[ paths_List, n_Integer ]        :=
  Take[ paths, UpTo[ n ] ]
capBranches[ paths_List, UpTo[ n_Integer ] ] :=
  Take[ paths, UpTo[ n ] ]
capBranches[ other_, _ ]                    :=
  other

applySelectOption[ _Graph, paths_, None, _, _ ] :=
  paths
applySelectOption[ graph_Graph, paths_, list_List, cyclic_, ctx_ ] :=
  Fold[ applySelectOption[ graph, #1, #2, cyclic, ctx ] &, paths, list ]
applySelectOption[ graph_Graph, paths_, "EmbeddingClosest", True,  ctx_ ] :=
  embeddingClosestCycles[ graph, paths, ctx[ "Center" ], ctx[ "Radius" ] ]
applySelectOption[ graph_Graph, paths_, "EmbeddingClosest", False, KeyValuePattern[ "Endpoints" -> { p_, q_ } ] ] :=
  EmbeddingClosest[ graph, paths,
    Line @ resolveEmbeddingCoords[ graph, Automatic ][[ VertexIndex[ graph, # ] & /@ { p, q } ]] ]
applySelectOption[ graph_Graph, paths_, name_String, True,  _ ] :=
  SelectProtoWalk[ graph, paths, All, "From" -> selectFromName[ name ], "Cyclic" -> True, RandomSeeding -> None ]
applySelectOption[ graph_Graph, paths_, name_String, False, _ ] :=
  SelectProtoWalk[ graph, paths, All, "From" -> selectFromName[ name ], RandomSeeding -> None ]

selectFromName[ "Central"    ] :=
  "Center"
selectFromName[ "Peripheral" ] :=
  "Periphery"
selectFromName[ name_String  ] :=
  name

selectContext[ _Graph, ProtoCircleThrough[ _, ProtoCircle[ center_, band_ ] ] ] :=
  <| "Center" -> center, "Radius" -> Mean @ Flatten[ { band } ] |>

selectContext[ _Graph, ( ProtoCircle | ProtoShell | ProtoSphere )[ c_, rs_, ___ ] ] :=
  <| "Center" -> c, "Radius" -> Mean @ Flatten @ { rs } |>

selectContext[ graph_Graph, ProtoArc[ c_, { p_, ___, p_ } | { p_ }, opts___Rule ] ] :=
  With[ { r = GraphDistance[ graph, c, p ],
          delta = Replace[ Lookup[ { opts }, "RadiusDelta", 0 ], d : Except[ _List ] :> { 0, d } ] },
    <| "Center" -> c, "Radius" -> Mean @ { Max[ 1, r - First @ delta ], r + Last @ delta } |> ]

selectContext[ _Graph, ProtoArc[ _, pts_List, ___ ] ] :=
  <| "Endpoints" -> { First @ pts, Last @ pts } |>

selectContext[ _Graph, ProtoInfiniteLine[ path_List, ___ ] ] :=
  <| "Endpoints" -> { First @ path, Last @ path } |>

selectContext[ _Graph, ( ProtoSegment | ProtoHalfLine | ProtoInfiniteLine | ProtoPlane )[ p1_, p2_, ___ ] ] :=
  <| "Endpoints" -> { p1, p2 } |>

selectContext[ _, _ ] :=
  <| |>

Options[ ProtoDistance ] = { "Aggregation" -> Min }

ProtoDistance[ graph_Graph, p_, q_, opts : OptionsPattern[] ] /;
    SubsetQ[ { "Aggregation" }, First /@ { opts } ] :=
  With[ { densities = Map[ object |-> Which[
      VertexQ[ graph, object ], <| object -> 1 |>,
      GraphQ[ object ] && AllTrue[ VertexList[ object ], vertex |-> VertexQ[ graph, vertex ] ], Counts[ VertexList[ object ] ],
      MatchQ[ object, _List | _Association | _Graph | _ProtoMidpoint | _ProtoPerpendicularBisector | _ProtoEquidistantSet | _ProtoRegionNearest ],
        ProtoMeasurement[ graph, object, "VertexDensity" ],
      True, Quiet[ ProtoMeasurement[ graph, object, "VertexDensity" ] ] ], { p, q } ] },
    With[ { vertices = VertexList[ graph ] },
      { indices = AssociationThread[ vertices, Range[ Length[ vertices ] ] ],
        indexedGraph = VertexReplace[ graph, Thread[ vertices -> Range[ Length[ vertices ] ] ] ],
        supports = Keys /@ Map[ density |-> Select[ density, value |-> value != 0 ], densities ] },
      If[ MemberQ[ supports, { } ], Infinity,
        OptionValue[ "Aggregation" ] @ Flatten @ Outer[
          { source, target } |-> GraphDistance[ indexedGraph, Lookup[ indices, Key[ source ] ], Lookup[ indices, Key[ target ] ] ],
          supports[[ 1 ]], supports[[ 2 ]], 1 ] ] ] /;
      AllTrue[ densities, density |-> AssociationQ[ density ] && AllTrue[ Values[ density ], NumericQ ] &&
        AllTrue[ Keys[ density ], vertex |-> VertexQ[ graph, vertex ] ] ] ]

$protoRealisationPattern = _List | _Association | _Graph

ProtoIntersection[ graph_Graph, args__ ] /; AllTrue[ { args }, MatchQ[ $protoRealisationPattern ] ] :=
  With[ { densities = ProtoMeasurement[ graph, #, "VertexDensity" ] & /@ { args } },
    Intersection @@ Keys @ densities /;
      AllTrue[ densities, density |-> AssociationQ[ density ] && AllTrue[ Keys @ density, vertex |-> VertexQ[ graph, vertex ] ] ] ]

ProtoUnion[ graph_Graph, args__ ] /; AllTrue[ { args }, MatchQ[ $protoRealisationPattern ] ] :=
  With[ { densities = ProtoMeasurement[ graph, #, "VertexDensity" ] & /@ { args } },
    Union @@ Keys @ densities /;
      AllTrue[ densities, density |-> AssociationQ[ density ] && AllTrue[ Keys @ density, vertex |-> VertexQ[ graph, vertex ] ] ] ]

ProtoScene[ graph_Graph, objects_List, hypotheses_List ] :=
  With[ { scene = ProtoScene[ objects, hypotheses ] },
    ProtoScene[ Append[ First[ scene ], "Substrate" -> graph ] ] /;
      MatchQ[ scene, ProtoScene[ _Association ] ] ]

validSceneHypothesesQ[ objects_List, hypotheses_List ] :=
  With[ { entries = Join[ DeleteCases[ hypotheses, _ProtoSceneStep ],
      Catenate[ First /@ Cases[ hypotheses, _ProtoSceneStep ] ] ] },
    DuplicateFreeQ[ Flatten[ First /@ Select[ entries, constructionPatternQ[ objects, # ] & ], 1 ] ] &&
      undecidableAssertions[ Select[ entries, ! constructionPatternQ[ objects, # ] & ] ] === { } ]

ProtoScene[ objects_List, hypotheses_List ] /;
    MemberQ[ hypotheses, _ProtoSceneStep ] && validSceneHypothesesQ[ objects, hypotheses ] :=
  With[ { gSteps = Replace[
      Select[ hypotheses, MatchQ[ #, _ProtoSceneStep ] || constructionPatternQ[ objects, # ] & ],
      construction : Except[ _ProtoSceneStep ] :> ProtoSceneStep[ { construction } ], { 1 } ] },
    { perStep = Map[
        gStep |-> With[ { hyps = gStep[[ 1 ]] },
          <| "Constructions" -> Association @ Cases[ hyps,
                ( key_ == rhs_ ) /; constructionPatternQ[ objects, key == rhs ] :> ( key -> rhs ) ],
             "Assertions" -> Select[ hyps, ! constructionPatternQ[ objects, # ] & ],
             "Label"      -> If[ Length @ gStep >= 2, gStep[[ 2 ]], None ] |> ],
        gSteps ] },
    { constructions = Join @@ ( #[ "Constructions" ] & /@ perStep ),
      steps         = Flatten[ If[ ListQ @ #, #, { # } ] & /@ Keys @ #[ "Constructions" ] ] & /@ perStep,
      labels        = #[ "Label" ] & /@ perStep,
      assertions    = Join[
        Select[ hypotheses, h |-> ! MatchQ[ h, _ProtoSceneStep ] && ! constructionPatternQ[ objects, h ] ],
        Flatten[ #[ "Assertions" ] & /@ perStep ] ] },
    ProtoScene[ <|
      "Objects"         -> objects,
      "Hypotheses"      -> hypotheses,
      "Constructions"   -> constructions,
      "Assertions"      -> assertions,
      "DependencyGraph" -> None,
      "Steps"           -> steps,
      "Labels"          -> labels,
      "ManualSteps"     -> True
    |> ] ]

ProtoScene[ objects_List, hypotheses_List ] /;
    FreeQ[ hypotheses, _ProtoSceneStep, { 1 } ] && validSceneHypothesesQ[ objects, hypotheses ] :=
  With[ {
      constructions = Association @ Cases[ hypotheses,
        ( key_ == rhs_ ) /; constructionPatternQ[ objects, key == rhs ] :> ( key -> rhs ) ],
      assertions = Select[ hypotheses, ! constructionPatternQ[ objects, # ] & ] },
    { dag = Graph[ objects,
        Flatten @ KeyValueMap[
          { key, rhs } |-> With[ {
              deps    = Intersection[ Cases[ rhs, Alternatives @@ objects, Infinity ], objects ],
              targets = If[ ListQ @ key, key, { key } ] },
            DirectedEdge[ #1, #2 ] & @@@ Tuples[ { deps, targets } ] ],
          constructions ],
        DirectedEdges -> True ] },
    { steps = First @ NestWhile[
        Apply[ { done, remaining } |->
          With[ { current = Select[ remaining, v |-> VertexInDegree[ Subgraph[ dag, remaining ], v ] == 0 ] },
            { Append[ done, If[ current === { }, remaining, current ] ],
              If[ current === { }, { }, Complement[ remaining, current ] ] } ] ],
        { { }, VertexList @ dag },
        state |-> Last @ state =!= { } ] },
    ProtoScene[ <|
      "Objects"         -> objects,
      "Hypotheses"      -> hypotheses,
      "Constructions"   -> constructions,
      "Assertions"      -> assertions,
      "DependencyGraph" -> dag,
      "Steps"           -> steps,
      "Labels"          -> ConstantArray[ None, Length @ steps ],
      "ManualSteps"     -> False
    |> ] ]

ProtoScene[ data_Association ][ "Parameters" ] :=
  With[ { bindings = Lookup[ data, "Bindings", <| |> ] },
    Map[ object |-> If[ KeyExistsQ[ bindings, object ], object -> bindings[ object ], object ],
      If[ KeyExistsQ[ data, "Bindings" ], Select[ data[ "Objects" ], KeyExistsQ[ bindings, # ] & ], data[ "Objects" ] ] ] ]

ProtoScene[ data_Association ][ "Properties" ] :=
  Sort @ DeleteDuplicates @ Join[ Keys[ data ], { "Parameters", "Properties" },
    If[ KeyExistsQ[ data, "Bindings" ] && KeyExistsQ[ data, "Substrate" ], { "Graphics" }, { } ] ]

ProtoScene[ data_Association ][ "Graphics", opts : OptionsPattern[ ProtoScenePlot ] ] /;
    KeyExistsQ[ data, "Bindings" ] && KeyExistsQ[ data, "Substrate" ] :=
  ProtoScenePlot[ ProtoScene[ data ], opts ]

ProtoScene[ data_Association ][ prop_String ] /; KeyExistsQ[ data, prop ] :=
  data[ prop ]

ProtoSceneInstance[ ProtoScene[ data_Association ], objects_ ] /; KeyExistsQ[ data, "Bindings" ] :=
  ProtoSceneInstance[ data[ "Bindings" ], objects ]

ProtoSceneInstance[ inst_ProtoSceneInstance, sym_ ] /; ! ListQ[ sym ] :=
  inst[[ 1 ]][ sym ]

ProtoSceneInstance[ inst_ProtoSceneInstance, syms_List ] :=
  inst[[ 1 ]] /@ syms

ProtoSceneInstance[ bindings_Association, sym_ ] /; ! ListQ[ sym ] :=
  bindings[ sym ]

ProtoSceneInstance[ bindings_Association, syms_List ] :=
  bindings /@ syms

Options[ RandomProtoSceneInstance ] = { "NextVertexFunction" -> Automatic, "Steps" -> All, RandomSeeding -> Automatic }

RandomProtoSceneInstance[ scene : ProtoScene[ data_Association ],
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic,
    init : _Association : <| |>, opts : OptionsPattern[] ] /; MatchQ[ Lookup[ data, "Substrate", None ], _Graph ] :=
  With[ { result = RandomProtoSceneInstance[ scene, data[ "Substrate" ], count,
      Join[ Lookup[ data, "Bindings", <| |> ], init ], opts ] },
    Replace[ result, instance_ProtoSceneInstance :>
      ProtoScene[ Append[ data, "Bindings" -> First[ instance ] ] ], { 0, 1 } ] /;
      MatchQ[ result, _ProtoSceneInstance | { ___ProtoSceneInstance } ] ]

(* A fixed object specifies a member, not the particular representative chosen
   by the enumerator. Branch and selection options still restrict that family. *)
sceneSameMemberQ[ _ProtoCircle | _ProtoCircleThrough, a_List, b_List ] :=
  Length[ a ] == Length[ b ] && a =!= { } &&
    With[ { start = FirstPosition[ b, Verbatim[ First @ a ], Missing[], { 1 }, Heads -> False ] },
      ListQ[ start ] && With[ { rotated = RotateLeft[ b, First[ start ] - 1 ] },
        a === rotated || a === RotateRight[ Reverse @ rotated ] ] ]

sceneSameMemberQ[ _ProtoBall | _ProtoShell | _ProtoTube | _ProtoCylinder | _ProtoCone |
    _ProtoSolidOfRevolution | _ProtoBallHull | _ProtoConvexHull | _ProtoQuadric |
    _ProtoIntersection | _ProtoUnion | _ProtoPerpendicularBisector | _ProtoEquidistantSet,
    a_List, b_List ] :=
  Union[ a ] === Union[ b ]

sceneSameMemberQ[ _, a_, b_ ] := a === b

sceneFixedMemberQ[ graph_, token_, value_, pool_ ] :=
  Module[ { result, members },
    If[ VertexQ[ graph, token ], Return[ token === value ] ];
    If[ FreeQ[ token, ( "Select" | "Branches" ) -> _, { 1 } ] &&
        MatchQ[ token, _ProtoSegment | _ProtoHalfLine | _ProtoInfiniteLine |
          _ProtoBall | _ProtoShell | _ProtoTube | _ProtoCylinder | _ProtoCone |
          _ProtoSolidOfRevolution | _ProtoBallHull | _ProtoConvexHull | _ProtoQuadric |
          _ProtoPerpendicularBisector | _ProtoEquidistantSet | _ProtoMidpoint | _ProtoRegionNearest ],
      result = ProtoMemberQ[ graph, token, value ];
      If[ BooleanQ[ result ], Return[ result ] ] ];
    members = pool[ token ];
    If[ ! ListQ[ members ], Throw[ "UnsupportedConstruction", "UnsupportedConstruction" ] ];
    AnyTrue[ members, member |-> sceneSameMemberQ[ token, value, member ] ] ]

RandomProtoSceneInstance[ scene : ProtoScene[ _Association ], graph_Graph,
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic,
    init : _Association : <| |>, opts : OptionsPattern[] ] :=
  With[ { result = BlockRandom[ Catch[
    If[ AnyTrue[ scene[ "Assertions" ], assertion |-> MatchQ[ assertion,
        ( target_ == rhs_ ) /; ( AnyTrue[ scene[ "Objects" ], object |-> object === target ] ||
          ( ListQ[ target ] && target =!= { } && AllTrue[ target,
            slot |-> AnyTrue[ scene[ "Objects" ], object |-> object === slot ] ] ) ) &&
          ! AtomQ[ rhs ] && ! VertexQ[ graph, rhs ] && ( Context @@ { Head[ rhs ] } ) =!= "System`" &&
          ! MatchQ[ rhs, _ProtoDistance | _ProtoMeasurement ] ] ],
      Throw[ "UnsupportedConstruction", "UnsupportedConstruction" ] ];
    With[ { cap = Replace[ count, { All -> Infinity, Automatic -> 1, UpTo[ n_ ] :> n } ],
          objects = scene[ "Objects" ], constructions = scene[ "Constructions" ],
          steps = Replace[ OptionValue[ "Steps" ], n_Integer :> UpTo[ n ] ],
          nextFunction = Replace[ OptionValue[ "NextVertexFunction" ], {
            Automatic -> If[ count === All, Identity, RandomSample ],
            RandomChoice :> If[ count === All, Throw[ "UnsupportedConstruction", "UnsupportedConstruction" ], RandomChoice ] } ] },
    { pool = expression |-> With[ { settings = Cases[ expression, _Rule ],
        token = DeleteCases[ expression, ( "Select" | "Branches" ) -> _ ] },
      { members = Which[
          VertexQ[ graph, token ], { token },
          ListQ[ token ] && SubsetQ[ VertexList @ graph, token ], token,
          AssociationQ[ token ] && SubsetQ[ VertexList @ graph, Keys @ token ], Keys @ token,
          True, Replace[ token, {
        token_ProtoPoint :> RandomProtoPoint[ graph, token, All, RandomSeeding -> None ],
        token_ProtoMidpoint :> RandomProtoMidpoint[ graph, token, All, RandomSeeding -> None ],
        token : _ProtoPerpendicularBisector | _ProtoEquidistantSet :> With[ { density = ProtoMeasurement[ graph, token, "VertexDensity" ] },
          { Keys[ density ] } /; AssociationQ[ density ] ],
        token_ProtoRegionNearest :> RandomProtoRegionNearest[ graph, token, All, RandomSeeding -> None ],
        token_ProtoSegment :> RandomProtoSegment[ graph, token, All, RandomSeeding -> None ],
        token_ProtoHalfLine :> RandomProtoHalfLine[ graph, token, All, RandomSeeding -> None ],
        token_ProtoInfiniteLine :> RandomProtoInfiniteLine[ graph, token, All, RandomSeeding -> None ],
        token_ProtoCircle :> RandomProtoCircle[ graph, token, All, RandomSeeding -> None ],
        token_ProtoCircleThrough :> RandomProtoCircleThrough[ graph, token, All, RandomSeeding -> None ],
        token_ProtoArc :> RandomProtoArc[ graph, token, All, RandomSeeding -> None ],
        token_ProtoRegularPolygon :> RandomProtoRegularPolygon[ graph, token, All, RandomSeeding -> None ],
        token_ProtoPlane :> RandomProtoPlane[ graph, token, All, RandomSeeding -> None ],
        token_ProtoBall :> { Keys @ ProtoMeasurement[ graph, token, "VertexDensity" ] },
        token_ProtoShell :> { Keys @ ProtoMeasurement[ graph, token, "VertexDensity" ] },
        token_ProtoSphere :> RandomProtoSphere[ graph, token, All, RandomSeeding -> None ],
        token_ProtoTube :> { Keys @ ProtoMeasurement[ graph, token, "VertexDensity" ] },
        token_ProtoCylinder :> { Keys @ ProtoMeasurement[ graph, token, "VertexDensity" ] },
        token_ProtoCone :> { Keys @ ProtoMeasurement[ graph, token, "VertexDensity" ] },
        token_ProtoSolidOfRevolution :> { Keys @ ProtoMeasurement[ graph, token, "VertexDensity" ] },
        token_ProtoBallHull :> { Keys @ ProtoMeasurement[ graph, token, "VertexDensity" ] },
        token_ProtoConvexHull :> { Keys @ ProtoMeasurement[ graph, token, "VertexDensity" ] },
        token_ProtoQuadric :> { Keys @ ProtoMeasurement[ graph, token, "VertexDensity" ] },
        token_ProtoWalk :> RandomProtoWalk[ graph, token, All, RandomSeeding -> None ],
        token_ProtoGeodesic :> RandomProtoGeodesic[ graph, token, All, RandomSeeding -> None ],
        token_ProtoEllipse :> RandomProtoEllipse[ graph, token, All, RandomSeeding -> None ],
        token_ProtoIntersection :> { Keys @ ProtoMeasurement[ graph, token, "VertexDensity" ] },
        token_ProtoUnion :> { Keys @ ProtoMeasurement[ graph, token, "VertexDensity" ] } } ] ] },
      If[ ListQ[ members ],
        capBranches[ applySelectOption[ graph, members, Lookup[ settings, "Select", None ],
          MatchQ[ token, ( ProtoCircle | ProtoCircleThrough | ProtoRegularPolygon )[ __ ] | ProtoArc[ _, { p_, ___, p_ } | { _ }, ___ ] ],
          selectContext[ graph, token ] ], Lookup[ settings, "Branches", All ] ], members ] ] },
    { activeSteps = Take[ scene[ "Steps" ], steps ] },
    { keys = Catenate @ Map[
        step |-> With[ { tuples = Select[ Select[ Keys @ constructions, ListQ ], ContainsAny[ #, step ] & ] },
          Join[ Select[ Complement[ step, Flatten @ tuples ], KeyExistsQ[ constructions, # ] & ], tuples ] ],
        activeSteps ],
      missingParameters = Complement[ objects, Flatten[ Keys[ constructions ], 1 ], Keys[ init ] ],
      assertions = Map[ assertion |-> { assertion, Select[ objects, object |->
          AnyTrue[ Position[ assertion, part_ /; part === object, { 0, Infinity }, Heads -> False ],
            position |-> AllTrue[ Range[ 0, Length[ position ] - 1 ],
              depth |-> ! VertexQ[ graph, Extract[ assertion, Take[ position, depth ] ] ] ] ] ] },
        scene[ "Assertions" ] ] },
    { instances = Keys @ Last @ NestWhile[
        Apply[ { stack, found } |-> With[ { bindings = stack[[ 1, 1 ]], index = stack[[ 1, 2 ]] },
          Which[
            cap === 0,
              { { }, found },
            With[ { evaluated = Map[ assertion |-> If[ SubsetQ[ Keys @ bindings, Last @ assertion ],
                resolveExpression[ First @ assertion, bindings, graph ], True ], assertions ] },
              Which[
                MemberQ[ evaluated, False ], True,
                AllTrue[ evaluated, TrueQ ], False,
                True, Throw[ "UnsupportedConstruction", "UnsupportedConstruction" ] ] ],
              { Rest @ stack, found },
            index > Length @ keys,
              { Rest @ stack, Append[ found, ProtoSceneInstance[ bindings ] -> Null ] },
            True,
              With[ { key = keys[[ index ]] },
                { targets = If[ ListQ @ key, key, { key } ] },
                { token = resolveExpression[ constructions[ key ], bindings, graph ] },
                { candidates = If[ ! ListQ[ key ] && KeyExistsQ[ bindings, key ],
                    If[ sceneFixedMemberQ[ graph, token, bindings[ key ], pool ], { bindings }, { } ],
                    With[ { members = pool[ token ] },
                      Which[
                        ! ListQ[ members ], Throw[ "UnsupportedConstruction", "UnsupportedConstruction" ],
                        ! ListQ[ key ], Append[ bindings, key -> # ] & /@ members,
                        True, With[ { fixed = Intersection[ targets, Keys @ bindings ],
                            tuples = Select[ members, ListQ[ # ] && Length[ # ] == Length[ key ] & ] },
                          Join[ bindings, # ] & /@ Select[ AssociationThread[ key, # ] & /@ tuples,
                            extension |-> AllTrue[ fixed, target |-> extension[ target ] === bindings[ target ] ] ] ] ] ] ] },
                { next = Which[
                    candidates === { }, { },
                    AllTrue[ targets, KeyExistsQ[ bindings, # ] & ], { bindings },
                    True, Replace[ nextFunction @ candidates, binding_Association :> { binding } ] ] },
                { Join[ { #, index + 1 } & /@ next, Rest @ stack ], found } ] ] ] ],
        { If[ activeSteps === scene[ "Steps" ] && missingParameters =!= { }, { }, { { init, 1 } } ], <| |> },
        state |-> First @ state =!= { } && Length[ Last @ state ] < cap ] },
    Switch[ count,
      Automatic, First[ instances, { } ],
      _Integer, If[ Length @ instances < count, { }, instances ],
      _, instances ] ], "UnsupportedConstruction" ], RandomSeeding -> OptionValue[ RandomSeeding ] ] },
    result /; result =!= "UnsupportedConstruction" ]

pointQ[ graph_Graph, x_ ] :=
  VertexQ[ graph, x ]

closedWalkQ[ w_Graph ] :=
  ! LoopFreeGraphQ[ w ] || ! AcyclicGraphQ[ w ]

positionSpelledQ[ w_Graph ] :=
  AllTrue[ VertexList @ w, MatchQ[ { _Integer, _ } ] ] &&
  Sort[ First /@ VertexList @ w ] === Range @ VertexCount @ w

walkSequence[ w_Graph ] :=
  Which[
    positionSpelledQ @ w, Last /@ SortBy[ VertexList @ w, First ],
    EdgeCount[ w ] == 0,  VertexList @ w,
    True,
      With[ { start = SelectFirst[ VertexList @ w,
                If[ DirectedGraphQ @ w, VertexInDegree[ w, # ] == 0, VertexDegree[ w, # ] == 1 ] &,
                First @ VertexList @ w ],
              nextOf = If[ DirectedGraphQ @ w,
                { u, prev } |-> First[ VertexOutComponent[ w, { u }, { 1 } ], None ],
                { u, prev } |-> First[ DeleteCases[ AdjacencyList[ w, u ], prev ], None ] ] },
        { seq = TakeWhile[
            First /@ NestWhileList[ { nextOf @@ #, First @ # } &, { start, None }, First @ # =!= None &, 1, VertexCount @ w ],
            # =!= None & ] },
        If[ closedWalkQ @ w, Most @ seq, seq ] ] ]

walkRealisations[ w_Graph ] :=
  Which[
    closedWalkQ @ w,      { closeWalk @ walkSequence @ w },
    positionSpelledQ @ w, Map[ Last, dagGeodesics @ w, { 2 } ],
    DirectedGraphQ @ w,   dagGeodesics @ w,
    True,                 { walkSequence @ w } ]

closeWalk[ cycle_List ] :=
  If[ First[ cycle ] === Last[ cycle ], cycle, Append[ cycle, First[ cycle ] ] ]

dagGeodesics[ dag_Graph ] :=
  Which[
    VertexCount[ dag ] == 0, { },
    EdgeCount[ dag ] == 0,   List /@ VertexList[ dag ],
    True,
      With[ { srcs = Select[ VertexList[ dag ], VertexInDegree[ dag, # ] == 0 & ],
              snks = Select[ VertexList[ dag ], VertexOutDegree[ dag, # ] == 0 & ] },
        DeleteDuplicates @ Catenate @ Catenate @
          Table[ FindPath[ dag, s, t, Infinity, All ], { s, srcs }, { t, snks } ] ] ]

walkVertexSet[ w_Graph ] :=
  Sort @ DeleteDuplicates @ If[ positionSpelledQ @ w, Last /@ VertexList @ w, VertexList @ w ]

protoSpread[ fam_Association ]       :=
  Keys @ fam
protoSpread[ w_Graph ]               :=
  walkRealisations @ w
protoSpread[ ws : { __Graph } ]      :=
  Catenate[ walkRealisations /@ ws ]
protoSpread[ { } ]                   :=
  { }
protoSpread[ other_ ]                :=
  { other }

vertexSet[ vs_List ] :=
  Sort @ DeleteDuplicates @ vs

protoVertexSet[ fam_Association ]  :=
  Keys @ fam
protoVertexSet[ w_Graph ]          :=
  walkVertexSet @ w
protoVertexSet[ ws : { __Graph } ] :=
  Union @@ ( walkVertexSet /@ ws )
protoVertexSet[ { } ]              :=
  { }
protoVertexSet[ sets : { __List } ] :=
  Union @@ ( protoVertexSet /@ sets )
protoVertexSet[ list_List ]        :=
  vertexSet @ list
protoVertexSet[ v_ ]               :=
  { v }

protoVertexSet[ graph_Graph, x_ ]  :=
  Keys @ ProtoMeasurement[ graph, x, "VertexDensity" ]

polylineToVertexSeq[ { } ] :=
  { }
polylineToVertexSeq[ legs : { __Graph } ] :=
  Fold[ Join[ #1, Rest @ walkSequence @ #2 ] &, walkSequence @ First @ legs, Rest @ legs ]

embeddingClosestCycles[ graph_Graph, cycles_List, center_, radius_ ] /; Length[ cycles ] <= 1 :=
  cycles

embeddingClosestCycles[ graph_Graph, cycles_List, center_, radius_ ] :=
  With[ { coords = resolveEmbeddingCoords[ graph, Automatic ],
          vertexIndex = AssociationThread[ VertexList[ graph ], Range @ VertexCount[ graph ] ] },
    { centerIdx = vertexIndex[ center ] },
    MinimalBy[ cycles,
      cycle |-> EmbeddingCircleDistance[ coords, Lookup[ vertexIndex, cycle ], centerIdx, radius ] ]
  ]

EmbeddingCircleDistance[ coords_List, cycle_List, centerIdx_Integer, radius_ ] /; Length[ cycle ] >= 3 :=
  With[ { centerPt = coords[[ centerIdx ]], cyclePts = coords[[ cycle ]] },
    { nPts = Max[ 64, 4 * Length[ cycle ] ] },
    { circlePoints = Table[
        centerPt + radius * { Cos[ t ], Sin[ t ] },
        { t, 0, 2 Pi - 2 Pi / nPts, 2 Pi / nPts } ] },
    RegionHausdorffDistance[
      Line[ Append[ cyclePts, First[ cyclePts ] ] ],
      Line[ Append[ circlePoints, First[ circlePoints ] ] ] ]
  ]

EmbeddingCircleDistance[ _List, cycle_List, _Integer, _ ] /; Length[ cycle ] < 3 :=
  Infinity

resolveEmbeddingCoords[ graph_Graph, Automatic ] :=
  GraphEmbedding[ Graph[ graph, GraphLayout -> "SpringEmbedding" ] ]
resolveEmbeddingCoords[ _, coords_List ] :=
  coords
