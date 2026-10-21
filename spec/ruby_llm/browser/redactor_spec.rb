# frozen_string_literal: true

require "spec_helper"

RSpec.describe RubyLLM::Browser::Redactor do
  describe ".url" do
    it "removes userinfo and the fragment" do
      expect(described_class.url("https://user:pass@docs.example.com/a?b=1#frag"))
        .to eq("https://docs.example.com/a?b=1")
    end

    it "keeps ordinary query parameters exactly as encoded" do
      url = "https://docs.example.com/search?q=a%20b&tag=c+d&path=x%2Fy;page=2"

      expect(described_class.url(url)).to eq(url)
    end

    it "redacts secret-named query values with either separator" do
      url = "https://docs.example.com/p?q=1&api_key=sk-1;Access-Token=t-2&x=3"

      expect(described_class.url(url))
        .to eq("https://docs.example.com/p?q=1&api_key=%5BREDACTED%5D;Access-Token=%5BREDACTED%5D&x=3")
    end

    it "scrubs known secret literals anywhere in the URL" do
      expect(described_class.url("https://docs.example.com/sk-live-123456", secrets: [ "sk-live-123456" ]))
        .to eq("https://docs.example.com/[REDACTED]")
    end

    it "fails closed for an unparseable URL" do
      expect(described_class.url("https://docs.example.com/a b")).to eq("[REDACTED URL]")
    end
  end

  describe ".redact" do
    it "redacts values whose key names look secret" do
      input = {
        "api_key" => "sk-live-123",
        "authorization" => "Bearer abc",
        "Set-Cookie" => "session=1",
        "cdpUrl" => "ws://example/devtools/browser/x",
        "title" => "Welcome"
      }

      expect(described_class.redact(input)).to eq(
        "api_key" => "[REDACTED]",
        "authorization" => "[REDACTED]",
        "Set-Cookie" => "[REDACTED]",
        "cdpUrl" => "[REDACTED]",
        "title" => "Welcome"
      )
    end

    it "keeps ordinary keys such as session_id and product ids" do
      input = { "session_id" => "prod-1", "sku" => "ABC" }
      expect(described_class.redact(input)).to eq(input)
    end

    it "strips DevTools URLs found inside plain strings" do
      expect(described_class.redact("connect ws://127.0.0.1:9222/devtools/browser/abc now"))
        .to eq("connect [REDACTED] now")
    end

    it "removes known secret literals from strings" do
      secret = "sk-verysecret-value"
      expect(described_class.redact("key=#{secret}", secrets: [ secret ])).to eq("key=[REDACTED]")
    end

    it "bounds nesting depth" do
      deep = { "a" => { "b" => { "c" => { "d" => "leaf" } } } }
      redacted = described_class.redact(deep, max_depth: 2)
      expect(redacted["a"]["b"]["c"]).to eq("[REDACTED]")
    end
  end

  describe ".bound" do
    it "returns the value unchanged when it fits" do
      value, truncated = described_class.bound({ "a" => 1 }, max_bytes: 1024)
      expect(value).to eq("a" => 1)
      expect(truncated).to be(false)
    end

    it "returns a marked preview when the value is too large" do
      value, truncated = described_class.bound({ "text" => "x" * 500 }, max_bytes: 64)
      expect(truncated).to be(true)
      expect(value["truncated"]).to be(true)
      expect(value["preview"].bytesize).to be <= 64
    end
  end

  describe ".digest" do
    it "is stable regardless of key order" do
      expect(described_class.digest("a" => 1, "b" => 2)).to eq(described_class.digest("b" => 2, "a" => 1))
    end

    it "changes when content changes" do
      expect(described_class.digest("a" => 1)).not_to eq(described_class.digest("a" => 2))
    end
  end
end
