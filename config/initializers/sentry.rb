# 本番環境で起きたエラーを Sentry（エラー監視サービス）に送る設定。
# 接続先（DSN）は環境変数 SENTRY_DSN から読む。設定されていなければ何も送らない
# （開発環境・テスト環境では SENTRY_DSN を設定しないので送られない）。
Sentry.init do |config|
  config.dsn = ENV["SENTRY_DSN"]
  config.enabled_environments = %w[production]
  config.breadcrumbs_logger = [ :active_support_logger, :http_logger ]

  # ユーザーのIPアドレスやCookieなどの個人情報は送らない
  config.send_default_pii = false

  # 処理速度の計測は、無料枠を使いすぎないよう1割だけにする
  config.traces_sample_rate = 0.1
end
