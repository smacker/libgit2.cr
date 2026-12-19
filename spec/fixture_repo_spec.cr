require "./spec_helper"

describe FixtureRepo do
  it "opens a non-bare git directory inside an owned temporary parent" do
    repo = FixtureRepo.from_rugged("testrepo.git")

    repo.bare?.should be_false
    repo.workdir.should eq(File.dirname(repo.path) + "/")
    File.info(repo.workdir).owner_id.should eq(File.info(repo.path).owner_id)
  end

  it "preserves bare fixtures" do
    repo = FixtureRepo.from_libgit2("testrepo.git")

    repo.bare?.should be_true
  end

  it "preserves fixtures with a work tree" do
    repo = FixtureRepo.from_libgit2("testrepo")

    repo.bare?.should be_false
    repo.workdir.should eq(repo.path + "/")
  end
end
