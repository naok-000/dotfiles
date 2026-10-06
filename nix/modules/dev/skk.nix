{
  config,
  pkgs,
  lib,
  features,
  ...
}: let
  skkDataDir = ".local/skk";
  skkDir = "${config.home.homeDirectory}/${skkDataDir}";

  # One user dictionary per editor, deliberately not shared. DDSKK and
  # skkeleton both rewrite their user dictionary *wholesale* on every
  # registration (skk-save-jisyo-instantly, immediatelyDictionaryRW) without
  # locking, so on one file whichever saves last silently drops the other's
  # entries. DDSKK's "dictionary got smaller" prompt is a real data-loss
  # warning, so stop the collision rather than silence the check.
  #
  # Each side registers the other's file as a read-only search dictionary (see
  # emacs/lisp/my-japanese.el and nvim/lua/plugins/skkeleton.lua); new entries
  # show up on the next dictionary load, not instantly.
  userDictionaries = [
    "${skkDir}/skk-jisyo.utf8"
    "${skkDir}/skk-jisyo.skkeleton.utf8"
  ];

  # Upstream ships two EUC flavours: most dictionaries are euc-jp, but
  # SKK-JISYO.JIS3_4, .itaiji.JIS3_4, .JIS2004, .fullname, .zipcode and
  # .office.zipcode are euc-jis-2004, home of every JIS X 0213 character
  # (① ❶ ⓵ ㋐ ⓒ ...).
  #
  # Neither editor reads those natively. DDSKK assumes euc-jp and shows raw
  # bytes; skkeleton's encoding sniffer takes the JIS3_4 files for "UNICODE" and
  # decodes them as UTF-8, losing even the 見出し語. Naming euc-jis-2004 fixes
  # DDSKK but not skkeleton, whose encoding-japanese only knows JIS X 0208 plus
  # the NEC row, so ❶ ⓵ ⓒ would come back as "?".
  #
  # Converting to UTF-8 at build time is the only form both read. Doing it to
  # every dictionary, not just the six, keeps one coding system in both editor
  # configs instead of a per-file table. Converting to euc-jp would drop the
  # JIS X 0213 characters this exists to recover.
  #
  # The converter reads the coding cookie on line 1 instead of carrying a
  # hand-written list, and rewrites it so the file stays self-describing.
  toUtf8 = pkgs.writeText "skk-jisyo-to-utf8.py" ''
    import re
    import sys

    src, dst = sys.argv[1], sys.argv[2]
    raw = open(src, "rb").read()

    cookie = re.search(rb"coding: *([\w-]+)", raw.split(b"\n", 1)[0])
    encoding = cookie.group(1).decode() if cookie else "euc-jp"
    text = raw.decode(encoding.replace("-", "_"))
    if cookie:
        # Matched, not rebuilt: the cookie is allowed more than one space and
        # rebuilding it with exactly one would leave the old name in place.
        text = re.sub("coding: *" + re.escape(encoding), "coding: utf-8", text, count=1)

    open(dst, "w", encoding="utf-8").write(text)
  '';

  utf8Dictionary = file: source:
    pkgs.runCommand "${file}.utf8" {} ''
      ${pkgs.python3}/bin/python3 ${toUtf8} ${source} $out
    '';

  # Order is candidate priority: SKK-JISYO.L (everyday words) first,
  # SKK-JISYO.assoc (associative) last. macSKK's list is generated from this
  # one; the DDSKK and skkeleton lists are hand-mirrored in
  # emacs/lisp/my-japanese.el and nvim/lua/plugins/skkeleton.lua, so keep all
  # three in sync when adding a dictionary.
  dictionaries = [
    {
      package = "l";
      file = "SKK-JISYO.L";
    }
    {
      package = "itaiji";
      file = "SKK-JISYO.itaiji";
    }
    {
      package = "itaiji_jis3_4";
      file = "SKK-JISYO.itaiji.JIS3_4";
    }
    {
      package = "jis2";
      file = "SKK-JISYO.JIS2";
    }
    {
      package = "jis2004";
      file = "SKK-JISYO.JIS2004";
    }
    {
      package = "jis3_4";
      file = "SKK-JISYO.JIS3_4";
    }
    {
      package = "law";
      file = "SKK-JISYO.law";
    }
    {
      package = "mazegaki";
      file = "SKK-JISYO.mazegaki";
    }
    {
      package = "geo";
      file = "SKK-JISYO.geo";
    }
    {
      package = "station";
      file = "SKK-JISYO.station";
    }
    {
      package = "zipcode";
      file = "SKK-JISYO.zipcode";
    }
    {
      package = "zipcode";
      file = "SKK-JISYO.office.zipcode";
    }
    {
      package = "china_taiwan";
      file = "SKK-JISYO.china_taiwan";
    }
    {
      package = "okinawa";
      file = "SKK-JISYO.okinawa";
    }
    {
      package = "edict";
      file = "SKK-JISYO.edict";
    }
    {
      package = "propernoun";
      file = "SKK-JISYO.propernoun";
    }
    {
      package = "jinmei";
      file = "SKK-JISYO.jinmei";
    }
    {
      package = "fullname";
      file = "SKK-JISYO.fullname";
    }
    {
      package = "assoc";
      file = "SKK-JISYO.assoc";
    }
  ];

  utf8Dictionaries =
    map (dictionary: {
      inherit (dictionary) file;
      source =
        utf8Dictionary dictionary.file
        "${pkgs.skkDictionaries.${dictionary.package}}/share/skk/${dictionary.file}";
    })
    dictionaries;

  # macSKK's sandbox refuses symlinks out of its container, so this directory
  # gets real copies rather than the home.file symlinks the editors use
  # (upstream declined link support: mtgto/macSKK#234).
  macskkDir = "${config.home.homeDirectory}/Library/Containers/net.mtgto.inputmethod.macSKK/Data/Documents/Dictionaries";

  # encoding is a String.Encoding rawValue: 4 is .utf8, 3 is .japaneseEUC.
  # EUC goes through libiconv's EUC-JISX0213, which gives up on the combining
  # characters in SKK-JISYO.JIS3_4 (`ʌ́', U+028C U+0301) and drops the whole
  # dictionary at load (mtgto/macSKK#160, open). The converted UTF-8 files
  # sidestep that decoder.
  macskkDictionaries =
    pkgs.writeText "macskk-dictionaries.plist"
    (lib.generators.toPlist {escape = true;} (map (dictionary: {
        filename = dictionary.file;
        enabled = true;
        encoding = 4;
        type = "traditional";
        saveToUserDict = true;
      })
      utf8Dictionaries));
