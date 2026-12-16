# 今のブランチを最新にする

`git fetch origin` の後、次のどちらかに当てはまれば行う。既定のブランチは `gh repo view --json defaultBranchRef` で分かる。

- 今のブランチの PR がすでにマージされていて（`gh pr list --head <ブランチ> --state merged --json number,headRefOid` の `headRefOid` が HEAD と同じ）、その後のコミットがない：今のコミットは片づいたものとして扱い、`git switch --no-track -c <名前> origin/<既定のブランチ>` で新しいブランチに移る。
- そうでなく、`origin/<既定のブランチ>` にないコミットがない：`git merge --ff-only origin/<既定のブランチ>` を行う。

残っている変更とぶつかって拒まれたら、変更を消したり退避したりせず、止めて伝える。
