require "./spec_helper"

describe Git::OdbObject do
  describe "#data" do
    {
      {"ASCII text", "plain text\n"},
      {"a leading null byte", "\0head"},
      {"an embedded null byte", "a\0b"},
      {"a trailing null byte", "tail\0"},
      {"non-UTF-8 bytes", String.new(Bytes[0_u8, 255_u8, 128_u8, 254_u8, 0_u8])},
      {"UTF-8 text and null bytes", "\u{4E2D}\0\u{6587}\u{1F44D}"},
      {"empty content", ""},
    }.each do |description, data|
      it "reads all bytes of #{description}" do
        repo = FixtureRepo.empty(true)
        oid = Git::Blob.from_buffer(repo, data)
        raw = Git::Blob.lookup(repo, oid).read_raw

        raw.size.should eq(data.bytesize)
        raw.data.bytesize.should eq(raw.size)
        raw.data.should eq(data)
        raw.oid.to_s.should eq(oid.to_s)
      end
    end

    it "reads complete binary tree entries" do
      repo = FixtureRepo.empty(true)
      blob_id = Git::Blob.from_buffer(repo, "file content\n")
      builder = Git::TreeBuilder.new(repo)
      builder.insert("file.txt", blob_id, Git::Filemode::FilemodeBlob)
      raw = repo.lookup_tree(builder.write).read_raw
      expected = "100644 file.txt\0".to_slice.to_a + blob_id.to_s.hexbytes.to_a

      raw.size.should eq(expected.size)
      raw.data.to_slice.to_a.should eq(expected)
    end
  end
end
