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

スキルは次の 4 つです。

| スキル | 呼び出し | 役割 |
|---|---|---|
| `workloop` | リポジトリのファイルを変える依頼で自動的に使われる。`/workloop:workloop` でも呼び出せる | 作業の進め方 |
| `grill-with-docs` | 人が `/workloop:grill-with-docs` で呼び出す（AI からは呼べない） | 作業の定義を問答で詰め、用語集（`GLOSSARY.md`）と ADR（`docs/adr/`）を書く |
| `grilling` | grill-with-docs から呼ばれる | 問答の進め方 |
| `domain-modeling` | grill-with-docs から呼ばれる | 用語集と ADR の書き方 |

`grill-with-docs`・`grilling`・`domain-modeling` は、Matt Pocock の [mattpocock/skills](https://github.com/mattpocock/skills) を改変せずに同梱したものです（後述）。workloop は、目的・完了条件を決めきれない作業や、計画・仕様を作る作業の定義で grill-with-docs を使う前提で書かれています。

```
skills/workloop/
├── SKILL.md         ディレクトリ構成、役割と委任、権限、手順 1〜12、
│                    Issue・PR、検証と確認、作業のログ、マージ
├── template/        ひな形
│   ├── log.md           作業のログ
│   ├── issue.md         Issue
│   └── pull_request.md  PR
└── scripts/
    └── check.sh     ログ・PR・Issue の形式の確認と、時間の記録の計算
skills/grill-with-docs/  grilling と domain-modeling を呼び出す
skills/grilling/         問答の進め方
skills/domain-modeling/  用語集・ADR の書き方（GLOSSARY-FORMAT.md、ADR-FORMAT.md）
agents/              サブエージェント execution・verification・confirmation
scripts/             プラグインの改善に使う情報の収集（作業対象リポジトリには不要）
```

サブエージェントは決まりを持たず、`workloop` を読み込んで対応する節に従います。

## 作業対象リポジトリ側に置くとよいもの

スキルは、作業対象リポジトリにある `specification/work/` の「レビュー項目の例」を参照します。なくても動きます。

`GLOSSARY.md` と `docs/adr/` は、grill-with-docs が必要になった時点で作ります。前もって用意する必要はありません。

### Issue・PR のテンプレート（任意）

AI は、スキルの `template/` のひな形で Issue と PR を書きます。スキルは、作業対象リポジトリの `.github/` のテンプレートを参照しません。人が GitHub の画面から作る Issue・PR も同じ形にしたいときは、`template/issue.md` を `.github/ISSUE_TEMPLATE/作業.md` に、`template/pull_request.md` を `.github/pull_request_template.md` にコピーします。

リポジトリ独自の項目を Issue・PR に書かせたいときは、そのリポジトリの `CLAUDE.md` に書きます。

## 改善のための情報収集

作業のログ（`work/log/*.md`）には、使ったプラグインの版と「workloop への気づき」の欄があります。`scripts/collect-feedback.sh` は、この欄を各リポジトリから集めて Markdown で出力します。

```sh
scripts/collect-feedback.sh > /tmp/workloop-feedback.md                     # 自動で探す
scripts/collect-feedback.sh owner/repo-a owner/repo-b > /tmp/workloop-feedback.md   # 指定する
```

- リポジトリを指定しないときは、GitHub のコード検索で `.claude/settings.json` に `workloop@workloop` があるリポジトリを探します。対象は、`gh` の認証で見えるリポジトリのうち、検索の索引に入っているものだけです。`.claude/settings.json` を置かずに使っているリポジトリは見つからないので、指定してください。
- 出力には業務の内容が混じることがあります。このリポジトリは公開されているので、出力はコミットせず、内容を確かめて必要なことだけを Issue にしてください。

## 同梱している第三者のスキル

`skills/grill-with-docs/`・`skills/grilling/`・`skills/domain-modeling/` は、[mattpocock/skills](https://github.com/mattpocock/skills) のコミット [`72188b2`](https://github.com/mattpocock/skills/tree/72188b29f453b07d5759c56e303e1542cb1cea92) から、改変せずにコピーしたものです。元の MIT License（Copyright (c) 2026 Matt Pocock）を、各フォルダの `LICENSE` に置いています。

- 改変しないでください。workloop との関わりは `skills/workloop/SKILL.md` の 9 章に書きます。
- 元の版に合わせるときは、上の 3 つのフォルダを元のリポジトリの `skills/engineering/grill-with-docs`・`skills/productivity/grilling`・`skills/engineering/domain-modeling` で置き換え、この節のコミットを書き換えます。
- mattpocock-skills プラグインも入れていると、同じスキルが 2 つ並びます。どちらを使っても動きますが、workloop と一緒に使うときは `workloop:` の付いたほうを使ってください。

## 更新の配り方

1. `skills/` などを編集する。
2. `.claude-plugin/plugin.json` の `version` を上げる。**上げないと配信されません。**
3. main に push する。

push せずに試すときは `claude --plugin-dir .` を使います。
