require "net/http"

# Gemini API（Google）にプロンプトを送り、JSONの返事を受け取るクラス
# 使い方: GeminiClient.new.generate_json(prompt) #=> Hash
class GeminiClient
  class Error < StandardError; end

  ENDPOINT = "https://generativelanguage.googleapis.com/v1beta/models/%<model>s:generateContent".freeze
  # モデル名は環境変数で切り替えられる。既定は常に最新のFlashを指す別名
  DEFAULT_MODEL = "gemini-flash-latest".freeze
  TIMEOUT_SECONDS = 60

  def initialize(api_key: ENV["GEMINI_API_KEY"], model: ENV.fetch("GEMINI_MODEL", DEFAULT_MODEL))
    raise Error, "GEMINI_API_KEY が設定されていません" if api_key.blank?

    @api_key = api_key
    @model = model
  end

  def generate_json(prompt)
    response = post(request_body(prompt))
    raise Error, "Gemini APIがエラーを返しました（#{response.code}）" unless response.is_a?(Net::HTTPSuccess)

    JSON.parse(extract_text(JSON.parse(response.body)))
  rescue JSON::ParserError
    raise Error, "Gemini APIの返事をJSONとして読めませんでした"
  rescue Net::OpenTimeout, Net::ReadTimeout, SocketError, Errno::ECONNREFUSED
    raise Error, "Gemini APIに接続できませんでした"
  end

  private

  def request_body(prompt)
    {
      contents: [ { role: "user", parts: [ { text: prompt } ] } ],
      # 返事をJSONだけにしてもらう（前置きの文章が混ざらないように）
      generationConfig: { responseMimeType: "application/json" }
    }
  end

  def post(body)
    uri = URI(format(ENDPOINT, model: @model))
    request = Net::HTTP::Post.new(uri)
    request["Content-Type"] = "application/json"
    # キーはURLではなくヘッダーで送る（ログにURLが残っても漏れないように）
    request["x-goog-api-key"] = @api_key
    request.body = body.to_json

    Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 10, read_timeout: TIMEOUT_SECONDS) do |http|
      http.request(request)
    end
  end

  def extract_text(json)
    text = json.dig("candidates", 0, "content", "parts", 0, "text")
    raise Error, "Gemini APIの返事に本文がありませんでした" if text.blank?

    text
  end
end
