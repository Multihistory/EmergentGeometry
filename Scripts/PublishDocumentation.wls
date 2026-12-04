#!/usr/bin/env wolframscript

fail[ message_ ] := ( Print[ message ]; Exit[ 1 ] )

documentationPages[ root_String ] :=
  Association @ Flatten @ KeyValueMap[
    { kind, directory } |-> Map[
      file |-> ( kind <> "/" <> FileBaseName[ file ] -> file ),
      Sort @ FileNames[ "*.nb", FileNameJoin[ { root, directory } ] ]
    ],
    <| "guide" -> "Guides", "tutorial" -> "Tutorials", "ref" -> "ReferencePages/Symbols" |>
  ]

protoLinkQ[ uri_String ] :=
  StringStartsQ[ uri, "paclet:ProtoGeometry/" ]

protoLinkKey[ uri_String ] :=
  First @ StringSplit[ StringDelete[ uri, StartOfString ~~ "paclet:ProtoGeometry/" ], "#" ]

cloudLink[ uri_String, urls_Association ] :=
  Which[
    protoLinkQ[ uri ], urls[ protoLinkKey[ uri ] ],
    StringMatchQ[ uri, "paclet:" ~~ ( "ref" | "guide" | "tutorial" ) ~~ "/" ~~ __ ],
      "https://reference.wolfram.com/language/" <> StringDelete[ uri, StartOfString ~~ "paclet:" ] <> ".html",
    True, Missing[ "ExternalPaclet" ]
  ]

unresolvedLinks[ notebook_Notebook, urls_Association ] :=
  DeleteDuplicates @ Join[
    Cases[ notebook,
      TemplateBox[ { _, uri_String, ___ }, _, ___ ] /;
        ( protoLinkQ[ uri ] && ! KeyExistsQ[ urls, protoLinkKey[ uri ] ] ) :> uri, Infinity ],
    Cases[ notebook,
      HoldPattern[ ButtonData -> uri_String ] /;
        ( protoLinkQ[ uri ] && ! KeyExistsQ[ urls, protoLinkKey[ uri ] ] ) :> uri, Infinity ],
    Cases[ notebook,
      HoldPattern[ ButtonData -> { URL[ uri_String ], _ } ] /;
        ( protoLinkQ[ uri ] && ! KeyExistsQ[ urls, protoLinkKey[ uri ] ] ) :> uri, Infinity ]
  ]

webHyperlink[ label_, url_String ] :=
  TemplateBox[ { Replace[ label, Cell[ TextData[ text_String ], ___ ] :> text ], url }, "HyperlinkURL" ]

webLinkButton[ label_, url_String ] :=
  ButtonBox[ label, BaseStyle -> "Hyperlink", ButtonData -> { URL[ url ], None }, ButtonNote -> url ]

rewriteLinks[ notebook_Notebook, urls_Association, indexURL_String ] :=
  notebook /. {
    Cell[ _, "AnchorBarGrid", ___ ] :>
      Cell[ TextData[ Cell[ BoxData[ webHyperlink[ "ProtoGeometry documentation", indexURL ] ], "InlineFormula" ] ], "Text" ],
    link : TemplateBox[ { label_, uri_String, ___ }, _, ___ ] /; StringStartsQ[ uri, "paclet:" ] :>
      With[ { url = cloudLink[ uri, urls ] },
        If[ StringQ[ url ], webHyperlink[ label, url ], link ]
      ],
    link : ButtonBox[ label_, ___, HoldPattern[ ButtonData -> uri_String ], ___ ] /; StringStartsQ[ uri, "paclet:" ] :>
      With[ { url = cloudLink[ uri, urls ] },
        If[ StringQ[ url ], webLinkButton[ label, url ], link ]
      ],
    link : ButtonBox[ label_, ___, HoldPattern[ ButtonData -> { URL[ uri_String ], _ } ], ___ ] /; StringStartsQ[ uri, "paclet:" ] :>
      With[ { url = cloudLink[ uri, urls ] },
        If[ StringQ[ url ], webLinkButton[ label, url ], link ]
      ]
  }

