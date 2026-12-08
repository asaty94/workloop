# workloop

計画・仕様・実装で構成する業務と、定義から完了処理までの作業の進め方を、Claude Code に守らせるプラグインです。

## インストール

Claude Code で、次の 2 つを別々に送ります。

```
/plugin marketplace add asaty94/workloop
```
```
/plugin install workloop@workloop
```

### 自動更新

`/plugin` → Marketplaces → `workloop` を選び、auto-update を有効にします（既定ではオフ）。有効にすると、Claude Code の起動時に新しいバージョンが自動で適用されます。

### チームのリポジトリで案内する

作業対象リポジトリの `.claude/settings.json` に次を書くと、そのフォルダを開いたメンバーにインストールが案内されます。

```json
{
  "extraKnownMarketplaces": {
    "workloop": {
      "source": { "source": "github", "repo": "asaty94/workloop" }
    }
  },
  "enabledPlugins": {
    "workloop@workloop": true
  }
}
```

## 中身

スキルは次の 5 つです。

| スキル | 呼び出し | 役割 |
|---|---|---|
| `prototype` | 話し合うだけでは決められない問いがあるときに自動的に使われる。`/workloop:prototype` でも呼び出せる | プロトタイプ（試作）で問いに答えを出し、答えを成果物に取り込み、プロトタイプは main にマージしない `prototype/<名前>` ブランチに残す |
| `to-issue` | 人が `/workloop:to-issue` で呼び出す（AI からは呼べない） | 会話・計画・仕様を作業の Issue（概要・要件・対象外）にまとめて GitHub に作る。大きければ複数の作業に分け、依存を紐付ける |
| `grill-with-docs` | 人が `/workloop:grill-with-docs` で呼び出す（AI からは呼べない） | 作業の定義を問答で詰め、用語集（`docs/GLOSSARY.md`）と ADR（`docs/adr/`）などを書く |
| `grilling` | grill-with-docs から呼ばれる | 問答の進め方 |
| `domain-modeling` | 用語集・ADR・仕様・道具の使い方を扱うときや、成果物のフォルダを作るときに自動的に使われる。grill-with-docs からも呼ばれる | `docs/` 配下（`GLOSSARY.md`・`adr/`・`spec/`・`tools/`）の置き場所と書き方、成果物と `docs/spec/` 直下のフォルダ名を合わせる決まり |

