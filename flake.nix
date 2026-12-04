{
  description = "prometheus-wai";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs?ref=nixos-26.11";
    pre-commit-hooks.url = "github:cachix/pre-commit-hooks.nix";
    release-to-hackage.url = "github:NorfairKing/release-to-hackage";
  };

  outputs =
    { self
    , nixpkgs
    , pre-commit-hooks
    , release-to-hackage
    }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        overlays = [ (import ./nix/overlay.nix) ];
      };
    in
    {
      overlays.${system} = import ./nix/overlay.nix;
      packages.${system} = {
        default = pkgs.haskellPackages.prometheus-wai;
        release-to-hackage = release-to-hackage.lib.${system}.makeHackageRelease {
          packages = { inherit (pkgs.haskellPackages) prometheus-wai; };
        };
      };
      checks.${system} = {
        release = self.packages.${system}.default;
        shell = self.devShells.${system}.default;
        pre-commit = pre-commit-hooks.lib.${system}.run {
          src = ./.;
          hooks = {
            hlint.enable = true;
            hpack.enable = true;
            ormolu.enable = true;
            nixpkgs-fmt.enable = true;
            nixpkgs-fmt.excludes = [ ".*/default.nix" ];
            deadnix.enable = true;
            deadnix.excludes = [ ".*/default.nix" ];
            cabal2nix.enable = true;
          };
        };
      };
      devShells.${system}.default = pkgs.haskellPackages.shellFor {
        name = "prometheus-wai-shell";
        packages = p: [ p.prometheus-wai ];
        withHoogle = true;
        doBenchmark = true;
        buildInputs = with pkgs; [
          cabal-install
          zlib
        ] ++ self.checks.${system}.pre-commit.enabledPackages;
        shellHook = self.checks.${system}.pre-commit.shellHook;
      };
    };
}
