Package[ "ProtoGeometry`" ]

(* ProtoGeometry` :: ProtoFiberBundles :: ProtoSection *)

ProtoSectionQ[ fib : _[ _Graph, __ ], ProtoSection[ section_Association ] ] /;
    AssociationQ[ ProtoProjection @ fib ] && GraphQ[ ProtoBaseSpace @ fib ] :=
  With[ { projection = ProtoProjection @ fib },
    AllTrue[ Normal @ section,
      binding |-> KeyExistsQ[ projection, Last @ binding ] && Lookup[ projection, Key @ Last @ binding ] === First @ binding ] ]

ProtoSectionQ[ fib : _[ _Graph, __ ], sections_List ] /;
    AssociationQ[ ProtoProjection @ fib ] && GraphQ[ ProtoBaseSpace @ fib ] :=
  sections =!= { } && And @@ ( ProtoSectionQ[ fib, # ] & /@ sections )

ProtoContinuousSectionQ[ fib : _[ _Graph, __ ], section : ProtoSection[ values_Association ] ] /;
    AssociationQ[ ProtoProjection @ fib ] && GraphQ[ ProtoBaseSpace @ fib ] :=
  With[ { total = ProtoTotalSpace @ fib },
    { positions = AssociationThread[ VertexList @ total, Range @ VertexCount @ total ], indexed = IndexGraph @ total },
    ProtoSectionQ[ fib, section ] &&
      AllTrue[ Select[ EdgeList @ ProtoBaseSpace @ fib, edge |-> AllTrue[ List @@ edge, KeyExistsQ[ values, # ] & ] ],
        EdgeQ[ indexed, UndirectedEdge @@ Lookup[ positions, Key /@ Lookup[ values, Key /@ List @@ # ] ] ] & ] ]

ProtoContinuousSectionQ[ fib : _[ _Graph, __ ], sections_List ] /;
    AssociationQ[ ProtoProjection @ fib ] && GraphQ[ ProtoBaseSpace @ fib ] :=
  sections =!= { } && And @@ ( ProtoContinuousSectionQ[ fib, # ] & /@ sections )

ProtoParallelSectionQ[ fib : _[ _Graph, __ ], connection_ProtoConnection, section : ProtoSection[ values_Association ] ] /;
    AssociationQ[ ProtoProjection @ fib ] && GraphQ[ ProtoBaseSpace @ fib ] &&
    TrueQ[ ProtoConnectionQ[ fib, connection ] ] :=
  ProtoSectionQ[ fib, section ] &&
    AllTrue[ Select[ EdgeList @ ProtoBaseSpace @ fib, edge |-> AllTrue[ List @@ edge, KeyExistsQ[ values, # ] & ] ],
      edge |-> Lookup[ ProtoParallelTransport[ fib, connection, List @@ edge ], Key @ Lookup[ values, Key @ First @ edge ] ] ===
        Lookup[ values, Key @ Last @ edge ] ]

ProtoParallelSectionQ[ fib : _[ _Graph, __ ], connection_ProtoConnection, sections_List ] /;
    AssociationQ[ ProtoProjection @ fib ] && GraphQ[ ProtoBaseSpace @ fib ] &&
    TrueQ[ ProtoConnectionQ[ fib, connection ] ] :=
  sections =!= { } && And @@ ( ProtoParallelSectionQ[ fib, connection, # ] & /@ sections )

Options[ RandomProtoSection ] = { Properties -> { }, "NextVertexFunction" -> Automatic, RandomSeeding -> Automatic }

RandomProtoSection[ args___ ] /; FreeQ[ { args }, RandomSeeding -> None, { 1 } ] :=
  With[ { result = BlockRandom[
      RandomProtoSection[ Sequence @@ DeleteCases[ { args }, RandomSeeding -> _ ], RandomSeeding -> None ],
      RandomSeeding -> FirstCase[ { args }, ( RandomSeeding -> seed_ ) :> seed, Automatic ] ] },
    result /; ! MatchQ[ result, HoldPattern[ RandomProtoSection[ ___, RandomSeeding -> None ] ] ] ]

RandomProtoSection[ fib : _[ _Graph, __ ],
    specification : ( _List | ProtoSection[ _Association ] ) : ProtoSection[ <| |> ],
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic,
    opts : OptionsPattern[] ] /; MemberQ[ Flatten @ { opts }, RandomSeeding -> None ] &&
    ( AssociationQ[ ProtoProjection @ fib ] && GraphQ[ ProtoBaseSpace @ fib ] &&
    SubsetQ[ First /@ Options[ RandomProtoSection ], First /@ Flatten @ { opts } ] &&
    ( OptionValue[ RandomProtoSection, { opts }, Properties ] === { } ||
      OptionValue[ RandomProtoSection, { opts }, Properties ] === { "Continuous" } ) &&
    ! MatchQ[ OptionValue[ RandomProtoSection, { opts }, "NextVertexFunction" ],
      _String | _Integer | _Real | _Rational | _Complex | _List | _Association | _Rule | _RuleDelayed ] &&
    ( count =!= All || OptionValue[ RandomProtoSection, { opts }, "NextVertexFunction" ] =!= RandomChoice ) &&
    If[ ListQ @ specification,
      AllTrue[ specification, point |-> AnyTrue[ VertexList @ ProtoBaseSpace @ fib, # === point & ] ],
      TrueQ[ ProtoSectionQ[ fib, specification ] ] ] ) :=
  With[ { projection = ProtoProjection @ fib, total = ProtoTotalSpace @ fib, base = ProtoBaseSpace @ fib,
          continuous = OptionValue[ RandomProtoSection, { opts }, Properties ] === { "Continuous" },
          cap = Replace[ count, { All -> Infinity, Automatic -> 1, UpTo[ n_ ] :> n } ],
          nextFunction = If[ count === All && OptionValue[ RandomProtoSection, { opts }, "NextVertexFunction" ] === Automatic,
            Identity, OptionValue[ RandomProtoSection, { opts }, "NextVertexFunction" ] ] },
    { vertices = VertexList @ total,
      domain = If[ ListQ @ specification, DeleteDuplicates @ specification, VertexList @ base ],
      fixed = If[ ListQ @ specification, <| |>, First @ specification ],
      indexed = IndexGraph @ total, baseAdjacency = If[ VertexCount @ base === 0, { }, AdjacencyMatrix @ base ],
      basePositions = AssociationThread[ VertexList @ base, Range @ VertexCount @ base ] },
    { positions = AssociationThread[ vertices, Range @ Length @ vertices ],
      fibers = GroupBy[ Range @ Length @ vertices, Lookup[ projection, Key @ vertices[[ # ]] ] & ],
      domainPositions = Lookup[ basePositions, Key /@ domain ] },
    { candidates = Map[ point |-> If[ KeyExistsQ[ fixed, point ],
          { Lookup[ positions, Key @ Lookup[ fixed, Key @ point ] ] }, Lookup[ fibers, Key @ point ] ], domain ],
      constraints = Table[ Select[ Range[ position - 1 ],
          baseAdjacency[[ domainPositions[[ # ]], domainPositions[[ position ]] ]] === 1 & ], { position, Length @ domain } ],
      order = choices |-> Which[
        choices === { } || nextFunction === Identity, choices,
        nextFunction === Automatic, RandomSample @ choices,
        True, With[ { labels = vertices[[ choices ]] },
          { selected = nextFunction[ labels ] },
          Which[
            AnyTrue[ labels, # === selected & ], { Lookup[ positions, Key @ selected ] },
            ListQ @ selected && DuplicateFreeQ @ selected &&
              AllTrue[ selected, label |-> AnyTrue[ labels, # === label & ] ], Lookup[ positions, Key /@ selected ],
            True, Missing[ "UnsupportedSelector" ] ] ] ] },
    (* A section is a graph-homomorphism CSP; FindClique does not expose the per-fiber ordering callback and bounded backtracking. *)
    { search = Reap @ NestWhile[
        Apply[ { pending, found, valid } |-> With[ { chosen = First @ pending },
          If[ Length @ chosen === Length @ domain,
            ( Sow[ ProtoSection @ AssociationThread[ domain, vertices[[ chosen ]] ] ]; { Rest @ pending, found + 1, True } ),
            With[ { position = Length @ chosen + 1 },
              { choices = If[ continuous,
                  Intersection @@ Prepend[ AdjacencyList[ indexed, chosen[[ # ]] ] & /@ constraints[[ position ]],
                    candidates[[ position ]] ], candidates[[ position ]] ] },
              { ordered = order @ choices },
              If[ ListQ @ ordered,
                { Join[ Append[ chosen, # ] & /@ ordered, Rest @ pending ], found, True },
                { { }, found, False } ] ] ] ] ],
        { { { } }, 0, True },
        state |-> Last @ state && First @ state =!= { } && state[[ 2 ]] < cap ] },
    { sections = Catenate @ Last @ search },
    Switch[ count,
      Automatic, First[ sections, { } ],
      All, sections,
      _UpTo, sections,
      _, If[ Length @ sections < count, { }, sections ] ] /; TrueQ[ search[[ 1, 3 ]] ] ]
