{
  description = "Krishnan's NixOS configurations";

  outputs = inputs:
  let
    root = ./.;
    forEachSystem = import ./utils/for-each-system.nix { inherit inputs; };
  in
  {
    nixosConfigurations = {
      krishnan-lap = import ./systems/krishnan-lap { inherit inputs root; };
      krishnan-pc = import ./systems/krishnan-pc { inherit inputs root; };
      krishnan-vivo = import ./systems/krishnan-vivo { inherit inputs root; };
      krishnan-mew = import ./systems/krishnan-mew { inherit inputs root; };
    };

    homeConfigurations = {
      krishnan-ews = import ./systems/krishnan-ews { inherit inputs root; };
      krishnan-janux = import ./systems/krishnan-janux { inherit inputs root; };
    };

    packages = forEachSystem (
      { pkgs }: rec {
        aethersdr = pkgs.callPackage ./custom/aethersdr.nix { };
        devrage = pkgs.callPackage ./custom/devrage.nix { };
        fastx-client = pkgs.qt6Packages.callPackage ./custom/fastx-client.nix { };
        jellybox = pkgs.callPackage ./custom/jellybox.nix { };
        shurectl = pkgs.callPackage ./custom/shurectl.nix { };
        vrgb = pkgs.callPackage ./custom/vrgb.nix { };
        vrgb-rainbow = pkgs.callPackage ./custom/vrgb-rainbow.nix { inherit vrgb; };
      }
    );

    formatter = forEachSystem ({ pkgs }: import ./formatter { inherit pkgs; });
  };

  inputs = {
    self.submodules = true;

    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    import-tree.url = "github:vic/import-tree";

    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    impermanence = {
      url = "github:nix-community/impermanence";
      # Needed for development, not for actual usage
      inputs.nixpkgs.follows = "";
      inputs.home-manager.follows = "";
    };

    # UEFI Secure Boot
    # https://github.com/nix-community/lanzaboote/blob/master/docs/QUICK_START.md
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v0.4.3";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-flatpak.url = "github:gmodena/nix-flatpak?ref=latest";

    vscode-server.url = "github:nix-community/nixos-vscode-server";

    ronix.url = "github:caniko/ronix";

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  # nixConfig = {
  #   extra-substituters = [
  #     "https://krishnans2006.cachix.org"
  #   ];
  #   extra-trusted-public-keys = [
  #     "krishnans2006.cachix.org-1:5b8KqUYksvFF2jmMFJuC7k/xxm5q/ZpoQlC95IgUe84="
  #   ];
  # };
}
