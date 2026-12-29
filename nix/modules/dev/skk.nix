{
  config,
  pkgs,
  lib,
  features,
  ...
}: let
  skkDataDir = ".local/skk";
  skkDir = "${config.home.homeDirectory}/${skkDataDir}";

  # One user dictionary per editor: DDSKK and skkeleton both rewrite theirs
  # wholesale on every registration, without locking, so on a shared file
  # whichever saves last silently drops the other's entries. Each registers the
  # other's file as a read-only search dictionary (emacs/lisp/my-japanese.el,
  # nvim/lua/plugins/skkeleton.lua), picked up on its next dictionary load.
  userDictionaries = [
    "${skkDir}/skk-jisyo.utf8"
    "${skkDir}/skk-jisyo.skkeleton.utf8"
  ];

  # Every dictionary is converted to UTF-8 at build time. Upstream ships
  # SKK-JISYO.JIS3_4, .itaiji.JIS3_4, .JIS2004, .fullname, .zipcode and
  # .office.zipcode as euc-jis-2004, home of the JIS X 0213 characters
  # (① ❶ ⓵ ㋐ ⓒ ...), which neither editor reads as shipped. Naming the
  # encoding would fix DDSKK but not skkeleton, whose decoder only knows
  # JIS X 0208 plus the NEC row. UTF-8 is the one form both read; converting
  # every dictionary, not just the six, keeps one coding system in both editor
  # configs, and converting to euc-jp would drop the characters this exists to
  # recover.
  #
  # The converter reads the coding cookie on line 1 instead of carrying a
  # hand-written list, and rewrites it so the file stays self-describing.
  #
  # It also re-sorts the entries. Upstream sorts them by EUC-JP bytes, which
  # differ from UTF-8 order around ー and some symbols, and libskk
  # (fcitx5-skk) binary-searches the file in its own byte order: as shipped,
  # it misses about 2,500 SKK-JISYO.L headwords, れいがい among them.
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

    # Code point order is UTF-8 byte order. Okuri-ari entries run descending,
    # as upstream and the binary searches expect.
    ari_marker, nasi_marker = ";; okuri-ari entries.\n", ";; okuri-nasi entries.\n"
    head, entries = text.split(ari_marker, 1)
    ari, nasi = entries.split(nasi_marker, 1)

    def sort(section, reverse):
        lines = sorted(section.splitlines(), key=lambda line: line.split(" ", 1)[0], reverse=reverse)
        return "".join(line + "\n" for line in lines)

    text = head + ari_marker + sort(ari, True) + nasi_marker + sort(nasi, False)

    open(dst, "w", encoding="utf-8").write(text)
  '';

  utf8Dictionary = file: source:
    pkgs.runCommand "${file}.utf8" {} ''
      ${pkgs.python3}/bin/python3 ${toUtf8} ${source} $out
    '';

  # Order is candidate priority. macSKK's list and the `dictionaries' file the
  # editors read (emacs/lisp/my-japanese.el, nvim/lua/plugins/skkeleton.lua)
  # are generated from this one. A file rather than environment variables,
  # which do not reach the launchd Emacs daemon.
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

  # nixpkgs re-signs the bundle ad hoc, which drops the developer signature
  # and with it the app-sandbox entitlement: macSKK would then read nothing
  # from the container above. The bundle is kept as upstream signed it, minus
  # the AppleDouble files cpio leaves where the installer would set xattrs.
  macskk = pkgs.macskk.overrideAttrs {
    nativeBuildInputs = with pkgs; [_7zz cpio xar];
    dontFixup = true;
    postInstall = ''
      find "$out" -name '._*' -delete
    '';
  };

  # Copied rather than linked into the store, as home-manager does for fonts
  # and apps: the bundle macOS registers has to live in Library/Input Methods.
  macskkApp = "${macskk}/Library/Input Methods/macSKK.app";
  macskkAppDir = "${config.home.homeDirectory}/Library/Input Methods/macSKK.app";

  # encoding is a String.Encoding rawValue: 4 is .utf8. macSKK's own EUC
  # decoder gives up on the combining characters in SKK-JISYO.JIS3_4 and drops
  # the whole dictionary at load (mtgto/macSKK#160).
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
    {
      "${skkDataDir}/dictionaries".text =
        lib.concatMapStrings (dictionary: "${dictionary.file}\n") dictionaries;
    }
    // lib.listToAttrs
    (map (dictionary:
        lib.nameValuePair "${skkDataDir}/${dictionary.file}" {
          inherit (dictionary) source;
        })
      utf8Dictionaries);

  # fcitx5-skk otherwise searches SKK-JISYO.L alone. Its own user dictionary
  # stays first, as in its default list, for the reason the editors keep
  # theirs apart.
  xdg.dataFile."fcitx5/skk/dictionary_list" = lib.mkIf (pkgs.stdenv.hostPlatform.isLinux && features.gui) {
    text =
      "type=file,file=$FCITX_CONFIG_DIR/skk/user.dict,mode=readwrite\n"
      + lib.concatMapStrings (dictionary: "type=file,file=${dictionary.source},mode=readonly,encoding=UTF-8\n")
      utf8Dictionaries;
  };

  home.activation =
    {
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
      # --checksum because store mtimes are all equal; flags follow
      # home-manager's copyApps.
      macskkApp =
        lib.hm.dag.entryAfter [
          "writeBoundary"
        ] ''
          run mkdir -p ${lib.escapeShellArg (builtins.dirOf macskkAppDir)}
          run ${lib.getExe pkgs.rsync} --recursive --checksum --perms --links \
            --copy-unsafe-links --delete --chmod=+w \
            ${lib.escapeShellArg "${macskkApp}/"} ${lib.escapeShellArg macskkAppDir}
        '';

      # Unchanged files are skipped rather than rewritten: macSKK watches the
      # directory and reloads every dictionary it sees touched.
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
