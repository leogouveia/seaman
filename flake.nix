{
  description = "Seaman: manage custom browser search engines";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      forAllSystems = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-linux"
      ];
    in
    {
      packages = forAllSystems (system: {
        default = nixpkgs.legacyPackages.${system}.callPackage ./nix/package.nix { };
      });

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            packages = with pkgs; [
              flutter
              pkg-config
              # Only needed to regenerate the mozlz4 test fixtures (tool/).
              (python3.withPackages (ps: [ ps.lz4 ]))
            ];
            # An app started from this shell (`flutter run`) has no wrapper to
            # point GTK at its GSettings schemas, and GTK aborts the process
            # when the file chooser can't find org.gtk.Settings.FileChooser.
            # The packaged app gets the same paths from wrapGAppsHook3.
            shellHook = ''
              export XDG_DATA_DIRS="${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}:${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}:$XDG_DATA_DIRS"
            '';
          };
        }
      );
    };
}
