{
  lib,
  stdenvNoCC,
  python3,
}:

let
  pythonEnv = python3.withPackages (
    ps: with ps; [
      regex
      wcwidth
      rich
      rich-argparse
      pyyaml
      tomli
      tomli-w
    ]
  );
in
stdenvNoCC.mkDerivation {
  pname = "tsvtool";
  version = "0.1.0";

  src = ../..;

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 tsvtool "$out/bin/tsvtool"
    # The repo copy's shebang is a `uv run --script` line so it can also be
    # run standalone (uv reads the inline PEP 723 dependency block and
    # builds an ephemeral venv on the fly). The Nix package doesn't need
    # uv at all: swap in the withPackages interpreter, which already has
    # every dependency baked in.
    sed -i "1s|^#!.*|#!${pythonEnv}/bin/python3|" "$out/bin/tsvtool"

    runHook postInstall
  '';

  meta = {
    description = "Pretty-print and convert TSV/JSON/YAML/TOML tabular data on the command line";
    homepage = "https://github.com/pschmitt/tsvtool";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ pschmitt ];
    mainProgram = "tsvtool";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
}
