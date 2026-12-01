# flake.nix
{
  description = "A Nix-flake-based Python development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    pyproject-nix = {
      url = "github:pyproject-nix/pyproject.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    uv2nix = {
      url = "github:pyproject-nix/uv2nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.pyproject-nix.follows = "pyproject-nix";
    };

    pyproject-build-systems = {
      url = "github:pyproject-nix/build-system-pkgs";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.pyproject-nix.follows = "pyproject-nix";
      inputs.uv2nix.follows = "uv2nix";
    };
  };

  outputs = inputs:
  let
    inherit (inputs.nixpkgs) lib;

    supportedSystems = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
    forEachSupportedSystem = f: lib.genAttrs supportedSystems (
      system: f {
        pkgs = import inputs.nixpkgs { inherit system; };
      }
    );

    workspace = inputs.uv2nix.lib.workspace.loadWorkspace { workspaceRoot = ./.; };
    workspaceOverlay = workspace.mkPyprojectOverlay { sourcePreference = "wheel"; };
  in
  {
    devShells = forEachSupportedSystem (
      { pkgs }:
      let
        python = pkgs.python314;
        pythonBase = pkgs.callPackage inputs.pyproject-nix.build.packages { inherit python; };
        pythonSet = pythonBase.overrideScope (
          lib.composeManyExtensions [
            inputs.pyproject-build-systems.overlays.wheel
            workspaceOverlay
          ]
        );
        virtualenv = pythonSet.mkVirtualEnv "venv" workspace.deps.all;
      in
      {
        default = pkgs.mkShellNoCC {
          packages = [ virtualenv pkgs.uv ];

          env = {
            UV_NO_SYNC = "1";
            UV_PYTHON = pythonSet.python.interpreter;
            UV_PYTHON_DOWNLOADS = "never";
          };

          shellHook = ''
            unset PYTHONPATH
          '';
        };
      }
    );
  };
}
