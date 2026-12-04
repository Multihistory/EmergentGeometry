# Publishing the ProtoGeometry documentation

Build the paclet with `PacletTools` from the merged source and verify the installed documentation.
Use the built paclet directory produced by `PacletBuild`, beside its archive, as the first argument below.
The check reads all the notebooks and verifies the index and its links locally.

```sh
wolframscript -f Scripts/PublishDocumentation.wls /path/to/build/ProtoGeometry --check
```

Run the same command with `--publish` to deploy the pages and index from Pavel's Wolfram Cloud account.
The command publishes the index after the pages, under `ProtoGeometry/Documentation/`.
Open the [index](https://www.wolframcloud.com/obj/hajek_pavel/ProtoGeometry/Documentation/index.html), a guide, a tutorial, and a symbol reference in a signed-out browser.
Check the full set of index links without an authenticated Cloud session.
