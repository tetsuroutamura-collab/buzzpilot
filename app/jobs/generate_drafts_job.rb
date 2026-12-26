# 投稿案の生成はAIの返事を待つので数秒〜数十秒かかる。
# 画面を待たせないよう、バックグラウンド（Solid Queue）で動かす
class GenerateDraftsJob < ApplicationJob
  queue_as :default

  # 同じテーマの生成が同時に2つ走らないように、生成中なら何もしない
  def perform(idea)
    return if idea.completed?

    idea.generating!
    DraftGenerator.new(idea).call
    idea.completed!
  rescue GeminiClient::Error, ActiveRecord::RecordInvalid => e
    Rails.logger.error("[GenerateDraftsJob] idea_id=#{idea.id} #{e.class}: #{e.message}")
    # 失敗はユーザーには「作り直す」で対応してもらうが、原因を調べられるようSentryにも送る
    Sentry.capture_exception(e, extra: { idea_id: idea.id })
    idea.failed!
  end
end
