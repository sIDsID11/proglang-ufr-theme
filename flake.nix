{
  description = "Uni Freiburg themes for editors, terminals, OpenCode, and GNOME";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

  outputs = { nixpkgs, ... }: import ./nix { inherit nixpkgs; };
}
