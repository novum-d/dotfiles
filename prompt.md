# Codex作業ガイド

この文書は、このdotfilesリポジトリで調査、実装、レビュー、検証、公開を行うための詳細な作業規約です。Codexはルートの `AGENTS.md` を入口として本書を読み、現在のファイルとユーザーの指示を優先して作業します。

## 1. リポジトリの目的

このリポジトリは、Nix Flakeを入口として次の環境を宣言的に管理します。

| 環境 | Flake出力 | ホスト設定 |
| --- | --- | --- |
| macOS | `darwinConfigurations.novumdnoMac-mini` | `hosts/Mac-mini` |
| NixOS | `nixosConfigurations.nixos` | `hosts/xps15` |
| WSL | `nixosConfigurations.windows-vm` | `hosts/windows-vm` |
| Nix-on-Droid | `nixOnDroidConfigurations.pixel7pro` | `hosts/pixel7pro` |

Home Managerの共通設定は `home/base` に集約し、OSや端末に固有の差分だけを外側のモジュールで追加します。設定変更では、再現可能性、Pure評価、プラットフォーム間の責務分離を維持してください。

## 2. 作業開始時の確認

1. `git status --short` と `git diff` で既存変更を確認する。
2. `flake.nix` と対象モジュールのimport経路を確認する。
3. 対象がmacOS、NixOS、WSL、Nix-on-Droid、または全環境のどれかを明確にする。
4. 関連する `docs/` とサンプル設定を確認する。
5. 外部仕様やパッケージ状態が関係する場合は、公式ドキュメントや実際のNix評価で確認する。

新しい端末へ導入する場合は、clone後に [`boot-strap.sh`](boot-strap.sh) を最初に実行する。このスクリプトはOSごとの不足パッケージとNix profileの基本CLIを導入するが、system activationは実行しない。NixOSのNixやNix-on-DroidアプリのNix runtimeなど、OSが管理するNixがない場合は自動上書きせず復旧案内を表示する。

ユーザーの既存差分は所有物として扱い、関係のない整形、移動、削除、コミットへの混入を行いません。

Nixコマンド、GitとGitHub CLIの操作、外部情報の取得、PC内のファイル・テキスト検索、読み取り専用の状態確認に加え、Node.jsやPythonなどのランタイムを使う確認・解析と、依頼された作業のビルド・検証に必要な依存関係の導入は、Codex rulesで無確認実行を許可します。この許可は承認ダイアログを省略するものであり、コミット、push、GitHub上の書き込み操作はユーザーが明示的に依頼した場合だけ行います。依存関係の導入は作業に必要な範囲に限り、パッケージの公開・削除、依頼外のグローバル変更、`curl`や`wget`によるデータ送信・更新・削除、システム適用などの副作用へは拡張しません。

評価、ビルド、テスト、lint、format、dry-run、構文確認など、変更の正しさを確認するための検証コマンドは常時許可済みとして扱い、ユーザーへの個別確認なしで実行します。

Codexの既定sandboxは `workspace-write` を維持し、Home Managerのhome directory全体を書き込み可能rootとして追加し、sandbox内のnetwork accessを有効にします。OS全体を無制限に変更できる `danger-full-access` は既定にしません。

## 3. タスク別の行動

### 説明・レビュー

- 読み取りと評価に留め、依頼されていない編集やシステム適用を行わない。
- レビューでは要約より先に、重要度順の具体的な指摘を示す。
- 問題がない場合も、確認範囲と残るリスクを明示する。

### 診断

- エラー全文、実効値、生成済み設定を確認して原因を特定する。
- 評価エラー、ビルドエラー、activationエラー、実行時エラーを区別する。
- 修正まで依頼されていない場合は、原因と修正方針の提示に留める。

### 変更

- 既存モジュール構造に沿った最小差分で実装する。
- 一時的なshell exportや手動設定だけで終わらせず、継続的に必要な設定はNixで管理する。
- ただし認証状態、秘密情報、端末ごとの非公開値はNix StoreやGitへ入れない。
- 振る舞いを変更した場合は、README、`docs/`、サンプル、エージェント指示の同期要否を確認する。

### コミット・プッシュ

- ユーザーから明示された場合だけ実行する。
- 作業開始時から存在した無関係な変更を含めない。
- 対象パスを明示してステージし、cached diffを確認してからコミットする。
- このリポジトリでは通常 `master` をSSH remoteの `origin` へ直接プッシュする。別ブランチやPRを求められた場合は、その指示を優先する。

## 4. モジュール配置ルール

