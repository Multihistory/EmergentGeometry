Package[ "ArcheGeometry`" ]

(* ArcheGeometry` :: ArcheFiberBundles :: ArcheSection *)

ArcheSectionQ[ fib : _[ _Graph, __ ], ArcheSection[ section_Association ] ] /;
    AssociationQ[ ArcheProjection @ fib ] && GraphQ[ ArcheBaseSpace @ fib ] :=
  With[ { projection = ArcheProjection @ fib },
    AllTrue[ Normal @ section,
      binding |-> KeyExistsQ[ projection, Last @ binding ] && Lookup[ projection, Key @ Last @ binding ] === First @ binding ] ]

ArcheSectionQ[ fib : _[ _Graph, __ ], sections_List ] /;
    AssociationQ[ ArcheProjection @ fib ] && GraphQ[ ArcheBaseSpace @ fib ] :=
  sections =!= { } && And @@ ( ArcheSectionQ[ fib, # ] & /@ sections )

ArcheContinuousSectionQ[ fib : _[ _Graph, __ ], section : ArcheSection[ values_Association ] ] /;
    AssociationQ[ ArcheProjection @ fib ] && GraphQ[ ArcheBaseSpace @ fib ] :=
  With[ { total = ArcheTotalSpace @ fib },
    { positions = AssociationThread[ VertexList @ total, Range @ VertexCount @ total ], indexed = IndexGraph @ total },
    ArcheSectionQ[ fib, section ] &&
      AllTrue[ Select[ EdgeList @ ArcheBaseSpace @ fib, edge |-> AllTrue[ List @@ edge, KeyExistsQ[ values, # ] & ] ],
        EdgeQ[ indexed, UndirectedEdge @@ Lookup[ positions, Key /@ Lookup[ values, Key /@ List @@ # ] ] ] & ] ]

ArcheContinuousSectionQ[ fib : _[ _Graph, __ ], sections_List ] /;
    AssociationQ[ ArcheProjection @ fib ] && GraphQ[ ArcheBaseSpace @ fib ] :=
  sections =!= { } && And @@ ( ArcheContinuousSectionQ[ fib, # ] & /@ sections )

ArcheParallelSectionQ[ fib : _[ _Graph, __ ], connection_ArcheConnection, section : ArcheSection[ values_Association ] ] /;
    AssociationQ[ ArcheProjection @ fib ] && GraphQ[ ArcheBaseSpace @ fib ] &&
    TrueQ[ ArcheConnectionQ[ fib, connection ] ] :=
  ArcheSectionQ[ fib, section ] &&
    AllTrue[ Select[ EdgeList @ ArcheBaseSpace @ fib, edge |-> AllTrue[ List @@ edge, KeyExistsQ[ values, # ] & ] ],
      edge |-> Lookup[ ArcheParallelTransport[ fib, connection, List @@ edge ], Key @ Lookup[ values, Key @ First @ edge ] ] ===
        Lookup[ values, Key @ Last @ edge ] ]

ArcheParallelSectionQ[ fib : _[ _Graph, __ ], connection_ArcheConnection, sections_List ] /;
    AssociationQ[ ArcheProjection @ fib ] && GraphQ[ ArcheBaseSpace @ fib ] &&
    TrueQ[ ArcheConnectionQ[ fib, connection ] ] :=
  sections =!= { } && And @@ ( ArcheParallelSectionQ[ fib, connection, # ] & /@ sections )

Options[ RandomArcheSection ] = { Properties -> { }, "NextVertexFunction" -> Automatic, RandomSeeding -> Automatic }

RandomArcheSection[ args___ ] /; FreeQ[ { args }, RandomSeeding -> None, { 1 } ] :=
  With[ { result = BlockRandom[
      RandomArcheSection[ Sequence @@ DeleteCases[ { args }, RandomSeeding -> _ ], RandomSeeding -> None ],
      RandomSeeding -> FirstCase[ { args }, ( RandomSeeding -> seed_ ) :> seed, Automatic ] ] },
    result /; ! MatchQ[ result, HoldPattern[ RandomArcheSection[ ___, RandomSeeding -> None ] ] ] ]

RandomArcheSection[ fib : _[ _Graph, __ ],
    specification : ( _List | ArcheSection[ _Association ] ) : ArcheSection[ <| |> ],
    count : ( _Integer?( n |-> n >= 0 ) | UpTo[ _Integer?( n |-> n >= 0 ) ] | All | Automatic ) : Automatic,
    opts : OptionsPattern[] ] /; MemberQ[ Flatten @ { opts }, RandomSeeding -> None ] &&
    ( AssociationQ[ ArcheProjection @ fib ] && GraphQ[ ArcheBaseSpace @ fib ] &&
    SubsetQ[ First /@ Options[ RandomArcheSection ], First /@ Flatten @ { opts } ] &&
    ( OptionValue[ RandomArcheSection, { opts }, Properties ] === { } ||
      OptionValue[ RandomArcheSection, { opts }, Properties ] === { "Continuous" } ) &&
    ! MatchQ[ OptionValue[ RandomArcheSection, { opts }, "NextVertexFunction" ],
      _String | _Integer | _Real | _Rational | _Complex | _List | _Association | _Rule | _RuleDelayed ] &&
    ( count =!= All || OptionValue[ RandomArcheSection, { opts }, "NextVertexFunction" ] =!= RandomChoice ) &&
    If[ ListQ @ specification,
      AllTrue[ specification, point |-> AnyTrue[ VertexList @ ArcheBaseSpace @ fib, # === point & ] ],
      TrueQ[ ArcheSectionQ[ fib, specification ] ] ] ) :=
  With[ { projection = ArcheProjection @ fib, total = ArcheTotalSpace @ fib, base = ArcheBaseSpace @ fib,
          continuous = OptionValue[ RandomArcheSection, { opts }, Properties ] === { "Continuous" },
          cap = Replace[ count, { All -> Infinity, Automatic -> 1, UpTo[ n_ ] :> n } ],
          nextFunction = If[ count === All && OptionValue[ RandomArcheSection, { opts }, "NextVertexFunction" ] === Automatic,
            Identity, OptionValue[ RandomArcheSection, { opts }, "NextVertexFunction" ] ] },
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
            ( Sow[ ArcheSection @ AssociationThread[ domain, vertices[[ chosen ]] ] ]; { Rest @ pending, found + 1, True } ),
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
