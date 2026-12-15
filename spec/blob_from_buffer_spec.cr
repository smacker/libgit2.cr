require "digest/sha1"
require "./spec_helper"

describe Git::Blob do
  describe ".from_buffer" do
    {
      {"ASCII text", "a new blob content"},
      {"Chinese text", "\u{4E2D}A"},
      {"emoji", "\u{1F44D}"},
      {"mixed text", "hello \u{4E2D}\u{6587} \u{1F44D}\n"},
      {"embedded null bytes", "a\0\u{4E2D}\u{6587}\0b"},
      {"empty content", ""},
    }.each do |description, data|
      it "writes every byte of #{description}" do
        repo = FixtureRepo.empty(true)
        oid = Git::Blob.from_buffer(repo, data)
        blob = Git::Blob.lookup(repo, oid)

        blob.size.should eq(data.bytesize)
        blob.content.should eq(data)
        oid.to_s.should eq(Digest::SHA1.hexdigest("blob #{data.bytesize}\0#{data}"))
      end
    end
  end
end
