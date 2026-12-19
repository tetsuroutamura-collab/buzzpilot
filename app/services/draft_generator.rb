# テーマ（Idea）と発信プロフィールから、SNSごとの投稿案（Draft）を作るクラス
# 使い方: DraftGenerator.new(idea).call
class DraftGenerator
  # SNSごとに「伸びやすい型」をAIに伝える
  PLATFORM_RULES = {
    "x" => <<~TEXT,
      - hook: 1行目で手が止まる一文（30文字以内）
      - body: 投稿本文。hookのあとに続く文章で、全体で140文字以内
      - caption: 空文字
      - hashtags: 1〜2個
    TEXT
    "instagram" => <<~TEXT,
      - hook: リールの冒頭3秒で見せる言葉（画面に出すテロップ）
      - body: 15〜30秒のリールの構成。「0-3秒：〜」のように時間ごとに、話す内容とテロップ案を書く
      - caption: 投稿のキャプション（300文字以内、最後に保存を促す一言）
      - hashtags: 5〜8個
    TEXT
    "tiktok" => <<~TEXT
      - hook: 冒頭3秒で話すセリフ
      - body: 30〜60秒の動画の台本。話す順に、短い行で
      - caption: 動画のキャプション（100文字以内）
      - hashtags: 3〜5個
    TEXT
  }.freeze

  def initialize(idea, client: GeminiClient.new)
    @idea = idea
    @client = client
  end

  def call
    result = @client.generate_json(prompt)
    Idea.transaction do
      @idea.drafts.destroy_all
      @idea.platforms.each do |platform|
        data = result[platform]
        raise GeminiClient::Error, "#{platform} の投稿案が返ってきませんでした" unless data.is_a?(Hash)

        @idea.drafts.create!(
          platform: platform,
          hook: data["hook"],
          body: data["body"],
          caption: data["caption"],
          hashtags: format_hashtags(data["hashtags"])
        )
      end
    end
  end

  # テストや確認のために外から見られるようにしておく
  def prompt
    <<~PROMPT
      あなたはSNS運用のプロです。次のテーマから、指定されたSNSそれぞれに合った投稿案を日本語で作ってください。

      # 発信者のプロフィール
      #{profile_text}

      # テーマ
      #{@idea.title}

      # 補足メモ
      #{@idea.memo.presence || "なし"}

      # SNSごとのルール
      #{@idea.platforms.map { |platform| "## #{platform}\n#{PLATFORM_RULES.fetch(platform)}" }.join("\n")}

      # 出力形式
      次の形のJSONだけを返してください。キーは #{@idea.platforms.join(", ")} です。
      {"#{@idea.platforms.first}": {"hook": "...", "body": "...", "caption": "...", "hashtags": ["#...", "#..."]}}
    PROMPT
  end

  private

  # AIに送るのはジャンル・ターゲット・口調だけ（氏名やメールアドレスは送らない）
  def profile_text
    profile = @idea.user.profile
    return "未設定（一般的な発信者として作ってください）" if profile.nil?

    <<~TEXT.strip
      - ジャンル：#{profile.genre_label}
      - ターゲット：#{profile.target}
      - 口調：#{profile.tone_label}
    TEXT
  end

  def format_hashtags(hashtags)
    Array(hashtags).map { |tag| tag.to_s.strip }.compact_blank
                   .map { |tag| tag.start_with?("#") ? tag : "##{tag}" }.join(" ")
  end
end
