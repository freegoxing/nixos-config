{ pkgs, ... }:

let
  dictionaries = pkgs.symlinkJoin {
    name = "texstudio-dictionaries";

    paths = with pkgs.hunspellDicts; [
      en_US
      en_GB-ise
    ];
  };
in
{
  home.packages = with pkgs; [
    texstudio
    hunspell
    languagetool
  ];

  # Hunspell 拼写检查字典
  xdg.dataFile."texstudio/dictionaries".source = "${dictionaries}/share/hunspell";

  # Thesaurus 同义词数据库
  xdg.dataFile."texstudio/thesaurus".source = "${pkgs.texstudio}/share/texstudio";

  # LanguageTool 本地语法检查服务
  systemd.user.services.languagetool = {
    Unit = {
      Description = "LanguageTool Grammar Checking Server";
    };

    Service = {
      Type = "simple";
      ExecStart = "${pkgs.languagetool}/bin/languagetool-http-server --port 8081";

      Restart = "on-failure";
      RestartSec = 5;
      NoNewPrivileges = true;
    };

    Install = {
      WantedBy = [ "default.target" ];
    };
  };
}
