{ lib, buildNpmPackage, fetchFromGitHub, nodejs_24 }:

buildNpmPackage {
  pname = "devrage";
  version = "0.6.6";

  src = fetchFromGitHub {
    owner = "gricha";
    repo = "devrage";
    rev = "f4bf2dbc303990a36de2567d90230d460f29338f";
    hash = "sha256-FqHuVFVd39il0qccWoK3UGU5O7tLNlY6FMSzFExcn4g=";
  };

  npmDepsHash = "sha256-y7+V46Uj/40vws2X9omF6uMBtqU/PVe1oTaLFiHszms=";
  nodejs = nodejs_24;

  npmFlags = [ "--ignore-scripts" ];

  # Node provides SQLite. Keep esbuild's platform package for the build only.
  npmPruneFlags = [ "--omit=optional" ];

  meta = {
    description = "Measure rage, token costs, and AI slop in coding-agent sessions";
    homepage = "https://github.com/gricha/devrage";
    license = lib.licenses.mit;
    mainProgram = "devrage";
    platforms = lib.platforms.linux;
  };
}
