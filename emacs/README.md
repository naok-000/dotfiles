# Emacs

## Nix を使わない Ubuntu

この設定は Emacs 31 以上を要求する．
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
