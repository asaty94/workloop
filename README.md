# workloop

仕様・実装で構成する業務と、定義から完了処理までの作業の進め方を、Claude Code に守らせるプラグインです。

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

スキルは次の 9 つです。

| スキル | 呼び出し | 役割 |
|---|---|---|
| `prototype` | 話し合うだけでは決められない問いがあるときに自動的に使われる。`/workloop:prototype` でも呼び出せる | プロトタイプ（試作）で問いに答えを出し、答えを成果物に取り込み、プロトタイプは main にマージしない `prototype/<名前>` ブランチに残す |
| `to-issue` | 人が `/workloop:to-issue` で呼び出す（AI からは呼べない） | 会話・仕様を作業の Issue（概要・要件・対象外）にまとめて GitHub に作る。大きければ複数の作業に分け、依存を紐付ける |
| `execute` | 人が `/workloop:execute` で呼び出す（AI からは呼べない） | 会話で決まった作業か作業の Issue を、要件ごとに確かめながら行い、現在のブランチにコミットし、新しいコンテキストで見直して直す。決まったことは作り直さない |
| `to-pr` | 人が `/workloop:to-pr` で呼び出す（AI からは呼べない）。execute の後に使う | execute でコミットした作業を、下書きの承認を得てから push し、既定のブランチへの PR を作る。本文は背景・レビュー依頼・変更の 3 つで書く。マージはしない |
| `retro` | 人が `/workloop:retro` で呼び出す（AI からは呼べない） | セッションの記録から苦労した場面を拾い、次の作業がうまく進むよう、環境（文書・自動の確かめ・道具・スキル）の直し方を重い順に提案する。何も変えない |
| `wait-what` | 人が `/workloop:wait-what` で呼び出す（AI からは呼べない） | 直前の説明が分からなかったときに、前提を補い、平易な日本語と用語集の言葉で言い直させる |
| `grill-with-docs` | 人が `/workloop:grill-with-docs` で呼び出す（AI からは呼べない） | 作業の定義を問答で詰め、用語集（`docs/GLOSSARY.md`）と ADR（`docs/adr/`）などを書く |
| `grilling` | grill-with-docs から呼ばれる | 問答の進め方 |
| `domain-modeling` | 用語集・ADR・仕様・道具の使い方を扱うときや、成果物のフォルダを作るときに自動的に使われる。grill-with-docs からも呼ばれる | `docs/` 配下（`GLOSSARY.md`・`adr/`・`spec/`・`tools/`）の置き場所と書き方、成果物と `docs/spec/` 直下のフォルダ名を合わせる決まり |

