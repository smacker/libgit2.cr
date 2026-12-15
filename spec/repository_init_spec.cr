require "./spec_helper"

describe Git::Repository do
  describe ".init_at" do
    {false, true}.each do |bare|
      it "raises when the target is a file (bare: #{bare})" do
        File.tempfile("libgit2-init") do |file|
          file.puts "keep this file"
          file.flush

          expect_raises(Git::Error) do
            Git::Repository.init_at(file.path, bare)
          end

          File.read(file.path).should eq("keep this file\n")
        end
      ensure
        LibGit.err_clear
      end
    end

    it "creates a usable non-bare repository" do
      repo = FixtureRepo.empty

      repo.bare?.should be_false
      File.directory?(File.join(repo.path, ".git")).should be_true
      Git::Repository.open(repo.path).bare?.should be_false
    end

    it "creates a usable bare repository" do
      repo = FixtureRepo.empty(true)

      repo.bare?.should be_true
      File.directory?(File.join(repo.path, ".git")).should be_false
      Git::Repository.open(repo.path).bare?.should be_true
    end
  end
end
