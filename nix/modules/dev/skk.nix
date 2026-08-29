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

  # Upstream ships these dictionaries in two different EUC flavours: most are
  # euc-jp, but SKK-JISYO.JIS3_4, .itaiji.JIS3_4, .JIS2004, .fullname, .zipcode
  # and .office.zipcode are euc-jis-2004, which is where every JIS X 0213
  # character lives -- ① ❶ ⓵ ㋐ ⓒ and the rest of the 丸数字/丸文字 block.
  #
  # Neither editor could read those. DDSKK was told euc-jp for every file, so
  # the candidates came back as raw bytes; skkeleton was told nothing, and its
  # encoding sniffer calls the JIS3_4 files "UNICODE", falls off the end of its
  # own name table and decodes them as UTF-8, losing even the 見出し語. Naming
  # euc-jis-2004 explicitly fixes DDSKK but not skkeleton: it decodes EUC
  # through encoding-japanese, which only knows JIS X 0208 plus the NEC row, so
  # ❶ ⓵ ⓒ would still come back as "?".
  #
  # Converting at build time is the only thing both can read, and doing it to
  # every dictionary rather than just the six means one coding system in both
  # editor configs instead of a per-file table to keep in sync. euc-jp is not
  # an option in the other direction: JIS X 0213 characters have no euc-jp
  # representation, so it would drop exactly what this is here to recover.
  #
  # The coding cookie on line 1 is what says which flavour a file is, so the
  # converter reads it rather than carrying a hand-written list, and rewrites
  # it on the way out so the file stays self-describing.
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

  # Which dictionary comes from which nixpkgs package. Ordered, because the
  # order is the candidate priority: SKK-JISYO.L carries the everyday words and
  # goes first, SKK-JISYO.assoc is associative and goes last. macSKK's
  # dictionary list is generated from this list below, so it stays in the same
  # order; the DDSKK and skkeleton lists are hand-mirrored in
  # emacs/lisp/my-japanese.el and nvim/lua/plugins/skkeleton.lua. Keep all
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

  # macSKK is sandboxed and reads dictionaries only from this one directory
  # inside its own container. Symbolic links out of the container are refused
  # by the sandbox, which is why this gets real copies rather than the
  # home.file symlinks the editors use -- upstream declined to support links
  # for exactly this reason (mtgto/macSKK#234).
  macskkDir = "${config.home.homeDirectory}/Library/Containers/net.mtgto.inputmethod.macSKK/Data/Documents/Dictionaries";

  # encoding is a String.Encoding rawValue. 4 is .utf8, which macSKK decodes
  # directly; 3 is .japaneseEUC, which it routes through libiconv's
  # EUC-JISX0213. That path cannot read SKK-JISYO.JIS3_4 at all -- libiconv
  # gives up on the combining characters in it (`ʌ́', U+028C U+0301), so the
  # whole dictionary is dropped at load time (mtgto/macSKK#160, open). Feeding
  # macSKK the already-converted UTF-8 files sidesteps that decoder entirely.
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
