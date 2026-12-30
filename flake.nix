{
  description = "Kitty in the Crowd, an Android game, on a PC with keyboard, mouse or gamepad";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      packages.${system} = rec {
        kitty-in-the-crowd = pkgs.callPackage ./package.nix { };
        default = kitty-in-the-crowd;
      };

      overlays.default = final: _prev: {
        kitty-in-the-crowd = final.callPackage ./package.nix { };
      };

      # programs.kitty-in-the-crowd.enable = true;
      nixosModules.default = import ./nix/module.nix [ "environment" "systemPackages" ];
      homeManagerModules.default = import ./nix/module.nix [ "home" "packages" ];

      checks.${system} = {
        build = self.packages.${system}.default;
        shellcheck = pkgs.runCommand "shellcheck" { } ''
          ${pkgs.shellcheck}/bin/shellcheck ${./kitty-in-the-crowd} ${./make-zip} ${./android/build.sh}
          touch $out
        '';
      };
    };
}
