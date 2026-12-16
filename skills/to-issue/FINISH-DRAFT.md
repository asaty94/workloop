# 詰め終えた下書きの Issue を、実行できる形にする

- サブ Issue がなく、作業が 1 つなら、新しく作らずに、下書きの Issue そのもののタイトルと本文を、その作業の Issue として書き直す。
- それ以外は、作業をサブ Issue として作る。下書きの Issue は、それらをまとめる親 Issue になるので、詰める前の中身が残らないように、タイトルと本文を [親 Issue の書き方](../to-parent-issue/PARENT-ISSUE.md)で書き直す。
- どちらのときも、書き直し・作成・紐付けがすべて済んだ後で、`gh issue edit <番号> -R <owner>/<repo> --remove-label draft` でラベルを外す。
