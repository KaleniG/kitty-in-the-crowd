# The same module for NixOS and Home Manager; they only differ in where packages go.
packagesPath:
{ config, lib, pkgs, ... }:

let
  cfg = config.programs.kitty-in-the-crowd;
in
{
  options.programs.kitty-in-the-crowd = {
    enable = lib.mkEnableOption "Kitty in the Crowd, an Android game, in a small Android machine. The game itself is installed afterwards, with `kitty-in-the-crowd install`";

    gameFolder = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "$HOME/Games/KittyInTheCrowd";
      description = "The folder the game and its progress are kept in. null means ~/.local/share/kitty-in-the-crowd.";
    };

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../package.nix { inherit (cfg) gameFolder; };
      defaultText = lib.literalExpression "pkgs.callPackage ./package.nix { inherit (config.programs.kitty-in-the-crowd) gameFolder; }";
      description = "The package with the launcher, the app menu entry and the icon.";
    };
  };

  config = lib.mkIf cfg.enable (lib.setAttrByPath packagesPath [ cfg.package ]);
}
