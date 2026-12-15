require "./spec_helper"

private class InvalidOptionsDiff < Git::Diff
  def self.make_opts
    opts = super
    opts.version = 0_u32
    opts
  end
end

describe Git::Diff do
  describe ".tree_to_tree" do
    {false, true}.each do |empty_target|
      it "raises when libgit2 rejects the options (empty target: #{empty_target})" do
        repo = FixtureRepo.empty
        tree = repo.lookup_tree(Git::TreeBuilder.new(repo).write)

        expect_raises(Git::Error) do
          if empty_target
            InvalidOptionsDiff.tree_to_tree(tree, nil)
          else
            InvalidOptionsDiff.tree_to_tree(tree, tree)
          end
        end

        String.new(LibGit.err_last.value.message).should contain("version")
      ensure
        LibGit.err_clear
      end
    end
  end
end
