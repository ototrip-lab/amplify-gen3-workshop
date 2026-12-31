# Git 連携とプルリクエストのプレビュー

ここまでは `aws amplifygen3 deploy` で、手元のファイルをアップロードしてデプロイしてきました。リポジトリを Amplify につなぐと、push するだけで自動でデプロイされるようになります。

## リポジトリをつなぐ

`notes-app` フォルダで、次の 3 つを**この順番で**行います。

### 1. アプリのフォルダを指定する

```shell
cd notes-app
aws amplifygen3 app edit --root-dir "notes-app"
```

このリポジトリでは、アプリがリポジトリ直下ではなく `notes-app` フォルダにあります。Git からのビルドは GitHub のリポジトリ全体を取ってくるので、どのフォルダでビルドするかを先に指定します。

> [!IMPORTANT]
>
> **必ずリポジトリをつなぐ前に行ってください。** 指定しないままつなぐと、リポジトリ直下でビルドが始まり、`npm ci` が失敗します（`package.json` と `package-lock.json` がリポジトリ直下にないため）。
>
> 先につないで失敗した場合は、この手順を行ってから、中身を変えずに push し直します。
>
> ```shell
> git commit --allow-empty -m "Amplify のアプリのフォルダを指定して再デプロイ"
> git push
> ```

### 2. リポジトリに push する

```shell
git push
```

### 3. リポジトリをつなぐ

```shell
aws amplifygen3 app edit --git https://github.com/<your-username>/amplify-gen3-workshop --git-branch main
```

- `<your-username>` は自分の GitHub のユーザー名に置き換えます。
- つなげられるのは github.com と gitlab.com のリポジトリだけです。
- GitHub の認証がまだの場合は、コマンドが止まります。次の「GitHub の認証がまだの場合」の手順で認証してから、もう一度実行します。

### GitHub の認証がまだの場合

初めてつなぐときは、Amplify Gen 3 が GitHub のリポジトリを読めるように認証が必要です。認証がまだだと、コマンドは何も変更せずに止まり、次のようなメッセージと、AWS コンソールのページの URL を表示します。

```text
GitHub account '<your-username>' is not connected to Amplify.
（または）Amplify can't access the GitHub repository '<your-username>/amplify-gen3-workshop'
```

次の手順で認証します。

1. 表示された URL を、ブラウザで開く（AWS コンソールにサインインしていない場合は、サインインを求められる。**このアプリと同じ AWS アカウント**でサインインする）
2. 開いたコンソールのページで、「**再認証**」をクリックする
3. GitHub の認証確認の画面が開く（GitHub にサインインしていない場合は、サインインを求められる）
4. AWS Amplify Gen 3 の GitHub App を入れる先として自分のアカウントを選び、このリポジトリ（`amplify-gen3-workshop`）へのアクセスを許可する
5. 許可するとコンソールのページに戻る。ターミナルに戻り、「3. リポジトリをつなぐ」のコマンドをもう一度実行する

> [!WARNING]
>
> **GitHub のサイトから直接 GitHub App をインストールしても、Amplify にはつながりません。** 必ず、コマンドが表示した AWS コンソールのページから認証してください。

> [!NOTE]
>
> 画面のボタンや項目の名前は、変わることがあります。手順書と違う場合は、「GitHub の認証」「GitHub App のインストール」にあたるボタンを探してください。

### つないだ後の動き

つなぐと、次のように動きます。

| ブランチ | デプロイ先 |
|-|-|
| `main` | `production` |
| それ以外のすべてのブランチ | `preview` |

> [!IMPORTANT]
>
> **`main` に push すると、確認なしで本番に出ます。マイグレーションも本番の DB に適用されます。** 業務アプリ編の「確認してから本番へ」の設定（自動公開を止める）は、push によるデプロイにも効きます。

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
