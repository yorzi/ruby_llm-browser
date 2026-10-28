# frozen_string_literal: true

require "spec_helper"

RSpec.describe RubyLLM::Browser::Session do
  subject(:session) { described_class.new(id: "sess-1", url: "https://docs.example.com/", started_at: now) }

  let(:now) { Time.utc(2026, 10, 17, 12, 0, 0) }

  it "exposes only id, url and start time" do
    expect(session.id).to eq("sess-1")
    expect(session.url).to eq("https://docs.example.com/")
    expect(session.started_at).to eq(now)
  end

  it "has no reader for a DevTools cdp_url" do
    expect(session).not_to respond_to(:cdp_url)
  end

  it "returns an updated copy when the URL changes" do
    moved = session.with_url("https://docs.example.com/other")
    expect(moved.url).to eq("https://docs.example.com/other")
    expect(session.url).to eq("https://docs.example.com/")
    expect(moved).to be_frozen
  end

  it "serializes times as ISO 8601 UTC" do
    expect(session.to_h).to eq(id: "sess-1", url: "https://docs.example.com/",
                               started_at: "2026-10-17T12:00:00Z")
  end

  it "rejects an empty id" do
    expect { described_class.new(id: "") }
      .to raise_error(RubyLLM::Browser::InvalidInput, /session id/)
  end

  it "copies caller-owned identity, URL and start time" do
    id = +"original-session"
    url = +"https://docs.example.com/original"
    time = Time.new(2026, 10, 28, 12, 0, 0, "+08:00")
    captured = described_class.new(id: id, url: url, started_at: time)
    id.replace("another-session")
    url.replace("https://blocked.example/")
    time.localtime("-05:00")

    expect(captured.id).to eq("original-session")
    expect(captured.url).to eq("https://docs.example.com/original")
    expect(captured.started_at.utc_offset).to eq(8 * 3600)
    expect([ id, url, time ]).not_to include(be_frozen)
  end

  it "refuses mutation through a retained session handle" do
    expect { session.id.replace("different-session") }.to raise_error(FrozenError)
    expect { session.url.replace("https://blocked.example/") }.to raise_error(FrozenError)
    expect { session.started_at.localtime("+08:00") }.to raise_error(FrozenError)
  end

  it "serializes a frozen local start time without changing its timezone" do
    time = Time.new(2026, 10, 28, 12, 0, 0, "+08:00").freeze
    captured = described_class.new(id: "session", started_at: time)

    expect(captured.to_h[:started_at]).to eq("2026-10-28T04:00:00Z")
    expect(captured.started_at.utc_offset).to eq(8 * 3600)
    expect(time.utc_offset).to eq(8 * 3600)
  end
end
