# VPC 内のシステムとの接続、独自のファイアウォール（Pro プラン）

> [!IMPORTANT]
>
> この章の機能は **Pro プラン以上**で使えます。無料の Basic プランでは使えません。料金は [Amplify の料金ページ](https://aws.amazon.com/jp/amplify/pricing/) で確認してください。

## VPC 内のシステムとの接続

社内システムや既存のデータベースなど、VPC の中にある非公開のリソースに、アプリのサーバー側のコードから接続します。

> [!NOTE]
>
> アプリを公開するだけなら、VPC やセキュリティグループの設定は不要です。この機能が必要なのは「アプリから VPC の中のものを呼びたい」ときだけです。

### 事前に用意するもの

| もの | 条件 |
|-|-|
| サブネット | `0.0.0.0/0` への経路が **NAT ゲートウェイ**に向いていること（インターネットゲートウェイでは動かない） |
| セキュリティグループ | 外向きの 443 番を許可していること |
| IAM ロール（オペレーターロール） | `network-connectors.amplifygen3.amazonaws.com` が引き受けられる信頼ポリシーを持つこと。このロールは自分で作る |

NAT ゲートウェイが必要なのは、接続後はアプリのサーバーの通信がすべて VPC を通るためです。アプリ自身のバックエンドや npm（ビルド時）にも、NAT ゲートウェイを通って出ていきます。

### 接続する

```shell
cd notes-app

# VPC への接続口を作る（数分かかる）
aws amplifygen3 network create --name corp-vpc \
  --subnet <サブネットID> --security-group <セキュリティグループID> \
  --operator-role-arn <オペレーターロールのARN> \
  --watch --timeout 10m

# 環境に接続する（次のデプロイから有効）
aws amplifygen3 network connect --name corp-vpc --env preview
aws amplifygen3 deploy
```

ブラウザからバックエンドへの通信は、この設定の影響を受けません。

## 独自のファイアウォール（AWS WAF）

すべてのアプリには、最初から AWS が管理するファイアウォール（WAF）がかかっています。このルールは変更できません。

Pro プランでは、自分で作った Web ACL に置き換えられます。たとえば、社内の IP アドレスだけを許可する、特定の国からの通信を拒否する、といったルールを追加できます。

- Web ACL は自分で作ります（`CLOUDFRONT` スコープ、**us-east-1** リージョン。アプリのリージョンに関係なく）。
- 置き換えると、AWS 管理のルールは外れます。**自分の Web ACL にも、AWS のマネージドルールグループを含めてください。**

```shell
aws amplifygen3 app edit --firewall-web-acl <Web ACL の ARN>
```

Basic プランでは、このコマンドは `The Amplify Basic plan does not include web ACL association.` で失敗します。
