{
  config,
  pkgs,
  lib,
  ...
}: let
  skkDataDir = ".local/skk";
  skkDir = "${config.home.homeDirectory}/${skkDataDir}";
  skkUserDictionary = "skk-jisyo.utf8";
  userDictionary = "${skkDir}/${skkUserDictionary}";

  # SKK dictionary packages mapped to the files taken from each one. The same
  # file list is mirrored in emacs/lisp/my-japanese.el for DDSKK; keep both in
  # sync when adding a dictionary.
  dictionaries = {
    l = ["SKK-JISYO.L"];
    itaiji = ["SKK-JISYO.itaiji"];
    itaiji_jis3_4 = ["SKK-JISYO.itaiji.JIS3_4"];
    jis2 = ["SKK-JISYO.JIS2"];
    jis2004 = ["SKK-JISYO.JIS2004"];
    jis3_4 = ["SKK-JISYO.JIS3_4"];
    law = ["SKK-JISYO.law"];
    mazegaki = ["SKK-JISYO.mazegaki"];
    geo = ["SKK-JISYO.geo"];
    station = ["SKK-JISYO.station"];
    zipcode = ["SKK-JISYO.zipcode" "SKK-JISYO.office.zipcode"];
    china_taiwan = ["SKK-JISYO.china_taiwan"];
    okinawa = ["SKK-JISYO.okinawa"];
    edict = ["SKK-JISYO.edict"];
    propernoun = ["SKK-JISYO.propernoun"];
    jinmei = ["SKK-JISYO.jinmei"];
    fullname = ["SKK-JISYO.fullname"];
  };

  dictionaryFiles =
    lib.concatLists
    (lib.mapAttrsToList (
        package: files:
          map (file: {
            name = "${skkDataDir}/${file}";
            value.source = "${pkgs.skkDictionaries.${package}}/share/skk/${file}";
          })
          files
      )
      dictionaries);
in {
  home.file = lib.listToAttrs dictionaryFiles;

  home.activation.skkUserDictionary =
    lib.hm.dag.entryAfter [
      "writeBoundary"
    ] ''
            mkdir -p "${skkDir}"

            if [[ ! -e "${userDictionary}" ]]; then
              cat > "${userDictionary}" <<'EOF'
      ;; okuri-ari entries.
      ;; okuri-nasi entries.
      EOF
            fi
    '';
}
