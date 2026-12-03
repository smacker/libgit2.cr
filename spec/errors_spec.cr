require "./spec_helper"

describe "libgit2 errors" do
  it "returns a pointer to the native error with its class and message" do
    status = LibGit.oid_fromstr(out oid, "not-a-sha")
    status.should be < 0

    error = LibGit.err_last
    error.null?.should be_false
    error.value.klass.should eq(Git::ErrorClass::INVALID.value)
    String.new(error.value.message).should contain("unable to parse OID")
  ensure
    LibGit.err_clear
  end

  it "raises the existing error from an instance method" do
    error = expect_raises(Git::Error) do
      Git::Oid.new("not-a-sha")
    end

    error.message.should eq("Error: git error")
  ensure
    LibGit.err_clear
  end

  it "preserves the custom message from a class method" do
    path = File.tempname("libgit2-missing")
    error = expect_raises(Git::Error) do
      Git::Repository.open(path)
    end

    error.message.not_nil!.should contain("Couldn't open repository at #{path}")
  ensure
    LibGit.err_clear
  end
end
