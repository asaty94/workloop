# 下書きの Issue を作る

下書きの Issue とは、`draft` ラベルの付いた、人とまだ詰めていない Issue である。作業の Issue と同じリポジトリ（Issue がなければ今のリポジトリ）に作る。

- 同じ問題の開いている Issue があれば作らない（`gh issue list -R <owner>/<repo> --search "<言葉>"` で探す）。
- `gh label list -R <owner>/<repo> --search draft` に `draft` ラベルがなければ、先に `gh label create draft -R <owner>/<repo> --description "人とまだ詰めていない Issue"` で作る。
- タイトルと本文は、[作業の Issue の書き方](../to-issue/ISSUE.md)に従って書く。概要には、どこで何が起きるかと、どの作業で気づいたかを書く。問題の場所は、ファイル名で示してよい。要件は、問題がなくなったと分かる条件だけにし、直し方を決めない。
- `gh issue create -R <owner>/<repo> --label draft --title "..." --body-file <ファイル>` で作る。

## 作業の残りを書くとき

済まなかった要件や操作を後に回すときは、残った部分だけを書く。作業の Issue は閉じるので、何が残ったかを新しい Issue だけで分かるようにする。

- 作業の Issue そのものは、同じ問題の Issue とみなさない。
- 概要には、どの作業の残りか、何が済んで何が残ったか、その理由、どう進めるかの候補を書く。
- 要件には、残った要件だけを書く。
