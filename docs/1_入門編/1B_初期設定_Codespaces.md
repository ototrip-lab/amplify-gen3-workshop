# 初期設定（GitHub Codespaces）

GitHub Codespaces で作業する人向けの手順です。自分の PC で作業する人は [1A\_初期設定\_ローカル.md](1A_初期設定_ローカル.md) を見てください。

[GitHub Codespaces とは？](https://docs.github.com/ja/codespaces/about-codespaces/what-are-codespaces)

## 1. アカウントを用意する

- AWS アカウント（Admin 相当）
  - MFA 必須のユーザーでは `aws login` で完遂できない場合があります。その場合は別の方法で認証情報を設定してください。
- AWS Builder ID（Kiro CLI のログインに使用）
  - [Profile ページ](https://profile.aws.amazon.com/)にログインしておいてください。
- GitHub アカウント（Codespaces を利用できること）

> [!NOTE]
>
> **費用について**: 個人の GitHub アカウントには、Codespaces の無料枠が毎月あります。無料枠を超えると料金がかかります。最新の条件は [GitHub Codespaces の課金について](https://docs.github.com/ja/billing/managing-billing-for-your-products/managing-billing-for-github-codespaces/about-billing-for-github-codespaces) を確認してください。
>
> Codespace は、起動している間だけでなく、停止している間もストレージを消費します。使い終わったら削除してください（[後処理](../後処理.md)）。

## 2. リポジトリを用意する

1. [ワークショップのリポジトリ](https://github.com/ototrip-lab/amplify-gen3-workshop)を開く
2. 右上の「Use this template」→「Create a new repository」
3. リポジトリ名に `amplify-gen3-workshop` を入力
4. **Private** を選択して「Create repository」

> [!WARNING]
>
> 意図せず Public で作成した場合は、削除して作り直してください。

## 3. Codespace を作成する

1. 作成したリポジトリのページで「Code」ボタンをクリック
2. 「Codespaces」タブを選択
3. 「Create codespace on main」をクリック

ブラウザの中で VS Code のエディタが開きます。Node.js、AWS CLI、Docker は、リポジトリの Dev Container の設定（`.devcontainer/devcontainer.json`）で自動的にインストールされます。5 分程度かかります。

以降の作業は、**このエディタのターミナル**で行います。ターミナルが表示されていない場合は、メニュー（左上の ≡）→「ターミナル」→「新しいターミナル」で開きます。

> [!TIP]
>
> 作業は `/workspaces/amplify-gen3-workshop` フォルダで始まります。リポジトリ名を変えた場合は、`/workspaces/<リポジトリ名>` です。

### 動くことを確認する

```shell
node -v                # v24 系
aws amplifygen3 help   # invalid choice にならなければ OK
docker info            # エラーにならなければ OK
```

## 4. AWS にログインする

データを東京リージョンに置くため、リージョンは **ap-northeast-1（東京）** を指定します。

Codespace の中ではブラウザを開けないため、`--remote` を付けます。

```shell
aws login --remote
> AWS Region: ap-northeast-1
```

1. 表示された URL を、手元のブラウザで開く
2. AWS にサインインする
3. 画面に表示された verification code をコピーし、ターミナルに貼り付ける

`Updated profile default to use arn:aws:iam::...` と表示されれば完了です。ログインできたかを確認します。

```shell
aws sts get-caller-identity   # 自分のアカウント ID が表示されれば OK
aws amplifygen3 app list      # No apps found in this account and region. と表示されれば OK
```

> [!TIP]
>
> `aws amplifygen3` は、ログイン時に指定したリージョンで動きます。リージョンを確認するには `aws configure get region` を実行してください。

## 5. Kiro CLI を用意する

Codespace の中に Kiro CLI をインストールします。Codespace を新しく作るたびに必要です。

```shell
curl -fsSL https://cli.kiro.dev/install | bash
```

インストール後に `kiro-cli` が見つからない場合は、ターミナルを開き直してください。

ログインします。

```shell
kiro-cli login --use-device-flow
❯ Use with Builder ID

# URL が表示されるので、手元のブラウザで開き、アクセスを許可する
```

`Logged in successfully` と表示されれば完了です。

### Amplify Gen 3 のスキルを入れる

Kiro が Amplify Gen 3 のコマンドや設定を正しく扱えるように、AWS が提供するスキルを入れます。

```shell
aws agent-toolkit add-skill --skill-name aws-amplify --agent kiro
```

> [!TIP]
>
> 他の AI コーディングツールを使う場合は、`--agent` を変えるとそのツールに入れられます（例: `claude-code`、`cursor`）。`--agent` を省略すると、見つかったすべてのツールに入ります。

## 6. 初期設定完了の確認

```shell
kiro-cli
> Amplify Gen 3 で、Next.js アプリにバックエンドを付けてローカル開発を始めるには、どのコマンドを使いますか？
```

`aws amplifygen3 local init --type fullstack` を使う、という趣旨の回答が返れば完了です。`/quit` で終了します。

> [!NOTE]
>
> `npx ampx sandbox` と答えた場合、それは Amplify Gen 2 のコマンドです。スキルが入っていない可能性があるので、上の `add-skill` をもう一度実行してください。

> [!NOTE]
>
> フォルダで初めて `kiro-cli` を起動すると、「**Trust this workspace?**」という画面が出ます。そのフォルダの設定を Kiro に読み込ませてよいかの確認です。自分で作ったリポジトリなので「**Trust**」を選びます。この確認はフォルダごとに 1 回だけです。

> [!NOTE]
>
> Kiro は、コマンドの実行やファイルの書き込みの前に、許可を求めるパネルを表示します。
>
> | 選択肢 | 意味 |
> |-|-|
> | **Yes** | 今回だけ許可する |
> | **Trust** | 同じ操作を今後も自動で許可する。シェルのコマンドでは、許可する範囲（そのコマンドだけ、`git *` のようにコマンド全体、すべてのコマンド）を選べる |
> | **No** | 許可しない |
>
> 本ワークショップでは **Trust** で問題ありません。不安な場合は、都度 **Yes** で許可してください。Trust の範囲を選ぶ画面では、`s` キーで保存先（このセッションだけ / このフォルダ / ユーザー全体）を切り替えられます。初期値は「このセッションだけ」です。
>
> 詳しくは [Kiro のドキュメント（Permissions）](https://kiro.dev/docs/permissions/) を参照してください。

## Codespaces で覚えておくこと

| こと | 内容 |
|-|-|
| 自動で停止する | しばらく操作しないと、Codespace は自動で停止します。再開したら、ローカルバックエンドを起動し直します（[作業環境ごとの手順](../作業環境ごとの手順.md#作業を中断再開する)） |
| ポートの公開設定 | 3001 番を Public にする作業があります（入門編 3 章）。再開後は Private に戻っていることがあるので、毎回確認します |
| 画面の URL | `http://localhost:3000` ではなく、`https://<Codespace の名前>-3000.app.github.dev` です |

次は [2\_Next.jsを動かす.md](2_Next.jsを動かす.md) に進んでください。
