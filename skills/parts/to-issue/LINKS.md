# Issue の紐付け

依存と親子関係を、GitHub の機能で読む・変える。

## 読む

`gh api --paginate repos/<owner>/<repo>/issues/<番号>/` の後に、次を付ける。

- `sub_issues`：サブ Issue
- `parent`：親。`sub_issues` が成功していれば、404 は親がないという意味。
- `dependencies/blocked_by`：依存先（先に終えるべき Issue）
- `dependencies/blocking`：この Issue に依存している Issue

## 作るときに紐付ける

`gh issue create` に `--blocked-by <番号>,<番号>` と `--parent <番号>` を付ける（`gh` 2.94 以降）。古い `gh` では、作った後に次の節のコマンドで紐付ける。

## すでにある Issue の紐付けを変える

渡すのは database id で、`gh api repos/<owner>/<repo>/issues/<番号> --jq .id` で得る（`#番号` や `node_id` ではない）。

- 依存を加える：`gh api --method POST repos/<owner>/<repo>/issues/<番号>/dependencies/blocked_by -F issue_id=<依存先の database id>`
- 依存を外す：`gh api --method DELETE repos/<owner>/<repo>/issues/<番号>/dependencies/blocked_by/<依存先の database id>`
- サブ Issue にする：`gh api --method POST repos/<owner>/<repo>/issues/<親の番号>/sub_issues -F sub_issue_id=<子の database id>`
- サブ Issue から外す：`gh api --method DELETE repos/<owner>/<repo>/issues/<親の番号>/sub_issue -F sub_issue_id=<子の database id>`
