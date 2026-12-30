# Git 連携とプルリクエストのプレビュー

ここまでは `aws amplifygen3 deploy` で、手元のファイルをアップロードしてデプロイしてきました。リポジトリを Amplify につなぐと、push するだけで自動でデプロイされるようになります。

## リポジトリをつなぐ

```shell
cd notes-app
git push   # 先にリポジトリへ push しておく
aws amplifygen3 app edit --git https://github.com/<your-username>/amplify-gen3-workshop --git-branch main
```

- つなげられるのは github.com と gitlab.com のリポジトリだけです。
- 初回は、Amplify Gen 3 の GitHub App をリポジトリにインストールするよう求められます。**コマンドが表示するコンソールの URL から**インストールしてください。

> [!WARNING]
>
> このリポジトリでは、アプリがリポジトリ直下ではなく `notes-app` フォルダにあります。push からビルドするときにそのフォルダを使うよう、アプリのフォルダを指定します。
>
> ```shell
> aws amplifygen3 app edit --root-dir "notes-app"
> ```

つなぐと、次のように動きます。

| ブランチ | デプロイ先 |
|-|-|
| `main` | `production` |
| それ以外のすべてのブランチ | `preview` |

> [!IMPORTANT]
>
> **`main` に push すると、確認なしで本番に出ます。マイグレーションも本番の DB に適用されます。** 中級の「確認してから本番へ」の設定（自動公開を止める）は、push によるデプロイにも効きます。

## プルリクエストのプレビュー

リポジトリをつなぐと、`main` 以外のブランチからのプルリクエストごとに、`preview` 環境で確認用のデプロイが作られます。プルリクエストの画面に、デプロイの状態と URL が表示されます。

試してみます。

```shell
git switch -c feature/title
# 画面のタイトルなどを少し変える
git add -A && git commit -m "タイトルを変更"
git push -u origin feature/title
```

GitHub でプルリクエストを作り、プレビューの URL で変更を確認します。

> [!NOTE]
>
> `preview` は push ごとにもデプロイするため、プルリクエストを開いている間は、1 回の push で 2 回デプロイされます。プルリクエストのときだけデプロイしたい場合は、push によるデプロイを止めます。
>
> ```shell
> aws amplifygen3 env edit --deploy-on-push disable --env preview
> ```

## つなぐのをやめる

```shell
aws amplifygen3 app edit --git ""
```

**すべての環境の自動デプロイが止まります。** 実行する前に、チームで影響を確認してください。

参考: [公式チュートリアル: Next.js アプリをデプロイする（ステップ 3〜4）](https://docs.aws.amazon.com/ja_jp/amplify/latest/userguide/getting-started-next.html)
