# workloop

仕様・実装で構成する業務と、作業の進め方を、Claude Code に守らせるスキル集です。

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

- [to-issue](./skills/to-issue/SKILL.md)：会話・仕様を、作業の Issue にまとめて GitHub に作る。grill-with-docs の問答が済んでいなければ先に問答を進め、済んだら確認せずに作る。
- [to-epic](./skills/to-epic/SKILL.md)：複数の作業の Issue を、サブ Issue としてまとめるエピックを作る。to-issue で作業を複数作った後に使う。
- [execute](./skills/execute/SKILL.md)：会話で決まった作業、または作業の Issue を、作業の要件ごとに確かめながら行い、コミットする。
- [to-pr](./skills/to-pr/SKILL.md)：execute でコミットした作業のうち、合意から外れたところと、execute が書き残した直さなかった指摘・作業の外で気づいたことを PR の前に問い、片づいたら push して PR（概要・変更）を作る。
- [triage](./skills/triage/SKILL.md)：開いている Issue をすべてリポジトリの今の姿と照らし合わせ、閉じる・書き直す・紐付けを直すことで、どれもすぐ execute にかけられる状態に整える。
- [retro](./skills/retro/SKILL.md)：セッションを振り返り、次の作業がうまく進むように環境の直し方を提案する。
- [wait-what](./skills/wait-what/SKILL.md)：分からなかった説明を、前提から平易に言い直させる。
- [grill-with-docs](./skills/grill-with-docs/SKILL.md)：問答で作業の定義を詰めながら、用語集・ADR・仕様を書く。

### AI が自動で使うもの

- [prototype](./skills/prototype/SKILL.md)：話し合うだけでは決められない問いに、プロトタイプ（試作）で答えを出す。
- [domain-modeling](./skills/domain-modeling/SKILL.md)：用語集・ADR・仕様の置き場所と書き方を定め、業務の言葉を詰める。
- [grilling](./skills/grilling/SKILL.md)：問答の進め方。
- [ask-human](./skills/ask-human/SKILL.md)：利用者に問うときの形。ほかのスキルは、利用者に問うときにこれを呼ぶ。

一部のスキルは [mattpocock/skills](https://github.com/mattpocock/skills) をもとにしています。ライセンスは各スキルのフォルダの `LICENSE` にあります。
