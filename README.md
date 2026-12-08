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

スキルは次の 7 つです。

| スキル | 呼び出し | 役割 |
|---|---|---|
| `directory-structure` | 計画・仕様の文書や成果物のフォルダを扱うときに自動的に使われる | `plan/`・`specification/`・`GLOSSARY.md`・`docs/adr/` の置き場所と、成果物と最上位のフォルダ名を合わせる決まり |
| `prototype` | 話し合うだけでは決められない問いがあるときに自動的に使われる。`/workloop:prototype` でも呼び出せる | プロトタイプ（試作）で問いに答えを出し、答えを成果物に取り込み、プロトタイプは main にマージしない `prototype/<名前>` ブランチに残す |
| `to-issue` | 人が `/workloop:to-issue` で呼び出す（AI からは呼べない） | 会話・計画・仕様を作業の Issue（概要・要件・対象外）にまとめて GitHub に作る。大きければ複数の作業に分け、依存を紐付ける |
| `wait-what` | 人が `/workloop:wait-what` で呼び出す（AI からは呼べない） | 直前の説明が分からなかったときに、前提を補い、平易な日本語と用語集の言葉で言い直させる |
| `grill-with-docs` | 人が `/workloop:grill-with-docs` で呼び出す（AI からは呼べない） | 作業の定義を問答で詰め、用語集（`GLOSSARY.md`）と ADR（`docs/adr/`）を書く |
| `grilling` | grill-with-docs から呼ばれる | 問答の進め方 |
| `domain-modeling` | grill-with-docs から呼ばれる | 用語集と ADR の書き方 |

