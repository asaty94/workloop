# エピックから作業を 1 つ選ぶ

- サブ Issue を並んでいる順に見て、次をすべて満たす最初の 1 つを作業とする。残りのサブ Issue は、この実行では行わない。
  - 開いている。
  - `draft` ラベルが付いていない。
  - 依存先（`gh api --paginate repos/<owner>/<repo>/issues/<番号>/dependencies/blocked_by`）がすべて閉じている。
- 選んだサブ Issue がさらにサブ Issue を持てば、その中から同じように選ぶ。中に選べるものがなければ、次の並びの Issue に進む。最後まで選べるものがなければ、サブ Issue ごとに理由を示して止める。
