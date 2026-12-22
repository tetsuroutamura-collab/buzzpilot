# SNS（X・LINE・Facebookなど）でURLがシェアされたときに表示されるカード（OGP）の設定
module OgpHelper
  SITE_NAME = "BuzzPilot".freeze
  DEFAULT_DESCRIPTION = "テーマを1つ入れるだけで、X・Instagram・TikTokそれぞれの「伸びやすい型」に沿った投稿案をAIがまとめて作ります。副業クリエイターの発信アシスタント。".freeze

  def ogp_tags
    title = content_for(:title).presence || SITE_NAME
    description = content_for(:description).presence || DEFAULT_DESCRIPTION
    image = "#{request.base_url}/ogp.png"

    safe_join([
      tag.meta(name: "description", content: description),
      tag.meta(property: "og:site_name", content: SITE_NAME),
      tag.meta(property: "og:type", content: current_page?(root_path) ? "website" : "article"),
      tag.meta(property: "og:title", content: title),
      tag.meta(property: "og:description", content: description),
      tag.meta(property: "og:url", content: request.original_url),
      tag.meta(property: "og:image", content: image),
      tag.meta(property: "og:locale", content: "ja_JP"),
      tag.meta(name: "twitter:card", content: "summary_large_image"),
      tag.meta(name: "twitter:image", content: image)
    ], "\n")
  end
end
