Package[ "ArcheGeometry`" ]

(* ArcheGeometry` :: ArcheFiberBundles :: ArcheFiberedGraph *)

ArcheTotalSpace[ ArcheFiberedGraph[ total_Graph, _ ] ] /;
    SimpleGraphQ[ total ] && UndirectedGraphQ[ total ] && ! WeightedGraphQ[ total ] && ! EdgeTaggedGraphQ[ total ] :=
  total

ArcheProjection[ fib : ArcheFiberedGraph[ total_Graph, projection_ ] ] /;
    GraphQ[ ArcheTotalSpace[ fib ] ] &&
      ( ! AssociationQ[ projection ] || Length[ projection ] == VertexCount[ total ] &&
        AllTrue[ VertexList[ total ], KeyExistsQ[ projection, # ] & ] ) :=
  AssociationMap[
    vertex |-> If[ AssociationQ[ projection ], Lookup[ projection, Key[ vertex ] ], projection[ vertex ] ],
    VertexList[ total ] ]

ArcheBaseSpace[ fib : _[ _Graph, __ ] ] /;
    AssociationQ[ ArcheProjection[ fib ] ] && GraphQ[ ArcheTotalSpace[ fib ] ] :=
  With[ { projection = ArcheProjection[ fib ], total = ArcheTotalSpace[ fib ] },
    Graph[ DeleteDuplicates[ Values[ projection ] ],
      DeleteDuplicates @ Select[
        UndirectedEdge @@ Sort[ Lookup[ projection, Key /@ List @@ # ] ] & /@ EdgeList[ total ],
        First[ # ] =!= Last[ # ] & ] ] ]

ArcheFiber[ fib : _[ _Graph, __ ], point_ ] /;
    AssociationQ[ ArcheProjection[ fib ] ] && GraphQ[ ArcheTotalSpace[ fib ] ] :=
  Subgraph[ ArcheTotalSpace[ fib ], Keys @ Select[ ArcheProjection[ fib ], # === point & ] ]

ArcheFibers[ fib : _[ _Graph, __ ] ] /;
    AssociationQ[ ArcheProjection[ fib ] ] && GraphQ[ ArcheTotalSpace[ fib ] ] :=
  With[ { projection = ArcheProjection[ fib ], total = ArcheTotalSpace[ fib ] },
    Subgraph[ total, # ] & /@ GroupBy[ VertexList[ total ], Lookup[ projection, Key[ # ] ] & ] ]

ArcheEdgeLiftMultiplicity[ fib : _[ _Graph, __ ] ] /;
    AssociationQ[ ArcheProjection[ fib ] ] && GraphQ[ ArcheBaseSpace[ fib ] ] :=
  With[ { total = ArcheTotalSpace[ fib ], base = ArcheBaseSpace[ fib ], projection = ArcheProjection[ fib ] },
    { vertices = VertexList[ total ], points = VertexList[ base ], indexedTotal = IndexGraph[ total ], indexedBase = IndexGraph[ base ] },
    { positions = AssociationThread[ vertices, Range @ Length[ vertices ] ],
      basePositions = AssociationThread[ points, Range @ Length[ points ] ] },
    AssociationMap[ vertex |-> With[
      { counts = Counts @ Lookup[ projection, Key /@ vertices[[ AdjacencyList[ indexedTotal, Lookup[ positions, Key[ vertex ] ] ] ]] ],
        neighbors = points[[ AdjacencyList[ indexedBase, Lookup[ basePositions, Key @ Lookup[ projection, Key[ vertex ] ] ] ] ]] },
      AssociationMap[ Lookup[ counts, Key[ # ], 0 ] &, neighbors ] ], vertices ] ]

ArcheFiberedGraphQ[ fibs : { __ } ] :=
  And @@ ( ArcheFiberedGraphQ /@ fibs )

ArcheFiberedGraphQ[ { } ] :=
  False

ArcheFiberedGraphQ[ fib : _[ _Graph, __ ] ] /;
    AssociationQ[ ArcheProjection[ fib ] ] && GraphQ[ ArcheBaseSpace[ fib ] ] :=
  True

ArcheEqualFiberSizesQ[ fibs : { __ } ] :=
  And @@ ( ArcheEqualFiberSizesQ /@ fibs )

ArcheEqualFiberSizesQ[ { } ] :=
  False

ArcheEqualFiberSizesQ[ fib : _[ _Graph, __ ] ] /;
    AssociationQ[ ArcheProjection[ fib ] ] && GraphQ[ ArcheBaseSpace[ fib ] ] :=
  Length[ DeleteDuplicates[ Values @ Counts @ Values @ ArcheProjection[ fib ] ] ] <= 1

ArcheIsomorphicFibersQ[ fibs : { __ } ] :=
  And @@ ( ArcheIsomorphicFibersQ /@ fibs )

ArcheIsomorphicFibersQ[ { } ] :=
  False

ArcheIsomorphicFibersQ[ fib : _[ _Graph, __ ] ] /;
    AssociationQ[ ArcheProjection[ fib ] ] && GraphQ[ ArcheBaseSpace[ fib ] ] :=
  With[ { fibers = Values @ ArcheFibers[ fib ] },
    Length[ fibers ] < 2 || AllTrue[ Rest[ fibers ], IsomorphicGraphQ[ First[ fibers ], # ] & ] ]

ArcheFibrationQ[ fibs : { __ } ] :=
  And @@ ( ArcheFibrationQ /@ fibs )

ArcheFibrationQ[ { } ] :=
  False

ArcheFibrationQ[ fib : _[ _Graph, __ ] ] /;
    AssociationQ[ ArcheProjection[ fib ] ] && GraphQ[ ArcheBaseSpace[ fib ] ] :=
  AllTrue[ Catenate[ Values /@ Values @ ArcheEdgeLiftMultiplicity[ fib ] ], Positive ]

ArcheAtMostOneEdgeLiftQ[ fibs : { __ } ] :=
  And @@ ( ArcheAtMostOneEdgeLiftQ /@ fibs )

ArcheAtMostOneEdgeLiftQ[ { } ] :=
  False

ArcheAtMostOneEdgeLiftQ[ fib : _[ _Graph, __ ] ] /;
    AssociationQ[ ArcheProjection[ fib ] ] && GraphQ[ ArcheBaseSpace[ fib ] ] :=
  AllTrue[ Catenate[ Values /@ Values @ ArcheEdgeLiftMultiplicity[ fib ] ], # <= 1 & ]

ArcheUniqueEdgeLiftingQ[ fibs : { __ } ] :=
  And @@ ( ArcheUniqueEdgeLiftingQ /@ fibs )

ArcheUniqueEdgeLiftingQ[ { } ] :=
  False

ArcheUniqueEdgeLiftingQ[ fib : _[ _Graph, __ ] ] /;
    AssociationQ[ ArcheProjection[ fib ] ] && GraphQ[ ArcheBaseSpace[ fib ] ] :=
  AllTrue[ Catenate[ Values /@ Values @ ArcheEdgeLiftMultiplicity[ fib ] ], # == 1 & ]

ArcheCoveringQ[ fibs : { __ } ] :=
  And @@ ( ArcheCoveringQ /@ fibs )

ArcheCoveringQ[ { } ] :=
  False

ArcheCoveringQ[ fib : _[ _Graph, __ ] ] /;
    AssociationQ[ ArcheProjection[ fib ] ] && GraphQ[ ArcheBaseSpace[ fib ] ] :=
  ArcheUniqueEdgeLiftingQ[ fib ] && AllTrue[ Values @ ArcheFibers[ fib ], EdgeCount[ # ] == 0 & ]

ArcheFiberBundleQ[ fibs : { __ } ] :=
  And @@ ( ArcheFiberBundleQ /@ fibs )

ArcheFiberBundleQ[ { } ] :=
  False

ArcheFiberBundleQ[ fib : _[ _Graph, __ ] ] /;
    AssociationQ[ ArcheProjection[ fib ] ] && GraphQ[ ArcheBaseSpace[ fib ] ] :=
  With[ { projection = ArcheProjection[ fib ], total = ArcheTotalSpace[ fib ],
      base = ArcheBaseSpace[ fib ], fibers = ArcheFibers[ fib ] },
    { vertices = VertexList[ total ], indexed = IndexGraph[ total ] },
    { positions = AssociationThread[ vertices, Range @ Length[ vertices ] ] },
    ArcheIsomorphicFibersQ[ fib ] && ArcheUniqueEdgeLiftingQ[ fib ] &&
      AllTrue[ EdgeList[ base ], edge |-> With[
        { source = Lookup[ fibers, Key[ First[ edge ] ] ], target = Lookup[ fibers, Key[ Last[ edge ] ] ] },
        { transport = AssociationMap[
            vertex |-> First @ Select[ vertices[[ AdjacencyList[ indexed, Lookup[ positions, Key[ vertex ] ] ] ]],
              Lookup[ projection, Key[ # ] ] === Last[ edge ] & ], VertexList[ source ] ] },
        Sort[ UndirectedEdge @@ Sort[ Lookup[ transport, Key /@ List @@ # ] ] & /@ EdgeList[ source ] ] ===
          Sort[ UndirectedEdge @@ Sort[ List @@ # ] & /@ EdgeList[ target ] ] ] ] ]

Options[ RandomArcheFiberedGraph ] = {
  Properties -> { },
  "VerticalVertexCount" -> { 1 },
  "VerticalEdgeCount" -> { 0 },
  "HorizontalEdgeCount" -> Automatic,
  RandomSeeding         -> Automatic
}

RandomArcheFiberedGraph[ args___ ] /; FreeQ[ { args }, RandomSeeding -> None, { 1 } ] :=
  With[ { result = BlockRandom[
      RandomArcheFiberedGraph[ Sequence @@ DeleteCases[ { args }, RandomSeeding -> _ ], RandomSeeding -> None ],
      RandomSeeding -> FirstCase[ { args }, ( RandomSeeding -> seed_ ) :> seed, Automatic ] ] },
    result /; ! MatchQ[ result, HoldPattern[ RandomArcheFiberedGraph[ ___, RandomSeeding -> None ] ] ] ]

RandomArcheFiberedGraph[ base_Graph, opts : OptionsPattern[] ] /; MemberQ[ Flatten @ { opts }, RandomSeeding -> None ] &&
    ( SubsetQ[ First /@ Options[ RandomArcheFiberedGraph ], First /@ Flatten @ { opts } ] &&
    With[ { properties = OptionValue[ RandomArcheFiberedGraph, { opts }, Properties ],
        vertices = OptionValue[ RandomArcheFiberedGraph, { opts }, "VerticalVertexCount" ],
        vertical = OptionValue[ RandomArcheFiberedGraph, { opts }, "VerticalEdgeCount" ],
        horizontal = OptionValue[ RandomArcheFiberedGraph, { opts }, "HorizontalEdgeCount" ] },
      SimpleGraphQ[ base ] && UndirectedGraphQ[ base ] && ! WeightedGraphQ[ base ] && ! EdgeTaggedGraphQ[ base ] &&
      ListQ[ properties ] && SubsetQ[ { "EqualFiberSizes", "IsomorphicFibers", "Fibration", "AtMostOneEdgeLift",
        "UniqueEdgeLifting", "FiberBundle", "Covering" }, properties ] &&
      ( MatchQ[ vertices, _Integer?Positive | { _Integer?Positive } ] ||
        MatchQ[ vertices, { lo_Integer?Positive, hi_Integer?Positive } /; lo <= hi ] ) &&
      ( MatchQ[ vertical, _Integer?NonNegative | { _Integer?NonNegative } ] ||
        MatchQ[ vertical, { lo_Integer?NonNegative, hi_Integer?NonNegative } /; lo <= hi ] ) &&
      ( MemberQ[ { Automatic, All }, horizontal ] || MatchQ[ horizontal, _Integer?NonNegative | { _Integer?NonNegative } ] ||
        MatchQ[ horizontal, { lo_Integer?NonNegative, hi_Integer?NonNegative } /; lo <= hi ] ) &&
      With[ { range = Which[ IntegerQ[ vertices ], { 1, vertices }, Length[ vertices ] == 1, { First[ vertices ], First[ vertices ] },
            True, vertices ],
          unique = ! DisjointQ[ properties, { "UniqueEdgeLifting", "FiberBundle", "Covering" } ] ||
            ContainsAll[ properties, { "Fibration", "AtMostOneEdgeLift" } ],
          covering = MemberQ[ properties, "Covering" ] },
        { atMost = unique || MemberQ[ properties, "AtMostOneEdgeLift" ],
          lifting = unique || MemberQ[ properties, "Fibration" ] },
        { lower = If[ lifting, Last[ range ], 1 ],
          upper = If[ atMost, First[ range ], First[ range ]^2 ],
          verticalCapacity = If[ covering, 0, Binomial[ First[ range ], 2 ] ] },
        VertexCount[ base ] == 0 ||
          ( IntegerQ[ vertical ] || Last[ vertical ] <= verticalCapacity ) &&
          ( EdgeCount[ base ] == 0 || Which[
            horizontal === Automatic, True,
            horizontal === All, ! atMost || Last[ range ] == 1,
            IntegerQ[ horizontal ], horizontal >= lower,
            True, First[ horizontal ] >= lower && Last[ horizontal ] <= upper ] ) ] ] ) :=
  With[ { properties = DeleteDuplicates @ OptionValue[ RandomArcheFiberedGraph, { opts }, Properties ],
      vertexSpecification = OptionValue[ RandomArcheFiberedGraph, { opts }, "VerticalVertexCount" ],
      verticalSpecification = OptionValue[ RandomArcheFiberedGraph, { opts }, "VerticalEdgeCount" ],
      horizontalSpecification = OptionValue[ RandomArcheFiberedGraph, { opts }, "HorizontalEdgeCount" ],
      points = VertexList[ base ] },
    { range = Which[ IntegerQ[ vertexSpecification ], { 1, vertexSpecification },
        Length[ vertexSpecification ] == 1, { First[ vertexSpecification ], First[ vertexSpecification ] }, True, vertexSpecification ],
      unique = ! DisjointQ[ properties, { "UniqueEdgeLifting", "FiberBundle", "Covering" } ] ||
        ContainsAll[ properties, { "Fibration", "AtMostOneEdgeLift" } ],
      commonSize = ! DisjointQ[ properties, { "EqualFiberSizes", "IsomorphicFibers", "FiberBundle" } ],
      isomorphic = ! DisjointQ[ properties, { "IsomorphicFibers", "FiberBundle" } ],
      covering = MemberQ[ properties, "Covering" ], bundle = MemberQ[ properties, "FiberBundle" ],
      drawCount = { specification, lower, upper } |-> Which[
        specification === Automatic, RandomInteger[ { lower, upper } ],
        specification === All, upper,
        IntegerQ[ specification ], RandomInteger[ { lower, Min[ specification, upper ] } ],
        Length[ specification ] == 1, First[ specification ],
        True, RandomInteger[ specification ] ] },
    { atMost = unique || MemberQ[ properties, "AtMostOneEdgeLift" ],
      lifting = unique || MemberQ[ properties, "Fibration" ],
      groups = If[ points === { }, { }, If[ commonSize, { Range @ Length[ points ] },
        If[ unique, ConnectedComponents @ IndexGraph[ base ], List /@ Range @ Length[ points ] ] ] ],
      template = count |-> With[
        { edgeCount = drawCount[ verticalSpecification, 0, If[ covering, 0, Binomial[ count, 2 ] ] ] },
        If[ edgeCount == 0, Graph[ Range[ count ], { } ], RandomGraph[ { count, edgeCount } ] ] ] },
    { sizes = Lookup[ Association @ Catenate @ Map[ group |-> With[ { count = RandomInteger[ range ] },
        Thread[ group -> ConstantArray[ count, Length[ group ] ] ] ], groups ], Range @ Length[ points ] ] },
    { fibers = AssociationThread[ points, MapThread[
        { point, count } |-> Table[ { point, index }, { index, count } ], { points, sizes } ] ],
      templates = If[ isomorphic && sizes =!= { },
        ConstantArray[ template[ First[ sizes ] ], Length[ sizes ] ], template /@ sizes ] },
    { vertical = Catenate @ MapThread[
        { fiber, graph } |-> ( UndirectedEdge @@ fiber[[ List @@ # ]] & /@ EdgeList[ graph ] ),
        { Values[ fibers ], templates } ],
      automorphisms = If[ bundle && templates =!= { }, GraphAutomorphismGroup[ First[ templates ] ], None ] },
    { horizontal = Catenate @ Map[ edge |-> With[
        { source = Lookup[ fibers, Key[ First[ edge ] ] ], target = Lookup[ fibers, Key[ Last[ edge ] ] ] },
        { sourceCount = Length[ source ], targetCount = Length[ target ] },
        { count = drawCount[ horizontalSpecification, If[ lifting, Max[ sourceCount, targetCount ], 1 ],
            If[ atMost, Min[ sourceCount, targetCount ], sourceCount targetCount ] ],
          pairs = Tuples[ { Range[ sourceCount ], Range[ targetCount ] } ] },
        { selected = Which[
            horizontalSpecification === All, pairs,
            bundle, Transpose[ { Range[ sourceCount ], PermutationList[ RandomPermutation[ automorphisms ], sourceCount ] } ],
            unique, Transpose[ { Range[ sourceCount ], RandomSample @ Range[ targetCount ] } ],
            atMost, Transpose[ { RandomSample[ Range[ sourceCount ], count ], RandomSample[ Range[ targetCount ], count ] } ],
            lifting,
              (* The remaining budget must cover every isolated endpoint; this does not force a perfect matching. *)
              Nest[ chosen |-> Append[ chosen, RandomChoice @ Select[ Complement[ pairs, chosen ], pair |-> With[
                { extended = Append[ chosen, pair ] },
                Max[ sourceCount - Length @ DeleteDuplicates[ First /@ extended ],
                  targetCount - Length @ DeleteDuplicates[ Last /@ extended ] ] <= count - Length[ extended ] ] ] ], { }, count ],
            True, RandomSample[ pairs, count ] ] },
        UndirectedEdge[ source[[ First[ # ] ]], target[[ Last[ # ] ]] ] & /@ selected ], EdgeList[ base ] ] },
    { vertices = Catenate[ Values[ fibers ] ] },
    ArcheFiberedGraph[ Graph[ vertices, Join[ vertical, horizontal ] ], AssociationMap[ First, vertices ] ] ]

ArcheBundleMorphismQ[ fib1 : _[ _Graph, __ ], fib2 : _[ _Graph, __ ], map_, baseMap_ : Identity ] /;
    AssociationQ[ ArcheProjection[ fib1 ] ] && AssociationQ[ ArcheProjection[ fib2 ] ] :=
  With[ { total1 = ArcheTotalSpace[ fib1 ], total2 = ArcheTotalSpace[ fib2 ],
      projection1 = ArcheProjection[ fib1 ], projection2 = ArcheProjection[ fib2 ],
      apply = { function, vertex } |-> If[ AssociationQ[ function ], Lookup[ function, Key[ vertex ] ], function[ vertex ] ] },
    { positions = AssociationThread[ VertexList[ total2 ], Range @ VertexCount[ total2 ] ], indexed = IndexGraph[ total2 ] },
    ( ! AssociationQ[ map ] || AllTrue[ VertexList[ total1 ], KeyExistsQ[ map, # ] & ] ) &&
      ( ! AssociationQ[ baseMap ] || AllTrue[ Values[ projection1 ], KeyExistsQ[ baseMap, # ] & ] ) &&
      AllTrue[ VertexList[ total1 ], vertex |-> With[ { image = apply[ map, vertex ] },
        KeyExistsQ[ positions, image ] && Lookup[ projection2, Key[ image ] ] === apply[ baseMap, Lookup[ projection1, Key[ vertex ] ] ] ] ] &&
      AllTrue[ EdgeList[ total1 ], edge |-> With[ { images = apply[ map, # ] & /@ List @@ edge },
        First[ images ] === Last[ images ] || EdgeQ[ indexed, UndirectedEdge @@ Lookup[ positions, Key /@ images ] ] ] ] ]
