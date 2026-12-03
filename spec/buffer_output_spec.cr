require "./spec_helper"

describe Git::Patch do
  describe "#to_s" do
    it "returns independent copies of the patch text" do
      patch = Git::Patch.from_strings("old\n", "new\n")
      first = patch.to_s
      first.should contain("-old\n+new\n")

      3.times do
        patch.to_s.should eq(first)
      end

      first.should contain("-old\n+new\n")
    end

    it "returns an empty string for an unchanged patch" do
      patch = Git::Patch.from_strings("same\n", "same\n")

      patch.to_s.should eq("")
    end
  end
end

describe Git::Commit do
  describe ".create_to_s" do
    it "returns independent copies of the serialized commit, including UTF-8 text" do
      repo = FixtureRepo.empty(true)
      tree = repo.lookup_tree(Git::TreeBuilder.new(repo).write)
      time = Time.utc(2020, 1, 2)
      person = Git::Signature.new("Writer", "writer@example.com", time)
      message = "Commit message \u{4E2D}\u{6587} \u{1F44D}\n"
      data = Git::CommitData.new(message, [] of Git::Commit, tree, person, person)
      signature = "Writer <writer@example.com> #{time.to_unix} +0000"
      expected = "tree #{tree.oid}\nauthor #{signature}\ncommitter #{signature}\n\n#{message}"
      first = Git::Commit.create_to_s(repo, data)

      first.should eq(expected)
      3.times do
        Git::Commit.create_to_s(repo, data).should eq(expected)
      end
      first.should eq(expected)
    end
  end
end
