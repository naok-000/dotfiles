{
  config,
  pkgs,
  lib,
  ...
}: let
  skkDataDir = ".local/skk";
  skkDir = "${config.home.homeDirectory}/${skkDataDir}";

  # One user dictionary per editor, deliberately not shared. DDSKK and
  # skkeleton both rewrite their user dictionary *wholesale* on every
  # registration -- DDSKK because of skk-save-jisyo-instantly, skkeleton
  # because of its immediatelyDictionaryRW default -- and neither takes a lock.
  # Pointed at one file they overwrite each other, and whichever saves last
  # silently drops the other's entries. DDSKK is the only one that notices: its
  # skk-check-size-and-do-save-jisyo compares what it is about to write against
  # the file on disk and asks whether to save a dictionary that "got smaller".
  # That prompt is a real data-loss warning, not noise, so the fix is to stop
  # the collision rather than to silence the check.
  #
  # The two still see each other's words: each side registers the other's file
  # as a read-only search dictionary. See emacs/lisp/my-japanese.el and
  # nvim/lua/plugins/skkeleton.lua -- new entries show up there on the next
  # dictionary load, not instantly.
  #
  # ddskk keeps the historical file name so its existing dictionary carries
  # over untouched.
  userDictionaries = [
    "${skkDir}/skk-jisyo.utf8"
    "${skkDir}/skk-jisyo.skkeleton.utf8"
  ];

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

  # Seed only. An existing dictionary is never touched, so this is safe to
  # re-run and safe to add a new dictionary to.
  home.activation.skkUserDictionary =
    lib.hm.dag.entryAfter [
      "writeBoundary"
    ] ''
      mkdir -p "${skkDir}"

      for jisyo in ${lib.escapeShellArgs userDictionaries}; do
        if [[ ! -e "$jisyo" ]]; then
          printf '%s\n' ';; okuri-ari entries.' ';; okuri-nasi entries.' > "$jisyo"
        fi
      done
    '';
}
