-- 管理者ページから入れ替える資料の表（chat_docs）を、資料の種類が多いボットでも使えるようにする
--   chat_docs・chat_admins・chat_is_admin() は urala-apps/fukui-saigai-shien の 0004_chat_docs.sql で作ったもの（同じ Supabase：事務局チャットボット）
--   これまでは種類を koubo・sharyo・yoshiki・toriatsukai・faq に限っていた。
--   補助金が2つ以上あるボットは「<補助金>.<資料>」（例：dx.koubo、challenge.toriatsukai）の名前で入れるので、決まった形の名前なら入れられるようにする
--   新しい表は作らない（権限・RLS は 0004 のまま：サイトの鍵では触れない。管理者がログインしたときだけ読む・足す。ボットは service_role で読む）
alter table public.chat_docs drop constraint if exists chat_docs_kind_check;
alter table public.chat_docs add constraint chat_docs_kind_check
  check (kind ~ '^[a-z0-9_]{1,24}(\.[a-z0-9_]{1,24})?$');
