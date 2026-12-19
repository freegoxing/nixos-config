_final: prev: {
  quartus-prime-lite-custom = prev.quartus-prime-lite.override {
    supportedDevices = [
      "Cyclone V"
    ];

    withQuesta = false;

    makeDesktopItem =
      args:
      prev.makeDesktopItem (
        args
        // {
          exec = "quartus %f";

          mimeTypes = (args.mimeTypes or [ ]) ++ [
            "application/x-quartus-project"
          ];
        }
      );
  };
}
