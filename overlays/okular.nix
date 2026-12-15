final: prev:

{
  okular-unified = final.symlinkJoin {
    name = "okular-unified-${prev.kdePackages.okular.version}";

    paths = [
      prev.kdePackages.okular
    ];

    nativeBuildInputs = [
      final.python3
      final.desktop-file-utils
    ];

    postBuild = ''
      python3 - "$out/share/applications" <<'PY'
      import configparser
      import sys
      from pathlib import Path

      directory = Path(sys.argv[1])
      main = directory / "org.kde.okular.desktop"
      entries = sorted(
          directory.glob("okularApplication_*.desktop")
      )

      if not main.is_file():
          raise RuntimeError(
              "Okular main desktop entry not found"
          )

      def read_desktop(path):
          parser = configparser.ConfigParser(
              interpolation=None,
              strict=False
          )

          parser.optionxform = str
          parser.read(path, encoding="utf-8")

          return parser["Desktop Entry"]

      mime_types = set()

      main_entry = read_desktop(main)
      expected_exec = main_entry.get("Exec")

      for path in [main, *entries]:
          entry = read_desktop(path)

          # Do not silently merge incompatible launchers.
          if entry.get("Exec") != expected_exec:
              raise RuntimeError(
                  f"Incompatible Exec field: {path.name}"
              )

          mime_types.update(
              value.strip()
              for value in entry.get(
                  "MimeType", ""
              ).split(";")
              if value.strip()
          )

      mime_line = (
          "MimeType="
          + ";".join(sorted(mime_types))
          + ";"
      )

      # Preserve translations, actions and other metadata.
      lines = main.read_text(
          encoding="utf-8"
      ).splitlines()

      result = []
      in_main = False
      replaced = False

      for line in lines:
          if line.startswith("["):
              if in_main and not replaced:
                  result.append(mime_line)
                  replaced = True

              in_main = line == "[Desktop Entry]"

          if in_main and line.startswith("MimeType="):
              if not replaced:
                  result.append(mime_line)
                  replaced = True
              continue

          result.append(line)

      if not replaced:
          result.append(mime_line)

      # Remove the symlink before writing.
      # Never modify the original Nix store file.
      main.unlink()

      main.write_text(
          "\n".join(result) + "\n",
          encoding="utf-8"
      )

      # Remove redundant desktop launchers only.
      for path in entries:
          path.unlink()
          print(f"[OKULAR] Removed {path.name}")

      print(
          f"[OKULAR] Merged {len(entries) + 1} "
          f"desktop entries"
      )

      print(
          f"[OKULAR] Registered {len(mime_types)} "
          f"MIME types"
      )
      PY

      desktop-file-validate \
        "$out/share/applications/org.kde.okular.desktop"

      update-desktop-database "$out/share/applications"
    '';

    meta = prev.kdePackages.okular.meta;
  };
}
