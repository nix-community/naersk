{ naersk, pkgs, ... }:
let
  captureWarnings = enabled:
    (naersk.buildPackage {
      src = ./fixtures;
      showBuildWarnings = enabled;
    }).overrideAttrs (old: {
      buildPhase = ''
        build_log=$(mktemp)
        {
          ${old.buildPhase}
        } >"$build_log" 2>&1
        cat "$build_log"
      '' + (if enabled then ''
        grep -q "unused variable" "$build_log"
      '' else ''
        ! grep -q "unused variable" "$build_log"
      '');
    });

  withWarnings = captureWarnings true;
  withoutWarnings = captureWarnings false;
in
pkgs.runCommand "show-build-warnings-test" { buildInputs = [ withWarnings withoutWarnings ]; } ''
  app && touch $out
''
