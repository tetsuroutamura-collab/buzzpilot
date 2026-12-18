require "webmock/rspec"

# テスト中は外部への通信を禁止する（本物のGemini APIを呼ばない）
WebMock.disable_net_connect!(allow_localhost: true)
