# workloop

要件・実装で構成する業務と、作業の進め方を、Claude Code に守らせるスキル集です。

## インストール

Claude Code で、次の 2 つを別々に送ります。

```
/plugin marketplace add asaty94/workloop
```
```
/plugin install workloop@workloop
```

## スキル

### 人が呼び出すもの

- [define](./skills/entry/define/SKILL.md)：考えや下書きの Issue（`draft` ラベルの付いた、まだ詰めていない Issue）を問答で詰め、作業の Issue を作るまで進める。問答で書いた文書は、Issue を作る前にマージする。
- [execute](./skills/entry/execute/SKILL.md)：会話で決まった作業、または作業の Issue を、マージまで進める。進めるのは 1 つだけで、親 Issue を渡すと、何も変えずに止まって execute-parent-issue を案内する。開いている依存先があるときも、始めずに止まる。始めるときに自分を Issue の担当者にし、すでに担当者がいれば、続けてよいかを問う。終えた作業が最後のサブ Issue なら、親 Issue も閉じる。
- [execute-parent-issue](./skills/entry/execute-parent-issue/SKILL.md)：親 Issue を渡すと、サブ Issue の作業を、始められるものがなくなるまで並列で進め、1 つずつマージする。同時に進めるのは 3 つまでで、`/workloop:execute-parent-issue <番号> <数>` で変えられる。人への問いは、ほかに進められる作業がなくなったときにまとめて問う。親 Issue に開いている依存先があれば、始めずに止まる。サブ Issue がすべて閉じたら、親 Issue も閉じる。
- [triage](./skills/entry/triage/SKILL.md)：開いている Issue をすべてリポジトリの今の姿と照らし合わせ、閉じる・書き直す・紐付けを直すことで、どれもすぐ execute（親 Issue なら execute-parent-issue）にかけられる状態に整える。下書きの Issue は、問答で詰めて `draft` ラベルを外す。GitHub を変える前に、1 件ずつ承認を求める。最後に、同じ目的の Issue を、承認を求めずに親 Issue にまとめる。
- [retro](./skills/entry/retro/SKILL.md)：セッションを振り返り、次の作業がうまく進むように環境の直し方を提案し、次も起きそうなものを下書きの Issue にする。採る案は define か triage で詰め、要らないものは閉じる。
- [wait-what](./skills/entry/wait-what/SKILL.md)：分からなかった説明を、前提から平易に言い直させる。

### AI が自動で使うもの

define から先は、次の順に進みます。人に問うのは grill-with-docs の問答だけです。

```
define → grill-with-docs → to-pr（文書が変わったとき）→ to-issue → to-parent-issue（作業が複数で、親がないとき）
```

- [grill-with-docs](./skills/parts/grill-with-docs/SKILL.md)：問答で作業の定義を詰めながら、用語集・ADR・要件集を書く。
- [to-issue](./skills/parts/to-issue/SKILL.md)：決まったことを作業に分け、Issue を作って依存を紐付ける。結果しだいで実装をやめるか作るものが変わることが残っていれば、その場で確かめるか、判断する作業の Issue に分けて実装の依存先にし、分けた理由を報告する。下書きの Issue は、詰めた中身にして `draft` ラベルを外す。
- [to-parent-issue](./skills/parts/to-parent-issue/SKILL.md)：複数の作業の Issue を、サブ Issue としてまとめる親 Issue を作る。

execute から先は、次の順に進みます。dive の中で人に問うのは human-check だけで、問うことがなければそのままマージします。人にしかできない操作があるときだけ、step-by-step か decide が wizard を呼んで操作を頼みます。リポジトリに変更が残らない作業では、PR を作らず、結果を Issue にコメントして閉じます（Issue がなければ会話で伝えます）。途中で止まると、作りかけのコミットがあれば担当者を付けたままブランチ名と理由を Issue にコメントし、なければ担当者を外します。decide は、案を選ぶときなどに人に問います。できるかどうかの事実を確かめるときは、結果を報告するだけで、人に選ばせません。答えが出たら、判断する作業の Issue を閉じる前に、それを待っていた Issue に答えを書き込みます。答えが「できない」などで、待っていた Issue が答えに合わなくなるおそれがあるときは、それと、それに依存する Issue を、閉じるか・詰め直すか・そのまま始められるようにするかを人に問います。

```
execute → route ─ 実装する作業 → dive：target → step-by-step → ai-check → human-check → to-pr
                └ 判断する作業 → decide → 待っていた Issue に答えを反映 → 答えを取り込む変更を dive へ
```

execute-parent-issue は、作業ごとにサブエージェントと作業ツリーを分け、それぞれに route から同じ順で human-check まで進めさせます。人に問うことと、to-pr でのマージは、execute-parent-issue を起動したセッションがまとめて受け持ちます。マージの前には、最新の main を取り込んで確かめ直します。下書きの Issue と、担当者のいる Issue は飛ばし、同じファイルを変えそうな作業は同時に進めません。

- [route](./skills/parts/route/SKILL.md)：作業の種類を見分けて dive か decide に渡し、判断の答えを、待っていた Issue に反映する。
- [dive](./skills/parts/dive/SKILL.md)：1 つの作業を、target から to-pr までの 5 つのスキルを順に呼んでマージまで進める。
- [target](./skills/parts/target/SKILL.md)：何をするかと確かめ方を決め、作業用のブランチを用意する。
- [step-by-step](./skills/parts/step-by-step/SKILL.md)：要件を 1 つずつ進めて確かめ、コミットする。
- [wizard](./skills/parts/wizard/SKILL.md)：外部サービスの設定や秘密の値の入力など、人にしかできない操作を 1 段ずつ案内するスクリプトを作る。step-by-step か decide の途中で、要るときだけ使う。
- [ai-check](./skills/parts/ai-check/SKILL.md)：新しいコンテキストの AI が、要件と決まりの観点で見直して直す。
- [human-check](./skills/parts/human-check/SKILL.md)：合意が変わる・取り消しにくい・AI では判断できないことだけを人に問う。作業の外で気づいた具体的な問題と、後に回した要件は、`draft` ラベルの Issue にする。
- [to-pr](./skills/parts/to-pr/SKILL.md)：push して PR（概要・変更・AI が決めたこと）を作り、スカッシュマージする。
- [decide](./skills/parts/decide/SKILL.md)：話し合うだけでは決められない問いに、プロトタイプ（試作）で答えを出す。仕組みがうまく回るか、どの案がよいか、できるかどうかを受け持つ。
- [domain-modeling](./skills/parts/domain-modeling/SKILL.md)：用語集・ADR・要件集の置き場所と書き方を定め、業務の言葉を詰める。
- [grilling](./skills/parts/grilling/SKILL.md)：問答の進め方。
- [writing-for-agents](./skills/parts/writing-for-agents/SKILL.md)：スキルや `CLAUDE.md` など、エージェントが読む文書の書き方の基準。書く・直すときと、retro が直し方を考えるときに使う。
- [ask-human](./skills/parts/ask-human/SKILL.md)：利用者に問うときの形。ほかのスキルは、利用者に問うときにこれを呼ぶ。

一部のスキルは [mattpocock/skills](https://github.com/mattpocock/skills) をもとにしています。ライセンスは各スキルのフォルダの `LICENSE` にあります。
