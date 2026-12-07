_final: prev: {
  # Only include Java 21 to reduce the runtime closure size.
  prismlauncher = prev.prismlauncher.override {
    jdks = with prev; [
      jdk21
    ];
  };
}
