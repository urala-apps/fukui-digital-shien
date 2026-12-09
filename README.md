# fukui-digital-shien — デジタル支援事務局のお問い合わせチャット

県内企業のデジタル投資支援事業関連補助金執行支援業務 事務局（ふくいＤＸ加速化補助金・ふくいデジタル導入チャレンジ補助金）のサイトに
**1行貼るだけ** で動くお問い合わせチャットです。最初にどちらの補助金かを選んでもらい、その補助金の資料だけで答えます。

```html
<script src="https://urala-apps.github.io/fukui-digital-shien/w.js" data-id="digital" async></script>
```

しくみは [fukui-saigai-shien](https://github.com/urala-apps/fukui-saigai-shien)・[fukui-working-seibi](https://github.com/urala-apps/fukui-working-seibi) と同じです。

| ファイル | 中身 |
|---|---|
| `w.js` | 小窓の本体（Shadow DOM）。最初に補助金を選ぶ。AI につながらないときは知らせてから FAQ で答える |
| `bots/digital.json` | 設定（名前・色・あいさつ・問い合わせ先・置いてよいドメイン・月の上限・補助金 `topics`・最初の FAQ） |
| `bots/dx.*.txt`・`bots/challenge.*.txt` | 最初に置いた資料（公式の募集要領などをテキストにしたもの） |
| `kanri-*/` | 管理者ページ（ログインして資料・公式サイトの URL・Q&A を登録する） |
| `supabase/functions/digital-chat/` | AI で答える Edge Function（Claude Haiku 5.5） |
| `supabase/migrations/` | 表の変更 |
| `index.html` | 見本のページ（公開前の確認用） |

## 決まり

- 答えは公式の資料にはっきり書かれていることだけ。書かれていないことは「事務局にお問い合わせください」と案内する
- 事務局の内部向けの資料（審査のチェックリスト・確認手順書など）は使わない
- 質問と答えは保存しない（回数だけ数える）。小窓に個人情報を入れないよう注意を出す
- 鍵はページ・リポジトリに置かない（管理者ページの鍵はブラウザ用の公開してよいもの。登録はログインした管理者だけに、データベースの側で絞っている）

## 管理者ページ

管理者だけに伝える URL（このリポジトリの `kanri-` で始まるフォルダ。名前で当てられないようにしている）

補助金ごとに次を登録できます。登録するたびに新しい版として残り、前の版に戻せます。遅くとも2分で答えに使われます。

- 募集要項・交付要領・様式・その他の公式資料（PDF・Word・テキストを上げると、ブラウザの中で文章にする）
- 公式サイト①②（URL。チャットボットがページを読み、1時間ごとに読み直す）
- Q&A（質問と答え。「公開」の印を付けたものは AI につながらないときの「よくある質問」にも出る。印のないものは AI の答えにだけ使う）

管理者は Supabase の `chat_admins` 表にメールアドレスで登録し、Authentication でユーザーを作る（メールアドレスはリポジトリに書かない）。
災害支援・働く環境のボットと同じ Supabase（事務局チャットボット）・同じ管理者です。

## Supabase

- プロジェクト：事務局チャットボット（`cudnabiphusjfoieivsq`）。表 `chat_docs`・`chat_admins`・`chat_usage` は災害支援のボットと共通で、`bot` 列（`digital`）で分かれる
- `supabase/migrations/0001_chat_docs_kinds.sql` を当てる（`chat_docs` の種類の名前を「補助金.資料」の形でも入れられるようにする）
- `supabase/functions/digital-chat` を verify_jwt なしでデプロイする。`ANTHROPIC_API_KEY` は同じプロジェクトに入っているもの
- GitHub Pages：Settings → Pages → main ブランチの / (root)
