_final: prev: {
  quartus-prime-lite-custom = prev.quartus-prime-lite.override {
    supportedDevices = [
      "Cyclone V"
    ];

    withQuesta = true;
  };
}
