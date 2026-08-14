# Emacs

## Nix を使わない Ubuntu

この設定は Emacs 30 以上を要求する．
tree-sitter を使うには，Emacs 自体も tree-sitter 対応でビルドされている必要がある．
Emacs で次を評価し，`t` が返ることを確認する．

```text
M-: (treesit-available-p) RET
```

文法の取得とビルドに必要なコマンドを apt で導入する．

```console
$ sudo apt install git build-essential
```

`treesit-auto` がまだ入っていない場合は，package archive を更新してインストールし，Emacs を再起動する．

```text
M-x package-refresh-contents
M-x package-install RET treesit-auto RET
```

次に，設定対象の tree-sitter 文法を一括で導入する．
確認に同意すると，文法は `~/.local/share/emacs/tree-sitter/` にビルドされる．
完了後，既に開いていたソースファイルは開き直す．

```text
M-x my/treesit-install-all
```

文法がない状態では，利用可能な従来の major mode へ戻し，tree-sitter の初期化エラーで編集を止めない．
ただし，LSP server，SKK 辞書，フォント，その他の外部コマンドは Nix が提供しているため，非 Nix 環境で必要なものだけを個別に導入する．
この手順は macOS と完全に同じ環境を再現するものではない．

## package.el archive cache

`package-initialize` は，ローカルにある installed package と archive cache を読むだけで，起動時に `package-refresh-contents` は実行しない．

新しいパッケージを追加するときや，MELPA/ELPA の tarball が `Not found` になるときは，先に package archive の索引を更新する．

```text
M-x package-refresh-contents
M-x package-install RET package-name RET
```

例: `nerd-icons-dired` を追加する場合．

```text
M-x package-refresh-contents
M-x package-install RET nerd-icons-dired RET
```

`package-refresh-contents` を init に入れて毎回起動時に実行するのは避ける．Emacs 起動がネットワークと外部 package archive の状態に依存し，起動失敗の原因になるため．