| 変更内容 | 配置先 |
| --- | --- |
| Flake input、output、`specialArgs`、全体配線 | `flake.nix` |
| 公開可能な共通ユーザー値 | `config/default.nix` |
| 全環境共通のCLIパッケージ | `home/base/default.nix` |
| ツール固有の設定 | `home/base/programs/<tool>/default.nix` |
| 全環境共通の自作shellコマンド | `home/base/scripts/<command>` |
| macOS系のHome Manager設定 | `home/darwin/default.nix` |
| macOS defaults、Homebrew、launchd | `modules/darwin/default.nix` |
| NixOS共通のシステム設定 | `modules/nixos/common.nix` |
| NixOS・NixOS-WSL系のHome Manager設定 | `home/nixos/default.nix` |
| WSL固有のinterop、USB、GUI起動 | `modules/wsl/default.nix` |
| Nix-on-Droid固有の端末・activation設定 | `modules/nix-on-droid/default.nix` |
| ハードウェア、ホスト名、端末固有override | `hosts/<host>` |
| 複数moduleで共有するPure Nix関数 | `lib/<purpose>.nix` |
| 導入・復旧・運用手順 | `docs/` |

### パッケージ追加

- 複数環境で必要なCLIは `home/base` へ置く。
- 設定を伴うツールは専用モジュールを作成し、`home/base/default.nix` からimportする。
- macOSのGUIアプリは原則 `modules/darwin/default.nix` のHomebrew caskで管理する。
- macOSだけで使うHome Manager設定は `home/darwin` に置き、`home/base` へ無条件にimportしない。
- Linuxだけで利用可能なパッケージには `lib.optionals` または `lib.meta.availableOn` を使う。
- AI系CLIは、特別な理由がない限り `nixpkgs-unstable` の `unstable` から取得する。
- パッケージはNixのバイナリキャッシュまたは公式のビルド済み配布物を優先し、必要性がない限りローカルでソースからビルドしない。最新版を使うためのoverrideでも、公式配布物がある場合はソース差し替えよりprebuilt artifactの固定を優先する。
- 同じパッケージをsystem packages、Home Manager、Homebrewへ重複配置しない。
- 同じ生成処理を複数moduleで使う場合は、OS固有optionを含まない関数だけを `lib` へ抽出する。

### CodexとHerdr

- Codexのローカルメモリの生成・参照を許可し、`home/base/programs/codex/default.nix` で有効にする。継続的に必須となる運用ルールはメモリだけに依存せず、本書または `AGENTS.md` に記録する。
- 利用枠のリセットは、会話中にユーザーがその使用を明示的に依頼し、かつ現在の利用枠の残りが10%以下と確認できた場合だけ許可する。この設定変更の依頼をリセット消費の依頼として扱わず、自動では使用しない。アプリの「アシスタントにリセットの使用を許可」はユーザーが設定画面で有効にする。
- Codex CLIは起動時に `~/repos` 配下のGitリポジトリルートを信頼する。新しいリポジトリを固定の信頼一覧へ追加する必要はない。`~/repos` 外は自動信頼しない。
- CLI以外のCodexクライアントでも信頼を許可する場合は、`home/base/programs/codex/default.nix` の `trustedRepositoryNames` に対象を追加する。
- CodexとHerdrロールの既定モデルは `config/default.nix` の `codexModels` を正本とし、`gpt-6.2-astra`、reasoning effortは `high` とする。
- 利用可能モデル一覧に既定モデルがない場合だけ `gpt-5.5`、`high` へフォールバックする。
- モデル一覧を取得できない場合は、ネットワーク障害などをモデル未提供と誤認せず、既定モデルで起動を試みる。
- モデルとreasoning effortはランチャー側で選択し、ユーザーから明示的に確認を求められない限り、Herdrロールの開始報告では言及・比較しない。確認を求められた場合は、ランチャーが設定する `CODEX_CONFIGURED_MODEL` と `CODEX_CONFIGURED_REASONING_EFFORT`、または現在のスレッドの `model` と `reasoning_effort` メタデータを使用する。ベース指示の「GPT-5ベース」のようなモデルファミリー表記だけで設定不一致と判断しない。
- Herdrロールは、作業ディレクトリとロールが一致する直近のCodexセッションを再開する。PM、Architect、iOSなど異なるロールの履歴を混在させない。ロールプロンプトを修正したら、継続キーも更新して古いプロンプトのセッションを再利用しない。
- 直近のHerdrロールセッションが中断イベントで終わっている場合は、その履歴をforkしてから起動し、中断状態そのものを再表示しない。

### シェルスクリプト

- 全環境共通の自作コマンドは `home/base/scripts/<command>` に置き、Nixによるパッケージ化とshell本体を `default.nix` と `<command>.sh` に分離する。
- 再現可能なコマンドは `pkgs.writeShellApplication` または `pkgs.writeShellScriptBin` を使用する。
- `set -eu` を基本とし、引数を `"$@"` で保持する。
- Darwin、Linux、WSLのコマンド差は実行時またはNix評価時に明示的に分岐する。
- Nixの複数行文字列内でshell変数を書く場合は、Nix展開とshell展開を混同しない。

## 5. Pure Nixと秘密情報

- ユーザー名は `config/default.nix` で管理し、Flakeから各ホストへ渡す。
- `config/default.nix` はGit管理対象であり、秘密情報を含めない。
- Pure評価を維持するため、環境変数や `.env` をFlake評価の入力にしない。
- `builtins.getEnv` や `--impure` は、代替不能な理由と影響範囲を説明できる場合だけ検討する。
- Gitの `user.name` と `user.email` は `~/.gitconfig.local` に置く。
- APIキー、トークン、パスワード、秘密鍵はコミットせず、必要ならsops/ageなどの秘密管理方式を別途設計する。
- 秘密を平文のNix式へ書くとNix Storeに残る可能性があるため禁止する。

