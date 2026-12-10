{
  lib,
  flutter,
}:

flutter.buildFlutterApplication {
  pname = "seaman";
  version = "0.1.0";

  # Only what the build needs, so that local build output (build/,
  # .dart_tool/) never ends up in the derivation.
  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [
      ../lib
      ../linux
      ../analysis_options.yaml
      ../l10n.yaml
      ../pubspec.yaml
      ../pubspec.lock
    ];
  };

  # Reads pubspec.lock at evaluation time (import from derivation).
  autoPubspecLock = ../pubspec.lock;

  postInstall = ''
    install -Dm644 linux/packaging/dev.leogouveia.Seaman.desktop \
      -t $out/share/applications
    install -Dm644 linux/packaging/dev.leogouveia.Seaman.metainfo.xml \
      -t $out/share/metainfo
    install -Dm644 linux/packaging/icons/dev.leogouveia.Seaman.svg \
      -t $out/share/icons/hicolor/scalable/apps
    mkdir -p $out/share/icons/hicolor
    cp -r linux/packaging/icons/hicolor/. $out/share/icons/hicolor/
  '';

  meta = {
    description = "Manage custom browser search engines";
    mainProgram = "seaman";
    platforms = lib.platforms.linux;
  };
}