`grill-with-docs`・`grilling` は Matt Pocock の [mattpocock/skills](https://github.com/mattpocock/skills) を改変せずに、`domain-modeling` は改変して同梱したものです（後述）。

```
skills/prototype/        プロトタイプ（RUN.md：動かして確かめる型、COMPARE.md：並べて比べる型）
skills/to-issue/         作業の Issue を作る（ISSUE.md：Issue のひな形）
skills/grill-with-docs/  grilling と domain-modeling を呼び出す
skills/grilling/         問答の進め方
skills/domain-modeling/  docs/ の置き場所と書き方（GLOSSARY-FORMAT.md、ADR-FORMAT.md、SPEC-FORMAT.md、TOOLS-FORMAT.md）
```

## 作業対象リポジトリ側に置くとよいもの

スキルは、作業対象リポジトリにある `docs/spec/work/` の「レビュー項目の例」を参照します。なくても動きます。

`docs/` 配下（`GLOSSARY.md`・`adr/`・`spec/`・`tools/`）は、必要になった時点でスキルが作ります。前もって用意する必要はありません。

### Issue のテンプレート（任意）

AI は、`to-issue` スキルの `ISSUE.md` のひな形で Issue を書きます。スキルは、作業対象リポジトリの `.github/` のテンプレートを参照しません。人が GitHub の画面から作る Issue も同じ形にしたいときは、`skills/to-issue/ISSUE.md` を `.github/ISSUE_TEMPLATE/作業.md` にコピーします。

リポジトリ独自の項目を Issue に書かせたいときは、そのリポジトリの `CLAUDE.md` に書きます。

## 同梱している第三者のスキル

`skills/grill-with-docs/`・`skills/grilling/` は、[mattpocock/skills](https://github.com/mattpocock/skills) のコミット [`72188b2`](https://github.com/mattpocock/skills/tree/72188b29f453b07d5759c56e303e1542cb1cea92) から、改変せずにコピーしたものです。元の MIT License（Copyright (c) 2026 Matt Pocock）を、各フォルダの `LICENSE` に置いています。

- 改変しないでください。
- 元の版に合わせるときは、上の 2 つのフォルダを元のリポジトリの `skills/engineering/grill-with-docs`・`skills/productivity/grilling` で置き換え、この節のコミットを書き換えます。
- mattpocock-skills プラグインも入れていると、同じスキルが 2 つ並びます。どちらを使っても動きますが、workloop と一緒に使うときは `workloop:` の付いたほうを使ってください。

### 改変して同梱しているもの

`skills/domain-modeling/` は、[mattpocock/skills](https://github.com/mattpocock/skills) のコミット [`72188b2`](https://github.com/mattpocock/skills/tree/72188b29f453b07d5759c56e303e1542cb1cea92) の `skills/engineering/domain-modeling` を改変したものです。元の MIT License（Copyright (c) 2026 Matt Pocock）を `skills/domain-modeling/LICENSE` に置いています。

- 以前あった `directory-structure` スキル（計画・仕様・成果物の置き場所）を統合し、日本語で書き直しました。
- 文書を `docs/` にまとめました。用語集は `docs/GLOSSARY.md` に 1 つだけ置き、`GLOSSARY-MAP.md` で文脈ごとに分ける仕組みは除きました。
- 計画のフォルダ（`plan/`）はなくし、計画は作業の Issue に書くことにしました。仕様は `specification/` から `docs/spec/` に移し、成果物と最上位のフォルダ名を合わせる決まりは残しました。
- 仕様の書式（`SPEC-FORMAT.md`）と、道具の使い方を `docs/tools/` に書く書式（`TOOLS-FORMAT.md`）を足しました。
- 用語を詰める進め方と、ADR を書く 3 つの条件は変えていません。名前も、`grill-with-docs` から呼ばれるため `domain-modeling` のままです。

`skills/prototype/` は、[mattpocock/skills](https://github.com/mattpocock/skills) のコミット [`f72828b`](https://github.com/mattpocock/skills/tree/f72828b1963140a33111a18bb3c4c64ebac305bc) の `skills/engineering/prototype` を改変したものです。元の MIT License（Copyright (c) 2026 Matt Pocock）を `skills/prototype/LICENSE` に置いています。

- 元はプログラムの試作だけを扱っていたので、本・文章・Webサイト・作業の仕組みなど、成果物の種類を問わない形に書き換えました。
- 元の `LOGIC.md` と `UI.md` は、`RUN.md`（動かして確かめる型）と `COMPARE.md`（並べて比べる型）に一般化しました。
- 答えの残し先を、`domain-modeling` の決まり（決定とその理由は ADR、それ以外は Issue）に合わせました。
- 元の考え方（試作は削除せず、main にマージしない `prototype/<名前>` ブランチに残し、Issue からそのブランチを参照する）は変えていません。
- mattpocock-skills プラグインも入れていると `prototype` が 2 つ並びます。workloop と一緒に使うときは `workloop:prototype` を使ってください。

`skills/to-issue/` は、[mattpocock/skills](https://github.com/mattpocock/skills) のコミット [`f72828b`](https://github.com/mattpocock/skills/tree/f72828b1963140a33111a18bb3c4c64ebac305bc) の `skills/engineering/to-spec` と `skills/engineering/to-tickets` を組み合わせて改変したものです。元の MIT License（Copyright (c) 2026 Matt Pocock）を `skills/to-issue/LICENSE` に置いています。

- to-spec からは、聞き取りをせずに決まったことをまとめる考え方を取りました。仕様そのものは Issue にせず、`docs/spec/` に置きます。テストの接点（seam）を決める手順は、プログラムに特有なので持ち込んでいません。
- to-tickets からは、作業を単独で完了を確かめられる単位に分け、下書きを利用者に承認させてから、依存先から順に作る流れを取りました。分け方の決まりは成果物の種類を問わない形に一般化し、expand–contract は持ち込んでいません。
- Issue の見出しを、概要・要件・対象外の 3 つに固定しました。依存と親子関係は見出しにせず、GitHub の機能で紐付けます。
- 対象は GitHub だけにし、ラベル（`ready-for-agent` など）は付けません。

## 更新の配り方

スキルを書くときの言葉は、`docs/GLOSSARY.md` にそろえます。

1. `skills/` などを編集する。
2. `.claude-plugin/plugin.json` の `version` を上げる。**上げないと配信されません。**
3. main に push する。

push せずに試すときは `claude --plugin-dir .` を使います。