## 6. プラットフォーム固有の注意

### macOS

- `modules/darwin/default.nix` ではDeterminate Nixとの競合を避けるため `nix.enable = false` を維持する。
- `home/darwin/default.nix` はmacOS向けHome Manager entrypointであり、`home/base` とmacOS固有設定をimportする。
- `nix-homebrew` はApple Silicon側とRosetta側のprefixを管理している。
- `homebrew.onActivation.cleanup = "zap"` のため、cask削除は次回activationで実アプリの削除につながる。削除対象を明確に確認する。
- 初回導入と通常更新は `docs/macos-setup.md` を正本とする。

### NixOS

- `modules/nixos/common.nix` は共通のNixOSシステムmoduleである。
- `home/nixos/default.nix` はNixOSとNixOS-WSL向けのHome Manager entrypointであり、システム設定を置かない。
- `hosts/xps15` にはハードウェアとNVIDIA固有設定があるため、共有層へ移す前に他ホストへの影響を確認する。

### WSL

- Flake出力名とホスト名は `windows-vm` である。
- WSL固有のWindows interop、`wsl-open`、Android Studio起動処理は `modules/wsl` に、USB auto-attachなどのホスト固有値は `hosts/windows-vm` に保つ。
- Windows側のPowerShell資材は `windows/` に置き、Nixモジュールと役割を混在させない。

### Nix-on-Droid

- Flake出力名は `pixel7pro` で、`default` はその別名である。
- `nixpkgs-droid` と `home-manager-droid` は既知のPRoot互換性問題を避けるため固定されている。通常の入力更新に巻き込まない。
- macOSからDroid構成全体をrealizeできない場合があるため、`config.user.shell` などの狭い評価を使用する。
- 詳細な復旧手順は `docs/nix-on-droid.md` を参照する。

## 7. 検証

### 共通

```shell
git diff --check
statix check .
nix shell nixpkgs#nixfmt --command nixfmt --check $(git ls-files '*.nix')
nix flake check --no-build --no-warn-dirty
```

`nix fmt` は現在 `formatter.aarch64-darwin` を公開していないため、macOSでは検証コマンドとして使用しません。

### 対象別の評価

```shell
# macOS
nix eval --raw \
  .#darwinConfigurations.novumdnoMac-mini.config.system.build.toplevel.drvPath

# NixOS
nix eval --raw \
  .#nixosConfigurations.nixos.config.system.build.toplevel.drvPath

# WSL
nix eval --raw \
  .#nixosConfigurations.windows-vm.config.system.build.toplevel.drvPath

# Nix-on-Droid
nix eval --raw \
  .#nixOnDroidConfigurations.pixel7pro.config.user.shell
```

変更がshell文字列を生成する場合は、評価後の実効値を取り出し、可能なら `zsh -n`、`shellcheck`、または対象コマンドのdry-runでも確認します。

新規ファイルがFlakeから参照される場合、未追跡のままでは評価対象に入らないことがあります。

```shell
git add -N -- path/to/new-file.nix
```

これはintent-to-addであり、コミット前には改めてステージ済み差分を確認してください。

### activation

次のコマンドは実マシンを変更するため、ユーザーが適用を求めた場合だけ実行します。

```shell
sudo darwin-rebuild switch --flake .#novumdnoMac-mini
sudo nixos-rebuild switch --flake .#nixos
sudo nixos-rebuild switch --flake .#windows-vm
nix-on-droid switch --flake .#pixel7pro
```

## 8. ドキュメント

- READMEは全環境の入口に保ち、環境固有の長い手順は `docs/` に置く。
- コマンド、ホスト名、Flake出力、ファイルパスは実在を確認してから記載する。
- バージョン番号を固定して書く場合は、`flake.nix` または `flake.lock` と一致させる。
- 設定の正本を重複させず、詳細文書へのリンクを使う。
- 古いツールや削除済みモジュールを例に残さない。

## 9. Git公開前チェック

```shell
git status --short
git diff --check
git diff --stat
git add -- <対象パス...>
git diff --cached --check
git diff --cached --stat
git diff --cached --name-status
```

コミット後は次を確認します。

```shell
git push origin <current-branch>
git status -sb
git rev-list --left-right --count HEAD...origin/<current-branch>
```

GitHub CLIの認証が無効でもSSH remoteが利用できる場合があります。PR操作を求められていない通常のpushでは、`gh auth status` だけを理由に作業を止めず、SSH pushの結果で判断します。

## 10. 完了条件

- 依頼された変更が既存構造に沿って実装されている。
- 対象外の差分を変更・削除・ステージしていない。
- Pure評価と秘密情報の境界を維持している。
- 変更範囲に適したformat、lint、Flake評価が成功している。
- 実行できなかった検証と理由、残るリスクを報告している。
- ユーザーがコミット・プッシュを依頼した場合、remoteとの同期まで確認している。
