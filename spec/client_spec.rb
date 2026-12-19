require "spec_helper"

RSpec.describe Deploypia::Client do
  it "builds picture links without a request" do
    expect(Deploypia.url(ID)).to eq("https://www.deploypia.com/api/v1/storage/d/#{ID}")
    expect(Deploypia.url(ID, w: 400, h: 300, fit: "cover", format: "webp", base_url: "https://x.test/api/v1/"))
      .to eq("https://x.test/api/v1/storage/d/#{ID}?w=400&h=300&fit=cover&format=webp")
  end

  it "raises DeploypiaApiError with status and body" do
    with_mock(402, %({"error":"Save a card to start using Storage"})) do |c, _|
      expect { c.storage.upload("x") }.to raise_error(Deploypia::DeploypiaApiError) { |e|
        expect(e.status).to eq(402)
        expect(e.body).to include("card")
      }
    end
  end

  it "runs a live smoke test when DEPLOYPIA_TEST_KEY is set" do
    skip "DEPLOYPIA_TEST_KEY not set" unless ENV["DEPLOYPIA_TEST_KEY"]
    expect(Deploypia.create_client(api_key: ENV["DEPLOYPIA_TEST_KEY"]).storage.list(limit: 1)[:items]).to be_a(Array)
  end
end
