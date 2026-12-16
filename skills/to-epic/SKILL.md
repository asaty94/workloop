---
name: to-epic
description: 複数の作業の Issue を、新しく作るエピックのサブ Issue としてまとめる。to-issue で作業を複数作った後に使う。エピックそのものは作業ではない。
disable-model-invocation: true
---

# 作業の Issue をエピックにまとめる

- **作業**：1 つの Issue で扱い、単独で完了を確かめられる仕事のまとまり。
- **エピック**：複数の作業の Issue を、GitHub のサブ Issue としてまとめる親の Issue。エピックそのものは作業ではない。

この手順は、エピックを新しく作ってまとめることだけを扱う。既存のエピックに作業を足すなら、`/workloop:to-issue` にエピックの番号を渡すよう案内する。

利用者に問うときは、どの場面でも `ask-human` スキルを呼び、その形で問う。

## 手順

### 1. まとめる Issue を集めて確かめる

- `gh repo view --json nameWithOwner` で、エピックを作るリポジトリ（`<owner>/<repo>`）を確かめる。
- 引数に番号・URL を渡されたらそれを、なければ会話の中で作った作業の Issue を対象にする。見当たらなければ、どの Issue をまとめるかを `ask-human` の形で問う。
- 対象ごとに次を調べる。
  - `gh issue view <番号> -R <owner>/<repo> --json number,title,state`
  - `gh api repos/<owner>/<repo>/issues/<番号>/sub_issues`：失敗したら止める。成功していれば、次の `/parent` の 404 は親なしの意味。
  - `gh api repos/<owner>/<repo>/issues/<番号>/parent`
  - `gh api repos/<owner>/<repo>/issues/<番号>/dependencies/blocked_by --jq '.[].number'`：依存先

次のどれかに当たれば、作らずに止めて、当たった Issue と理由を示し、どうするかを `ask-human` の形で問う。親の付け替えや、対象から外すことを勝手にしない。

- Issue が 1 つしかない
- 別のリポジトリの Issue がある（URL のリポジトリが違えば、番号だけ取り出して読み替えない）
- すでに親を持つ
- すでにサブ Issue を持つ
- すでに閉じている

### 2. 下書きを見せて承認を得る

タイトルと本文の下書きを見せ、このまま作ってよいかを `ask-human` の形で問う。承認を得るまで作らない。

### 3. GitHub に作る

- 本文を `mktemp` の一時ファイルに書き、`gh issue create -R <owner>/<repo> --title "..." --body-file <ファイル>` で作る。ラベルは付けない。
- 対象を 1 つずつサブ Issue にする：`gh api --method POST repos/<owner>/<repo>/issues/<エピックの番号>/sub_issues -F sub_issue_id=<database id>`。database id は `gh api repos/<owner>/<repo>/issues/<番号> --jq .id` で得る。
- 途中で失敗したら止め、紐付けた Issue と紐付けていない Issue を示す。作ったエピックは消さない。
- 対象の Issue と依存は変えない。

作り終えたら、エピックの番号・URL を示す。

## エピックの書き方

**タイトル**：まとめた作業がすべて終わったときに何ができているかを短く書く。接頭辞（`[Epic]` など）は付けない。

**本文**：「概要」の見出しの下に、文章と図だけを書く。詳細・要件・対象外は、各作業の Issue に任せる。

````markdown
## 概要

<まとめた作業全体の目的と背景。経緯を知らない人にも分かるように 2〜3 文で>

```mermaid
graph LR
  i26["#26 用語集にエピックを加える"] --> i27["#27 to-epic スキルを加える"]
  i28["#28 README に to-epic を加える"]
```
````

図には、まとめた Issue をすべてノードにし、依存先から依存する作業へ矢印を引く。依存のない Issue も単独のノードとして載せる。矢印は、まとめた Issue どうしの依存だけを描く。
