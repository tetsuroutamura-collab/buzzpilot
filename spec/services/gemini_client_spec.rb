require "rails_helper"

RSpec.describe GeminiClient do
  let(:client) { described_class.new(api_key: "test-key", model: "test-model") }
  let(:url) { "https://generativelanguage.googleapis.com/v1beta/models/test-model:generateContent" }

  def gemini_response(text)
    { candidates: [ { content: { parts: [ { text: text } ] } } ] }.to_json
  end

  it "APIキーがなければエラーになる" do
    expect { described_class.new(api_key: "") }.to raise_error(GeminiClient::Error)
  end

  it "返事のJSONをHashにして返す" do
    stub_request(:post, url).to_return(status: 200, body: gemini_response('{"x":{"body":"hello"}}'))
    expect(client.generate_json("prompt")).to eq("x" => { "body" => "hello" })
  end

  it "APIキーをヘッダーで送る" do
    stub = stub_request(:post, url).with(headers: { "x-goog-api-key" => "test-key" })
                                   .to_return(status: 200, body: gemini_response("{}"))
    client.generate_json("prompt")
    expect(stub).to have_been_requested
  end

  it "APIがエラーを返したらGeminiClient::Errorになる" do
    stub_request(:post, url).to_return(status: 429, body: "{}")
    expect { client.generate_json("prompt") }.to raise_error(GeminiClient::Error, /429/)
  end

  it "返事がJSONでなければGeminiClient::Errorになる" do
    stub_request(:post, url).to_return(status: 200, body: gemini_response("JSONではない文章"))
    expect { client.generate_json("prompt") }.to raise_error(GeminiClient::Error)
  end

  it "タイムアウトしたらGeminiClient::Errorになる" do
    stub_request(:post, url).to_timeout
    expect { client.generate_json("prompt") }.to raise_error(GeminiClient::Error)
  end
end
