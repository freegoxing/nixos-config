_final: prev: {
  quartus-prime-lite-custom =
    (prev.quartus-prime-lite.override {
      supportedDevices = [
        "Cyclone V"
      ];

      withQuesta = false;
    }).overrideAttrs
      (old: {
        nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [
          prev.desktop-file-utils
        ];

        postFixup = (old.postFixup or "") + ''
          desktopFile="$out/share/applications/quartus-prime-lite.desktop"

          desktop-file-edit \
            --set-key=Exec \
            --set-value="quartus %f" \
            "$desktopFile"

          desktop-file-edit \
            --add-mime-type="application/x-quartus-project" \
            "$desktopFile"

          desktop-file-validate "$desktopFile"
        '';
      });
}
