require "./spec_helper"

describe LibGit::DiffOptions do
  it "keeps the object ID type separate from the abbreviation length" do
    repo = FixtureRepo.from_libgit2("attr")
    previous = Git::Commit.lookup(repo, "605812a").tree
    current = Git::Commit.lookup(repo, "370fe9ec22").tree
    options = Git::Diff.make_opts
    options.oid_type.should eq(0)
    options.id_abbrev = 12

    status = LibGit.diff_tree_to_tree(
      out diff, LibGit.tree_owner(previous), previous, current, pointerof(options)
    )

    begin
      status.should eq(0)
      LibGit.diff_num_deltas(diff).should eq(5)
    ensure
      LibGit.diff_free(diff) if status == 0
    end
  end
end