documentationIndex[ urls_Association ] :=
  StringJoin[
    "<!doctype html><html lang=\"en\"><head><meta charset=\"utf-8\">",
    "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">",
    "<title>ProtoGeometry documentation</title></head><body>",
    "<h1>ProtoGeometry documentation</h1>",
    "<p><a href=\"https://github.com/Multihistory/EmergentGeometry\">Emergent Geometry repository</a></p>",
    KeyValueMap[
      { kind, title } |-> StringJoin[
        "<h2>", title, "</h2><ul>",
        KeyValueMap[
          { key, url } |-> "<li><a href=\"" <> url <> "\">" <> Last[ StringSplit[ key, "/" ] ] <> "</a></li>",
          KeySelect[ urls, StringStartsQ[ kind <> "/" ] ]
        ],
        "</ul>"
      ],
      <| "guide" -> "Guides", "tutorial" -> "Tutorials", "ref" -> "Reference pages" |>
    ],
    "</body></html>"
  ]

args = Rest[ $ScriptCommandLine ];
If[ Length[ args ] != 2 || ! MemberQ[ { "--check", "--publish" }, Last[ args ] ],
  fail[ "Usage: wolframscript -f Scripts/PublishDocumentation.wls <built paclet directory> --check|--publish" ] ];

build = ExpandFileName[ First[ args ] ];
info = PacletObject[ File[ build ] ];
If[ info[ "Name" ] =!= "ProtoGeometry", fail[ "Expected the built ProtoGeometry paclet." ] ];
docRoot = FileNameJoin[ { build, "Documentation", "English" } ];
If[ ! DirectoryQ[ FileNameJoin[ { docRoot, "Index" } ] ],
  fail[ "The documentation index is missing. Use the directory produced by PacletBuild." ] ];
pages = documentationPages[ docRoot ];
If[ pages === <||> || ! AllTrue[ Keys[ pages ], StringMatchQ[ ( "guide" | "tutorial" | "ref" ) ~~ "/" ~~ WordCharacter.. ] ],
  fail[ "Expected built guides, tutorials, and references with symbol-style filenames." ] ];

base = "https://www.wolframcloud.com/obj/hajek_pavel/ProtoGeometry/Documentation";
urls = AssociationMap[ key |-> base <> "/" <> key <> ".nb", Keys[ pages ] ];
indexURL = base <> "/index.html";
indexDocument = documentationIndex[ urls ];
If[ ! AllTrue[ Values[ urls ], url |-> StringContainsQ[ indexDocument, "href=\"" <> url <> "\"" ] ],
  fail[ "The index did not link every documentation page." ] ];

KeyValueMap[
  { key, file } |-> With[ { notebook = Import[ file, "NB" ] },
    If[ Head[ notebook ] =!= Notebook, fail[ "Could not read " <> file ] ];
    With[ { missing = unresolvedLinks[ notebook, urls ] },
      If[ missing =!= {}, fail[ "Unresolved ProtoGeometry links in " <> key <> ": " <> StringRiffle[ missing, ", " ] ] ]
    ];
    If[ unresolvedLinks[ rewriteLinks[ notebook, urls, indexURL ], <||> ] =!= {},
      fail[ "Could not translate all ProtoGeometry links in " <> key ] ]
  ],
  pages
];
Print[ "Validated ", Length[ pages ], " pages and the internal link targets." ];
If[ Last[ args ] === "--check", Exit[ 0 ] ];

CloudConnect[];
If[ Head[ $CloudRootDirectory ] =!= CloudObject ||
    StringTrim[ First[ $CloudRootDirectory ], "/" ] =!= "https://www.wolframcloud.com/obj/hajek_pavel",
  fail[ "Connect to the Wolfram Cloud account that owns the ProtoGeometry documentation URL." ] ];

KeyValueMap[
  { key, file } |-> With[ {
      deployed = CloudDeploy[ rewriteLinks[ Import[ file, "NB" ], urls, indexURL ],
        CloudObject[ urls[ key ] ], Permissions -> "Public" ]
    },
    If[ Head[ deployed ] =!= CloudObject, fail[ "Could not deploy " <> key ] ];
    Print[ "Deployed ", key ]
  ],
  pages
];
If[ Head[ CloudExport[ indexDocument, "HTML",
      CloudObject[ indexURL ], Permissions -> "Public" ] ] =!= CloudObject, fail[ "Could not deploy the index." ] ];
Print[ "Documentation index: ", indexURL ];
