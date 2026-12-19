require "spec_helper"

RSpec.describe Deploypia::Resources::Storage do
  it "uploads with the key and returns id, url, size and type" do
    with_mock(201, ROW) do |c, m|
      f = c.storage.upload("abc", folder: "blog", name: "a.png")
      expect([f.id, f.size, f.type]).to eq([ID, 3, "image/png"])
      expect(f.url).to end_with("/storage/d/#{ID}")
      expect(m.requests[0][:line]).to eq("POST /storage/files HTTP/1.1")
      expect(m.requests[0][:headers]["authorization"]).to eq("Bearer spt_key")
      expect(m.requests[0][:body]).to include("blog")
    end
  end

  it "lists, moves, deletes and makes upload tokens" do
    with_mock(200, %({"items":[#{ROW}],"total":1,"limit":50,"offset":0})) do |c, m|
      expect(c.storage.list(folder: "blog")[:items][0].id).to eq(ID)
      expect(m.requests[0][:line]).to eq("GET /storage/files?folder=blog HTTP/1.1")
    end
    with_mock(200, ROW) do |c, m|
      c.storage.move(ID, "news")
      expect(m.requests[0][:body]).to eq(%({"folder":"news"}))
    end
    with_mock(204, "") { |c, m| c.storage.delete(ID); expect(m.requests[0][:line]).to start_with("DELETE") }
    with_mock(201, %({"token":"spu_x","folder":"a","max_bytes":null,"uses":1,"expires_at":"x"})) do |c, _|
      expect(c.storage.create_upload_token(folder: "a").token).to eq("spu_x")
    end
  end

  it "uploads with a token, not the key" do
    with_mock(201, ROW) do |c, m|
      c.storage.upload_with_token("spu_abc", "abc")
      expect(m.requests[0][:headers]["authorization"]).to eq("Bearer spu_abc")
      expect(m.requests[0][:line]).to include("/storage/signed-upload")
    end
  end
end
