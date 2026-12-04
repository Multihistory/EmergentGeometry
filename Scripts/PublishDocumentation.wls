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

archeLinkQ[ uri_String ] :=
  StringStartsQ[ uri, "paclet:ArcheGeometry/" ]

archeLinkKey[ uri_String ] :=
  First @ StringSplit[ StringDelete[ uri, StartOfString ~~ "paclet:ArcheGeometry/" ], "#" ]

cloudLink[ uri_String, urls_Association ] :=
  Which[
    archeLinkQ[ uri ], urls[ archeLinkKey[ uri ] ],
    StringMatchQ[ uri, "paclet:" ~~ ( "ref" | "guide" | "tutorial" ) ~~ "/" ~~ __ ],
      "https://reference.wolfram.com/language/" <> StringDelete[ uri, StartOfString ~~ "paclet:" ] <> ".html",
    True, Missing[ "ExternalPaclet" ]
  ]

unresolvedLinks[ notebook_Notebook, urls_Association ] :=
  DeleteDuplicates @ Join[
    Cases[ notebook,
      TemplateBox[ { _, uri_String, ___ }, _, ___ ] /;
        ( archeLinkQ[ uri ] && ! KeyExistsQ[ urls, archeLinkKey[ uri ] ] ) :> uri, Infinity ],
    Cases[ notebook,
      HoldPattern[ ButtonData -> uri_String ] /;
        ( archeLinkQ[ uri ] && ! KeyExistsQ[ urls, archeLinkKey[ uri ] ] ) :> uri, Infinity ]
  ]

rewriteLinks[ notebook_Notebook, urls_Association ] :=
  notebook /. {
    TemplateBox[ { label_, uri_String, rest___ }, style_, options___ ] /; StringStartsQ[ uri, "paclet:" ] :>
      With[ { url = cloudLink[ uri, urls ] },
        If[ StringQ[ url ], TemplateBox[ { label, { URL[ url ], None }, url }, style, options ],
          TemplateBox[ { label, uri, rest }, style, options ] ]
      ],
    HoldPattern[ ButtonData -> uri_String ] /; StringStartsQ[ uri, "paclet:" ] :>
      With[ { url = cloudLink[ uri, urls ] },
        ButtonData -> If[ StringQ[ url ], { URL[ url ], None }, uri ]
      ]
  }

documentationIndex[ urls_Association ] :=
  StringJoin[
    "<!doctype html><html lang=\"en\"><head><meta charset=\"utf-8\">",
    "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">",
    "<title>ArcheGeometry documentation</title></head><body>",
    "<h1>ArcheGeometry documentation</h1>",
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
If[ info[ "Name" ] =!= "ArcheGeometry", fail[ "Expected the built ArcheGeometry paclet." ] ];
docRoot = FileNameJoin[ { build, "Documentation", "English" } ];
If[ ! DirectoryQ[ FileNameJoin[ { docRoot, "Index" } ] ],
  fail[ "The documentation index is missing. Use the directory produced by PacletBuild." ] ];
pages = documentationPages[ docRoot ];
If[ pages === <||> || ! AllTrue[ Keys[ pages ], StringMatchQ[ ( "guide" | "tutorial" | "ref" ) ~~ "/" ~~ WordCharacter.. ] ],
  fail[ "Expected built guides, tutorials, and references with symbol-style filenames." ] ];

base = "https://www.wolframcloud.com/obj/hajek_pavel/ArcheGeometry/Documentation";
urls = AssociationMap[ key |-> base <> "/" <> key <> ".nb", Keys[ pages ] ];
indexURL = base <> "/index.html";
indexDocument = documentationIndex[ urls ];
If[ ! AllTrue[ Values[ urls ], url |-> StringContainsQ[ indexDocument, "href=\"" <> url <> "\"" ] ],
  fail[ "The index did not link every documentation page." ] ];

KeyValueMap[
  { key, file } |-> With[ { notebook = Import[ file, "NB" ] },
    If[ Head[ notebook ] =!= Notebook, fail[ "Could not read " <> file ] ];
    With[ { missing = unresolvedLinks[ notebook, urls ] },
      If[ missing =!= {}, fail[ "Unresolved ArcheGeometry links in " <> key <> ": " <> StringRiffle[ missing, ", " ] ] ]
    ];
    If[ unresolvedLinks[ rewriteLinks[ notebook, urls ], <||> ] =!= {},
      fail[ "Could not translate all ArcheGeometry links in " <> key ] ]
  ],
  pages
];
Print[ "Validated ", Length[ pages ], " pages and the internal link targets." ];
If[ Last[ args ] === "--check", Exit[ 0 ] ];

CloudConnect[];
If[ Head[ $CloudRootDirectory ] =!= CloudObject ||
    StringTrim[ First[ $CloudRootDirectory ], "/" ] =!= "https://www.wolframcloud.com/obj/hajek_pavel",
  fail[ "Connect to the Wolfram Cloud account that owns the ArcheGeometry documentation URL." ] ];

KeyValueMap[
  { key, file } |-> With[ {
      deployed = CloudDeploy[ rewriteLinks[ Import[ file, "NB" ], urls ],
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