in {
  home.file =
    lib.listToAttrs
    (map (dictionary:
      lib.nameValuePair "${skkDataDir}/${dictionary.file}" {
        inherit (dictionary) source;
      })
    utf8Dictionaries);

  home.activation =
    {
      # Seed only. An existing dictionary is never touched, so this is safe to
      # re-run and safe to add a new dictionary to.
      skkUserDictionary =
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
    // lib.optionalAttrs (pkgs.stdenv.hostPlatform.isDarwin && features.gui) {
      # Only the dictionaries named above are written, so macSKK's own user
      # dictionary in the same directory is left alone. Unchanged files are
      # skipped rather than rewritten because macSKK watches the directory and
      # reloads every dictionary it sees touched.
      macskkDictionaries =
        lib.hm.dag.entryAfter [
          "writeBoundary"
        ] ''
          mkdir -p ${lib.escapeShellArg macskkDir}

          ${lib.concatMapStringsSep "\n" (dictionary: ''
              cmp -s ${dictionary.source} ${lib.escapeShellArg "${macskkDir}/${dictionary.file}"} \
                || run install -m 0444 ${dictionary.source} ${lib.escapeShellArg "${macskkDir}/${dictionary.file}"}
            '')
            utf8Dictionaries}

          run /usr/bin/defaults write net.mtgto.inputmethod.macSKK dictionaries "$(cat ${macskkDictionaries})"
        '';
    };
}