`grill-with-docs`・`grilling` は Matt Pocock の [mattpocock/skills](https://github.com/mattpocock/skills) を改変せずに、`domain-modeling` は改変して同梱したものです（後述）。

```
skills/prototype/        プロトタイプ（RUN.md：動かして確かめる型、COMPARE.md：並べて比べる型）
skills/to-issue/         作業の Issue を作る（ISSUE.md：Issue のひな形）
skills/execute/          作業を実行する
skills/to-pr/            作業を PR にする（PR.md：PR の本文のひな形）
skills/retro/            セッションを振り返り、環境の直し方を提案する
skills/wait-what/        分からなかった説明を言い直させる
skills/grill-with-docs/  grilling と domain-modeling を呼び出す
skills/grilling/         問答の進め方
skills/domain-modeling/  docs/ の置き場所と書き方（GLOSSARY-FORMAT.md、ADR-FORMAT.md、TOOLS-FORMAT.md）
```

## 作業対象リポジトリ側に置くとよいもの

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

- 以前あった `directory-structure` スキル（仕様・成果物の置き場所）を統合し、日本語で書き直しました。
- 文書を `docs/` にまとめました。用語集は `docs/GLOSSARY.md` に 1 つだけ置き、`GLOSSARY-MAP.md` で文脈ごとに分ける仕組みは除きました。
- 仕様は `specification/` から `docs/spec/` に移し、成果物と最上位のフォルダ名を合わせる決まりは残しました。
- 仕様を書くときの決まりと、道具の使い方を `docs/tools/` に書く書式（`TOOLS-FORMAT.md`）を足しました。仕様の構成は決めていません。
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

`skills/wait-what/` は、[mattpocock/skills](https://github.com/mattpocock/skills) のコミット [`9169c92`](https://github.com/mattpocock/skills/tree/9169c92c5e536f285f006f878095963b4afc675e) の `skills/productivity/wait-what` を改変したものです。元の MIT License（Copyright (c) 2026 Matt Pocock）を `skills/wait-what/LICENSE` に置いています。

- 本文を日本語にしました。「簡潔に」と出力に注文するのではなく、「待って、ついていけなくなった」と聞き手の状態を伝える考え方と、本文を短く保つ考え方は変えていません。
- 文体の指定を、英語向けの ASD-STE100（簡略技術英語）から、文化審議会の「公用文作成の考え方」（2022 年）の文の書き方に置き換えました。日本語には ASD-STE100 にあたる制限言語の規格がなく、その中で文の決まり（一文を短くする、一文の論点は一つにする、主語と述語の関係が分かるようにする、受け身や二重否定をむやみに使わない）が最も近く、名前だけで AI に思い出させられるためです。
- 公用文の決まりが扱っていない、AI の日本語に特有のくせ（英語の直訳、たとえ、作った言葉）を使わないよう書き足しました。[nanaism/yomiyasu](https://github.com/nanaism/yomiyasu) の整理を参考にしています。
- 用語集は `domain-modeling` の決まりに合わせて `docs/GLOSSARY.md` 1 つだけを見るようにし、`GLOSSARY-MAP.md` への言及を除きました。
- mattpocock-skills プラグインも入れていると `wait-what` が 2 つ並びます。workloop と一緒に使うときは `workloop:wait-what` を使ってください。

`skills/execute/` は、[mattpocock/skills](https://github.com/mattpocock/skills) のコミット [`9169c92`](https://github.com/mattpocock/skills/tree/9169c92c5e536f285f006f878095963b4afc675e) の `skills/engineering/implement` を改変したものです。元の MIT License（Copyright (c) 2026 Matt Pocock）を `skills/execute/LICENSE` に置いています。

- 元はプログラムを書く作業だけを扱っていたので、会話で決まった作業か作業の Issue を、種類を問わず行う形に書き換え、名前を `execute` にしました。
- 元の「合意した接点（seam）で tdd を使う」は、「要件ごとに、外から見て分かる確かめ方を先に決め、少しずつ進めては確かめる」に一般化しました。tdd スキルは呼びません。
- 元の「型検査と単体のテストをこまめに、全体のテストを最後に 1 回」は、「自動の確かめがあれば、手早いものはこまめに、全体を通すものは最後に 1 回」に一般化しました。
- 元の「code-review スキルで見直す」は、「新しいコンテキストのサブエージェント 2 つ（要件の観点、決まりの観点）で見直す」に置き換えました。
- 元の考え方（決まったことを作り直さない、渡された Issue のタイトルを示してから始める、現在のブランチにコミットしてから見直し、直した分を重ねてコミットする、push と PR はしない、Issue は閉じない）は変えていません。
- 次のことを加えました。既定のブランチにいるときや作業と関係のない変更が残っているときは始める前に確かめる、サブ Issue があればまとめて行わない、満たせない要件があれば止めて聞く、この作業で変えたファイルだけをコミットする、Issue が自動で閉じる言葉を書かない、見直しの指摘でも決まったことは変えない、要件ごとの確かめ方を報告する、最後に `/workloop:to-pr` を案内する。

`skills/to-pr/` は、[mattpocock/skills](https://github.com/mattpocock/skills) のコミット [`9169c92`](https://github.com/mattpocock/skills/tree/9169c92c5e536f285f006f878095963b4afc675e) の `skills/engineering/pr` を改変したものです。元の MIT License（Copyright (c) 2026 Matt Pocock）を `skills/to-pr/LICENSE` に置いています。元のスキルの変更の見せ方の一覧は、Dex Horthy の [`show-me`](https://github.com/humanlayer/skills/blob/main/plugins/show-me/skills/show-me/SKILL.md) に由来します。

- 元は PR の本文の形だけを決め、push も PR の作成もしませんでした。execute の後に呼び、下書きの承認を得てから push し、既定のブランチへの PR を作る手順を加え、名前を `to-pr` にしました。
- 本文の見出し（Summary・Evidence・Merge Danger）を、背景・レビュー依頼・変更の 3 つにしました。人の目が要るところを変更の説明より先に示すため、レビュー依頼を前に置き、見てほしいところ・確かめていないことと、元の Merge Danger（戻せるか・影響の範囲）をここに入れました。元の Summary と Evidence は「変更」の中の変えたこと・確かめたことにしました。背景は加えたものです。
- 変えたことの見せ方は、プログラム向けの擬似コード・呼び出しの木・部品の木を、成果物の種類を問わない差分のスケッチ・ファイルの木・流れ・前と後の文に一般化しました。確かめたことは、execute の報告にある要件ごとの確かめ方を使います。
- 元の考え方（前置きを書かず、要点が分かるいちばん小さな見せ方を選ぶ、前と後を並べて証拠を示す、戻せるかと影響の範囲を書く）は変えていません。
- 次のことを加えました。既定のブランチにいるときやコミットしていない変更が残っているときは止める、強制 push はしない、作業の Issue があれば `Closes #番号` を書く、マージはしない。
- CI の結果やレビューのコメントを見守ることはしません。

`skills/retro/` は、[mattpocock/skills](https://github.com/mattpocock/skills) のコミット [`9169c92`](https://github.com/mattpocock/skills/tree/9169c92c5e536f285f006f878095963b4afc675e) の `skills/engineering/retro` を改変したものです。元の MIT License（Copyright (c) 2026 Matt Pocock）を `skills/retro/LICENSE` に置いています。

- 元はプログラムを書くセッションだけを扱っていたので、成果物の種類を問わない形に書き換えました。自動の確かめの例に文書の検査（リンク切れ・表記・組版・ビルド）を加え、見直しの決まりの置き場所を `CODING_STANDARDS.md` から `domain-modeling` の決まり（用語集・仕様・ADR）に替えました。
- 元が最初に読み込む `writing-for-agents` スキルは同梱していないので、呼びません。
- 苦労した場面を記録から拾う手順と、改善案ごとに場面・原因・改善案・観点を示す形を加えました。スキルそのものが苦労のもとになったときの観点（スキル）を加え、workloop のスキルは作業対象リポジトリでは直さないことにしました。
- 元の考え方（提案だけをして何も変えない、機械的な誤りは自動の確かめにする、決まりは見直す側に持たせる、`CLAUDE.md` は案内だけにする、確かめが 1 つもないリポジトリはそれ自体を挙げる、場面までたどれない一般論は出さない）は変えていません。
- mattpocock-skills プラグインも入れていると `retro` が 2 つ並びます。workloop と一緒に使うときは `workloop:retro` を使ってください。

## 更新の配り方

スキルを書くときの言葉は、`docs/GLOSSARY.md` にそろえます。

1. `skills/` などを編集する。
2. `.claude-plugin/plugin.json` の `version` を上げる。**上げないと配信されません。**
3. main に push する。

push せずに試すときは `claude --plugin-dir .` を使います。
