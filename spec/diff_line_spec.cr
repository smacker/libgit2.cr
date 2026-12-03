require "./spec_helper"

private class DiffLineForSpec < Git::DiffLine
  def initialize(value : LibGit::DiffLine*)
    super(value)
  end
end

describe Git::DiffLine do
  describe "#content" do
    {
      {"a line followed by another line", "first\n", "second\n"},
      {"UTF-8 text", "\u{4E2D}\u{6587} \u{1F44D}\n", "next line\n"},
      {"zero-length content", "", "remaining content"},
      {"an embedded null byte", "first\0second", "remaining content"},
    }.each do |description, expected, trailing|
      it "reads exactly content_len bytes for #{description}" do
        buffer = expected + trailing
        line = LibGit::DiffLine.new
        line.content = buffer.to_unsafe
        line.content_len = LibC::SizeT.new(expected.bytesize)

        DiffLineForSpec.new(pointerof(line)).content.should eq(expected)
      end
    end
  end
end
