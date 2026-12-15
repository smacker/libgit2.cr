require "./spec_helper"

private def patch_lines(patch : Git::Patch) : Array(Tuple(Char, String))
  lines = [] of Tuple(Char, String)

  patch.hunks do |hunk|
    hunk.lines do |line|
      if line.context? || line.addition? || line.deletion?
        lines << {line.origin.chr, line.content}
      end
    end
  end

  lines
end

private def patch_from_temporary_strings : Git::Patch
  Git::Patch.from_strings(
    String.new("old content\n".to_slice),
    String.new("new content\n".to_slice)
  )
end

describe Git::Patch do
  describe ".from_strings" do
    it "returns context, deleted, and added lines without a repository" do
      patch = Git::Patch.from_strings("keep\nold\nend\n", "keep\nnew\nend\n")

      patch_lines(patch).should eq([
        {' ', "keep\n"},
        {'-', "old\n"},
        {'+', "new\n"},
        {' ', "end\n"},
      ])
    end

    {
      {"UTF-8 text", "\u{4E2D}\u{6587} \u{2764}\u{FE0F}\n", "\u{4E2D}\u{6587} \u{1F44D}\n"},
      {"text without a final newline", "old", "new"},
      {"an empty source", "", "new\n"},
      {"an empty target", "old\n", ""},
    }.each do |description, previous, current|
      it "compares #{description}" do
        lines = patch_lines(Git::Patch.from_strings(previous, current))

        lines.select { |origin, _| origin != '+' }.map(&.[1]).join.should eq(previous)
        lines.select { |origin, _| origin != '-' }.map(&.[1]).join.should eq(current)
      end
    end

    {"", "same\n"}.each do |content|
      it "returns no hunks for identical #{content.empty? ? "empty" : "nonempty"} strings" do
        patch = Git::Patch.from_strings(content, content)
        hunks = 0
        patch.hunks { hunks += 1 }

        hunks.should eq(0)
      end
    end

    it "keeps temporary input strings alive while the patch is used" do
      patch = patch_from_temporary_strings
      GC.collect

      patch_lines(patch).should eq([{'-', "old content\n"}, {'+', "new content\n"}])
    end
  end
end
