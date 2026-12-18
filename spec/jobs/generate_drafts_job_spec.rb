require "rails_helper"

RSpec.describe GenerateDraftsJob, type: :job do
  let(:idea) { create(:idea) }
  let(:generator) { instance_double(DraftGenerator, call: true) }

  before { allow(DraftGenerator).to receive(:new).and_return(generator) }

  it "生成に成功すると完了になる" do
    described_class.perform_now(idea)
    expect(idea.reload).to be_completed
  end

  it "AIでエラーが起きると失敗になる" do
    allow(generator).to receive(:call).and_raise(GeminiClient::Error, "429")
    described_class.perform_now(idea)
    expect(idea.reload).to be_failed
  end

  it "完了済みなら何もしない" do
    idea.completed!
    described_class.perform_now(idea)
    expect(generator).not_to have_received(:call)
  end
end
