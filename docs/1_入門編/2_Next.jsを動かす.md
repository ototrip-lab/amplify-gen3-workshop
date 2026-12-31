# Next.js を動かす

**作業目安：10 分**

## 入門編で作るもの

Amplify Gen 3 の公式チュートリアル「[フルスタックアプリケーションを作成する](https://docs.aws.amazon.com/ja_jp/amplify/latest/userguide/getting-started-tutorial-fullstack.html)」のノートアプリを作ります。各ユーザーがサインアップし、自分のノートだけを追加・閲覧できるアプリです。

公式チュートリアルと同じ内容を、**1 章ごとに動かして確かめられる順番**に並べ替えています。

| 章 | やること | 章の終わりに確かめること |
|-|-|-|
| 2（この章） | Next.js のアプリを作って動かす | ブラウザに Next.js の画面が出る |
| 3 | Amplify のバックエンドを起動する | ローカルコンソールに空のデータベースが見える |
| 4 | ノートのテーブルを作る | ローカルコンソールに notes テーブルが見える |
| 5 | 画面とバックエンドをつなぐ | サインアップしてノートを追加できる |
| 6 | Kiro で機能を追加する | ノートを削除できる |
| 7 | AWS にデプロイする | 本番の URL でアプリが動く |

### 全体像

できあがるアプリは、次の 3 つの部品でできています。

```
ブラウザ
  │  画面を表示する
  ▼
Next.js（画面）                       ← app/ フォルダのコード（2 章・5 章）
  │  lib/backend.ts を通して呼ぶ
  ▼
Amplify のバックエンド                 ← 3 章で起動する
  ├─ サインイン（最初から入っている）
  └─ Data API（データの読み書き）
        │
        ▼
     データベース（Postgres）          ← 表は migrations/ の SQL で作る（4 章）
```

この 3 つの部品の組が、**ローカル**（自分の PC か Codespace）、**preview**（確認用）、**production**（本番）の 3 か所に別々にあります。入門編の 2〜6 章ではローカルだけを使い、7 章で preview と production に出します。

> [!TIP]
>
> わからない言葉やコードがあったら、Kiro に聞いてみましょう。
>
> ```shell
> kiro-cli
> > Next.js の app/page.tsx は何をするファイルですか？初心者向けに説明してください。
> ```

## 1. Next.js のアプリを作る

リポジトリのフォルダ（`amplify-gen3-workshop`）で、次のコマンドを実行します。

```shell
npx create-next-app@latest notes-app --ts --app --eslint --no-tailwind --no-src-dir --import-alias "@/*" --use-npm --yes
cd notes-app
```

[Next.js](https://nextjs.org/) は、React で Web アプリを作るためのフレームワークです。`notes-app` フォルダに、アプリのひな形が作られます。

> [!NOTE]
>
> `Need to install the following packages: create-next-app@... Ok to proceed? (y)` と聞かれたら `y` を入力します。

### 作られるファイル

`notes-app` フォルダの中身は次のとおりです。**画面（フロントエンド）のコードは `app/` フォルダに置きます。**

```
notes-app/
├── app/                  ← 画面のコードを置くフォルダ
│   ├── page.tsx          ← トップページ（/）の画面。この章の 3 と 5 章で書き換える
│   ├── layout.tsx        ← すべてのページに共通の外枠（<html> や <body>、ページのタイトル）
│   ├── globals.css       ← すべてのページに効く CSS
│   ├── page.module.css   ← page.tsx 用の CSS（5 章で使わなくなる）
│   └── favicon.ico       ← ブラウザのタブに出るアイコン
├── public/               ← 画像などをそのまま公開するフォルダ（/next.svg のような URL で開ける）
├── next.config.ts        ← Next.js の設定。5 章で書き換える
├── package.json          ← 使うライブラリと、npm run dev などのコマンドの一覧
├── package-lock.json     ← インストールしたライブラリの正確なバージョン（自動で更新される）
├── tsconfig.json         ← TypeScript の設定
├── eslint.config.mjs     ← コードの書き方をチェックする ESLint の設定
├── AGENTS.md             ← AI コーディングツール向けの注意書き（Kiro もこれを読む）
├── README.md             ← Next.js の説明（このワークショップでは使わない）
├── .gitignore            ← Git にコミットしないファイルの一覧
└── node_modules/         ← インストールされたライブラリ（コミットしない）
```

この後の章で、次のファイルとフォルダが増えます。

| ファイル・フォルダ | 作る章 | 役割 |
|-|-|-|
| `amplify.jsonc` | 3 章（`local init`） | Amplify の設定 |
| `migrations/` | 3 章と 4 章 | データベースの変更（SQL） |
| `lib/backend.ts` | 5 章（自分で作る） | 画面からバックエンドを呼ぶための入り口 |

> [!TIP]
>
> **画面の URL と `app/` のフォルダは対応しています。** `app/page.tsx` は `/`（トップページ）、`app/about/page.tsx` を作れば `/about` のページになります。このワークショップでは `app/page.tsx` の 1 ページだけを使います。
>
> 画面の部品を別のファイルに分けたいときは、`components/` フォルダを作って置くのが一般的です（Kiro が作ることもあります）。

<details>
<summary>コマンドのオプションの意味</summary>

| オプション | 意味 |
|-|-|
| `--ts` | TypeScript を使う |
| `--app` | App Router（`app/` フォルダで画面を作る方式）を使う |
| `--eslint` | ESLint（コードのチェック）を入れる |
| `--no-tailwind` | Tailwind CSS を入れない |
| `--no-src-dir` | `src/` フォルダを作らず、`app/` をすぐ下に置く |
| `--import-alias "@/*"` | `@/lib/backend` のように、`notes-app` からの場所でファイルを読み込めるようにする |
| `--use-npm` | パッケージ管理に npm を使う |
| `--yes` | 残りの質問にすべて既定値で答える |

</details>

## 2. 起動して画面を見る

```shell
npm run dev
# ✓ Ready in ...
```

画面を開きます。

| ローカルの PC | Codespaces |
|-|-|
| http://localhost:3000 | 「ポート」タブの 3000 番（ラベル: アプリ）の地球アイコン。右下に出る「ブラウザーで開く」の通知からも開ける |

Next.js のロゴと「To get started, edit the page.tsx file.」のような案内が表示されれば成功です。

## 3. 画面のコードを書き換えてみる

`app/page.tsx` を開き、中身を**すべて**次のコードに置き換えて保存します。

```tsx
export default function Home() {
  return (
    <main style={{ padding: 32 }}>
      <h1>はじめての Next.js</h1>
      <p>このページは app/page.tsx に書かれています。</p>
      <p>文字を書き換えて保存すると、すぐに画面が変わります。</p>
    </main>
  );
}
```

ブラウザの画面が「はじめての Next.js」に変わります。続けて、`<h1>` の中の文字を自分の名前などに変えて保存し、画面がすぐに変わることも試してみましょう。

**画面のコードは `app/` にあり、保存するとすぐ反映される**ことを確かめられれば OK です。このページは 5 章で、ノートアプリの画面に置き換えます。

> [!NOTE]
>
> Codespaces で自動で変わらない場合は、ブラウザを再読み込みしてください。

## 4. 止める

確認できたら、`npm run dev` を動かしているターミナルで **Ctrl + C** を押して止めます。

> [!IMPORTANT]
>
> 次の章からは、`npm run dev` ではなく `aws amplifygen3 local run` で起動します。`local run` が、バックエンドと Next.js の両方を起動してくれます。`npm run dev` を止めずにおくと、3000 番のポートがふさがったままになります。

## 5. コミットする

```shell
git add -A
git commit -m "Next.js のアプリを作成"
```

次は [3\_バックエンドを起動する.md](3_バックエンドを起動する.md) に進んでください。
