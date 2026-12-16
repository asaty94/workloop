---
name: to-parent-issue
description: define スキルから呼ばれ、to-issue で作った複数の作業の Issue を、新しく作る親 Issue のサブ Issue としてまとめる。
---

# 作業の Issue を親 Issue にまとめる

この手順は、親 Issue を新しく作ってまとめることだけを扱う。既存の親 Issue に作業を足すなら、`/workloop:define` に親 Issue の番号を渡すよう案内する。

利用者に何も問わずに、親 Issue の作成まで進める。進められないときは、問わずに止めて理由を伝える。

## 1. まとめる Issue を集めて確かめる

引数に番号・URL を渡されたらそれを、なければ会話の中で作った作業の Issue を対象にする。見当たらなければ、止めて伝える。

対象ごとに、状態と、サブ Issue・親・依存先（[LINKS.md](../to-issue/LINKS.md) の「読む」）を調べる。次のどれかに当たれば、作らずに止めて、当たった Issue と理由を示す。親の付け替えや、対象から外すことを勝手にしない。

- Issue が 1 つしかない
- 今のリポジトリと別のリポジトリの Issue がある（URL のリポジトリが違えば、番号だけ取り出して読み替えない）
- すでに親を持つ
- すでにサブ Issue を持つ
- すでに閉じている
- 紐付けを読めない

## 2. GitHub に作る

- [PARENT-ISSUE.md](PARENT-ISSUE.md) に従ってタイトルと本文を書き、`gh issue create --title "..." --body-file <ファイル>` で作る。ラベルは付けない。
- 対象を 1 つずつサブ Issue にする（LINKS.md の「すでにある Issue の紐付けを変える」）。対象の Issue と依存は変えない。
- 途中で失敗したら止め、紐付けた Issue と紐付けていない Issue を示す。作った親 Issue は消さない。

作り終えたら、親 Issue の番号・URL を示す。
