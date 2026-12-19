{
  config,
  lib,
  pkgs,
  ...
}:

let
  # Bottles Dynamic Launcher desktop ID.
  # SHA1("<bottle>.<program>")
  bottlesDesktop =
    bottle: program:
    "com.usebottles.bottles.App_${builtins.hashString "sha1" "${bottle}.${program}"}.desktop";

  # MIME types and application icon mappings.
  mappings = {
    drawio = {
      desktop = "drawio.desktop";

      types = [
        {
          mime = "application/vnd.jgraph.mxfile";
          comment = "Draw.io Diagram";
          patterns = [ "*.drawio" ];
          parent = "text/plain";
        }
      ];
    };

    proteus = {
      desktop = bottlesDesktop "Proteus" "PDS";

      types = [
        {
          mime = "application/x-proteus-project";
          comment = "Proteus Project";
          patterns = [ "*.pdsprj" ];
          parent = "application/zip";
        }
        {
          mime = "application/x-proteus-workspace";
          comment = "Proteus Workspace";
          patterns = [ "*.pdsprj.*.workspace" ];
          parent = "application/xml";
        }
      ];
    };

    multisim = {
      desktop = bottlesDesktop "Multisim" "multisim";

      types = [
        {
          mime = "application/x-multisim";
          comment = "Multisim Circuit Design";

          patterns = [
            "*.ms10"
            "*.ms11"
            "*.ms12"
            "*.ms13"
            "*.ms14"
            "*.ms10 (Security copy)"
            "*.ms11 (Security copy)"
            "*.ms12 (Security copy)"
            "*.ms13 (Security copy)"
            "*.ms14 (Security copy)"
          ];
        }
      ];
    };

    keil = {
      desktop = bottlesDesktop "keil5" "UV4";

      types = [
        {
          mime = "application/x-keil-project";
          comment = "Keil uVision Project";

          patterns = [
            "*.uvproj"
            "*.uvprojx"
          ];

          parent = "application/xml";
        }
        {
          mime = "application/x-keil-options";
          comment = "Keil uVision Options";

          patterns = [
            "*.uvopt"
            "*.uvoptx"
          ];

          parent = "application/xml";
        }
        {
          mime = "application/x-keil-workspace";
          comment = "Keil uVision Workspace";

          patterns = [
            "*.uvgui"
            "*.uvgui.*"
            "*.uvguix"
            "*.uvguix.*"
          ];

          parent = "application/xml";
        }
      ];
    };

    quartus = {
      desktop = "quartus-prime-lite.desktop";

      types = [
        {
          mime = "application/x-quartus-project";
          comment = "Quartus Project";
          patterns = [ "*.qpf" ];
          parent = "text/plain";
        }
        {
          mime = "application/x-quartus-settings";
          comment = "Quartus Settings";
          patterns = [ "*.qsf" ];
          parent = "text/plain";
        }
        {
          mime = "application/x-quartus-schematic";
          comment = "Quartus Schematic";
          patterns = [ "*.bdf" ];
          parent = "text/plain";
        }
        {
          mime = "application/x-quartus-workspace";
          comment = "Quartus Workspace";
          patterns = [ "*.qws" ];
        }
        {
          mime = "application/x-quartus-ip";
          comment = "Quartus IP Configuration";
          patterns = [ "*.qip" ];
          parent = "text/plain";
        }
        {
          mime = "application/x-quartus-memory-init";
          comment = "Quartus Memory Initialization File";
          patterns = [ "*.mif" ];
          parent = "text/plain";
        }
        {
          mime = "application/x-quartus-sram-object";
          comment = "Quartus SRAM Object File";
          patterns = [ "*.sof" ];
        }
        {
          mime = "application/x-quartus-programmer-object";
          comment = "Quartus Programmer Object File";
          patterns = [ "*.pof" ];
        }
        {
          mime = "application/x-quartus-programmer-chain";
          comment = "Quartus Programmer Chain Description";
          patterns = [ "*.cdf" ];
          parent = "text/plain";
        }
        {
          mime = "application/x-synopsys-design-constraints";
          comment = "Synopsys Design Constraints";
          patterns = [ "*.sdc" ];
          parent = "text/plain";
        }
      ];
    };
  };

  mappingFile = pkgs.writeText "mime-icon-mappings.json" (builtins.toJSON mappings);

  generator = pkgs.writeText "generate-mime-icons.py" ''
    import configparser
    import json
    import os
    import struct
    import sys
    import tempfile
    import xml.etree.ElementTree as ET
    from pathlib import Path


    home = Path.home()

    data_home = Path(
        os.environ.get(
            "XDG_DATA_HOME",
            str(home / ".local/share")
        )
    )

    # XDG application search paths.
    data_dirs = list(dict.fromkeys([
        data_home,

        *[
            Path(path)
            for path in os.environ.get(
                "XDG_DATA_DIRS",
                "/usr/local/share:/usr/share"
            ).split(":")
            if path
        ],

        home / ".nix-profile/share",

        home / ".local/state/nix/profiles/profile/share",

        Path("/nix/var/nix/profiles/default/share"),

        Path("/usr/local/share"),

        Path("/usr/share"),
    ]))

    portal_dir = (
        data_home
        / "xdg-desktop-portal"
        / "applications"
    )

    mime_dir = data_home / "mime/packages"

    icon_dir = data_home / "icons/hicolor"

    mime_dir.mkdir(
        parents=True,
        exist_ok=True
    )

    icon_dir.mkdir(
        parents=True,
        exist_ok=True
    )

    prefix = "hm-mime-"

    generated_links = set()

    with open(sys.argv[1], encoding="utf-8") as file:
        mappings = json.load(file)

    root = ET.Element("mime-info", {
        "xmlns":
            "http://www.freedesktop.org/standards/shared-mime-info"
    })


    def find_desktop(desktop_id):
        # Prefer the official Bottles Dynamic Launcher.
        if desktop_id.startswith(
            "com.usebottles.bottles.App_"
        ):
            path = portal_dir / desktop_id

            if path.is_file():
                return path

        # Standard XDG application directories.
        for directory in data_dirs:
            path = (
                directory
                / "applications"
                / desktop_id
            )

            if path.is_file():
                return path

        # Other Portal-managed launchers.
        path = portal_dir / desktop_id

        if path.is_file():
            return path

        return None


    def read_icon(desktop_file):
        parser = configparser.ConfigParser(
            interpolation=None,
            strict=False
        )

        parser.read(
            desktop_file,
            encoding="utf-8"
        )

        return parser.get(
            "Desktop Entry",
            "Icon",
            fallback=""
        ).strip()


    def get_icon_size(source):
        suffix = source.suffix.lower()

        if suffix == ".svg":
            return "scalable"

        if suffix != ".png":
            raise ValueError(
                f"Unsupported icon format: {suffix}"
            )

        with source.open("rb") as file:
            header = file.read(24)

        if (
            len(header) != 24
            or header[:8] != b"\x89PNG\r\n\x1a\n"
            or header[12:16] != b"IHDR"
        ):
            raise ValueError(
                f"Invalid PNG: {source}"
            )

        width, height = struct.unpack(
            ">II",
            header[16:24]
        )

        if width == 0 or height == 0:
            raise ValueError(
                f"Invalid image dimensions: {source}"
            )

        # Standard hicolor icon sizes.
        sizes = [
            16, 22, 24, 32, 36, 48, 64,
            72, 96, 128, 192, 256, 512
        ]

        nominal = min(
            sizes,
            key=lambda n: abs(n - max(width, height))
        )

        return f"{nominal}x{nominal}"


    def resolve_icon(name, icon):
        # Named theme icons are reused directly.
        if not os.path.isabs(icon):
            return icon

        source = Path(icon)

        if not source.is_file():
            raise FileNotFoundError(
                f"Icon source does not exist: {source}"
            )

        size = get_icon_size(source)

        icon_name = prefix + name

        target = (
            icon_dir
            / size
            / "apps"
            / (icon_name + source.suffix.lower())
        )

        target.parent.mkdir(
            parents=True,
            exist_ok=True
        )

        # Reuse an existing correct symlink.
        if target.is_symlink():
            if target.readlink() != source:
                target.unlink()
                target.symlink_to(source)

        elif target.exists():
            raise FileExistsError(
                f"Refusing to overwrite: {target}"
            )

        else:
            target.symlink_to(source)

        generated_links.add(target)

        print(f"[ICON] {target.name} -> {source}")

        return icon_name


    def register_type(rule, icon=None):
        node = ET.SubElement(root, "mime-type", {
            "type": rule["mime"]
        })

        if "comment" in rule:
            ET.SubElement(
                node,
                "comment"
            ).text = rule["comment"]

        for pattern in rule.get("patterns", []):
            ET.SubElement(node, "glob", {
                "pattern": pattern,
                "weight": "80"
            })

        if "parent" in rule:
            ET.SubElement(node, "sub-class-of", {
                "type": rule["parent"]
            })

        if icon:
            ET.SubElement(node, "icon", {
                "name": icon
            })

        print(
            f"[MIME] {rule['mime']} -> "
            f"{icon or 'default icon'}"
        )


    # Resolve application icons and register MIME types.
    for name, mapping in mappings.items():
        icon = None

        try:
            desktop = find_desktop(
                mapping["desktop"]
            )

            if desktop is None:
                raise FileNotFoundError(
                    f"Desktop entry not found: "
                    f"{mapping['desktop']}"
                )

            print(f"[DESKTOP] {name}: {desktop}")

            source_icon = read_icon(desktop)

            if not source_icon:
                raise ValueError(
                    "Desktop entry has no Icon field"
                )

            icon = resolve_icon(
                name,
                source_icon
            )

        except (
            OSError,
            ValueError,
            configparser.Error
        ) as exc:
            print(
                f"[MIME] WARN {name}: {exc}",
                file=sys.stderr
            )

        # MIME registration is independent of icon availability.
        for rule in mapping["types"]:
            register_type(rule, icon)


    # Atomically update the generated MIME definition.
    output = mime_dir / "hm-file-icons.xml"

    ET.indent(root)

    temporary = None

    try:
        with tempfile.NamedTemporaryFile(
            dir=mime_dir,
            prefix=".hm-file-icons-",
            suffix=".tmp",
            delete=False
        ) as file:
            temporary = Path(file.name)

            ET.ElementTree(root).write(
                file,
                encoding="utf-8",
                xml_declaration=True
            )

        os.chmod(temporary, 0o644)

        os.replace(temporary, output)

    finally:
        if temporary is not None:
            temporary.unlink(missing_ok=True)


    # Remove obsolete symlinks generated by this module.
    for path in icon_dir.glob(
        f"*/apps/{prefix}*"
    ):
        if (
            path.is_symlink()
            and path not in generated_links
        ):
            path.unlink()

            print(f"[MIME] CLEAN {path}")


    # Notify icon theme implementations of changes.
    os.utime(icon_dir, None)

    print("[MIME] Icon mappings generated")
  '';

  updateMimeIcons = pkgs.writeShellScript "update-mime-icons" ''
    set -eu

    export XDG_DATA_HOME=${lib.escapeShellArg config.xdg.dataHome}

    ${pkgs.python3}/bin/python3 \
      ${generator} \
      ${mappingFile}

    ${pkgs.shared-mime-info}/bin/update-mime-database \
      "$XDG_DATA_HOME/mime"

    echo "[MIME] Database updated"
  '';

in
{
  xdg.enable = true;

  home.activation.updateMimeIcons = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run ${updateMimeIcons}
  '';
}
