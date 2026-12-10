final: prev:

{
  steam = prev.steam.override {
    buildFHSEnv =
      args:
      prev.buildFHSEnv (
        args
        // {
          extraBwrapArgs = builtins.map (
            arg:
            if arg == "--bind /etc/zoneinfo /usr/share/zoneinfo" then
              "--ro-bind /usr/share/zoneinfo /usr/share/zoneinfo"
            else
              arg
          ) (args.extraBwrapArgs or [ ]);
        }
      );

    extraEnv = {
      TZDIR = "/usr/share/zoneinfo";
    };
  };
}