`grill-with-docs`・`grilling`・`domain-modeling` は、Matt Pocock の [mattpocock/skills](https://github.com/mattpocock/skills) を改変せずに同梱したものです（後述）。

```
skills/directory-structure/  計画・仕様・成果物の置き場所
skills/prototype/        プロトタイプ（RUN.md：動かして確かめる型、COMPARE.md：並べて比べる型）
skills/to-issue/         作業の Issue を作る（ISSUE.md：Issue のひな形）
skills/wait-what/        分からなかった説明を言い直させる
skills/grill-with-docs/  grilling と domain-modeling を呼び出す
skills/grilling/         問答の進め方
skills/domain-modeling/  用語集・ADR の書き方（GLOSSARY-FORMAT.md、ADR-FORMAT.md）
```

## 作業対象リポジトリ側に置くとよいもの

スキルは、作業対象リポジトリにある `specification/work/` の「レビュー項目の例」を参照します。なくても動きます。

`GLOSSARY.md` と `docs/adr/` は、grill-with-docs が必要になった時点で作ります。前もって用意する必要はありません。

### Issue のテンプレート（任意）

AI は、`to-issue` スキルの `ISSUE.md` のひな形で Issue を書きます。スキルは、作業対象リポジトリの `.github/` のテンプレートを参照しません。人が GitHub の画面から作る Issue も同じ形にしたいときは、`skills/to-issue/ISSUE.md` を `.github/ISSUE_TEMPLATE/作業.md` にコピーします。

リポジトリ独自の項目を Issue に書かせたいときは、そのリポジトリの `CLAUDE.md` に書きます。

## 同梱している第三者のスキル

`skills/grill-with-docs/`・`skills/grilling/`・`skills/domain-modeling/` は、[mattpocock/skills](https://github.com/mattpocock/skills) のコミット [`72188b2`](https://github.com/mattpocock/skills/tree/72188b29f453b07d5759c56e303e1542cb1cea92) から、改変せずにコピーしたものです。元の MIT License（Copyright (c) 2026 Matt Pocock）を、各フォルダの `LICENSE` に置いています。

- 改変しないでください。
- 元の版に合わせるときは、上の 3 つのフォルダを元のリポジトリの `skills/engineering/grill-with-docs`・`skills/productivity/grilling`・`skills/engineering/domain-modeling` で置き換え、この節のコミットを書き換えます。
- mattpocock-skills プラグインも入れていると、同じスキルが 2 つ並びます。どちらを使っても動きますが、workloop と一緒に使うときは `workloop:` の付いたほうを使ってください。

### 改変して同梱しているもの

`skills/prototype/` は、[mattpocock/skills](https://github.com/mattpocock/skills) のコミット [`f72828b`](https://github.com/mattpocock/skills/tree/f72828b1963140a33111a18bb3c4c64ebac305bc) の `skills/engineering/prototype` を改変したものです。元の MIT License（Copyright (c) 2026 Matt Pocock）を `skills/prototype/LICENSE` に置いています。

- 元はプログラムの試作だけを扱っていたので、本・文章・Webサイト・作業の仕組みなど、成果物の種類を問わない形に書き換えました。
- 元の `LOGIC.md` と `UI.md` は、`RUN.md`（動かして確かめる型）と `COMPARE.md`（並べて比べる型）に一般化しました。
- 答えの残し先を、`directory-structure` の決まり（決定とその理由は ADR、それ以外は Issue）に合わせました。
- 元の考え方（試作は削除せず、main にマージしない `prototype/<名前>` ブランチに残し、Issue からそのブランチを参照する）は変えていません。
- mattpocock-skills プラグインも入れていると `prototype` が 2 つ並びます。workloop と一緒に使うときは `workloop:prototype` を使ってください。

`skills/to-issue/` は、[mattpocock/skills](https://github.com/mattpocock/skills) のコミット [`f72828b`](https://github.com/mattpocock/skills/tree/f72828b1963140a33111a18bb3c4c64ebac305bc) の `skills/engineering/to-spec` と `skills/engineering/to-tickets` を組み合わせて改変したものです。元の MIT License（Copyright (c) 2026 Matt Pocock）を `skills/to-issue/LICENSE` に置いています。

- to-spec からは、聞き取りをせずに決まったことをまとめる考え方を取りました。仕様そのものは Issue にせず、`specification/` に置きます。テストの接点（seam）を決める手順は、プログラムに特有なので持ち込んでいません。
- to-tickets からは、作業を単独で完了を確かめられる単位に分け、下書きを利用者に承認させてから、依存先から順に作る流れを取りました。分け方の決まりは成果物の種類を問わない形に一般化し、expand–contract は持ち込んでいません。
- Issue の見出しを、概要・要件・対象外の 3 つに固定しました。依存と親子関係は見出しにせず、GitHub の機能で紐付けます。
- 対象は GitHub だけにし、ラベル（`ready-for-agent` など）は付けません。

`skills/wait-what/` は、[mattpocock/skills](https://github.com/mattpocock/skills) のコミット [`9169c92`](https://github.com/mattpocock/skills/tree/9169c92c5e536f285f006f878095963b4afc675e) の `skills/productivity/wait-what` を改変したものです。元の MIT License（Copyright (c) 2026 Matt Pocock）を `skills/wait-what/LICENSE` に置いています。

- 本文を日本語にしました。「簡潔に」と出力に注文するのではなく、「待って、ついていけなくなった」と聞き手の状態を伝える考え方と、本文を短く保つ考え方は変えていません。
- 文体の指定を、英語向けの ASD-STE100（簡略技術英語）から、文化審議会の「公用文作成の考え方」（2022 年）の文の書き方に置き換えました。日本語には ASD-STE100 にあたる制限言語の規格がなく、その中で文の決まり（一文を短くする、一文の論点は一つにする、主語と述語の関係が分かるようにする、受け身や二重否定をむやみに使わない）が最も近く、名前だけで AI に思い出させられるためです。
- 公用文の決まりが扱っていない、AI の日本語に特有のくせ（英語の直訳、たとえ、作った言葉）を使わないよう書き足しました。[nanaism/yomiyasu](https://github.com/nanaism/yomiyasu) の整理を参考にしています。
- 用語集は `directory-structure` の決まりに合わせてルートの `GLOSSARY.md` 1 つだけを見るようにし、`GLOSSARY-MAP.md` への言及を除きました。
- mattpocock-skills プラグインも入れていると `wait-what` が 2 つ並びます。workloop と一緒に使うときは `workloop:wait-what` を使ってください。

## 更新の配り方

スキルを書くときの言葉は、ルートの `GLOSSARY.md` にそろえます。

1. `skills/` などを編集する。
2. `.claude-plugin/plugin.json` の `version` を上げる。**上げないと配信されません。**
3. main に push する。

push せずに試すときは `claude --plugin-dir .` を使います。
