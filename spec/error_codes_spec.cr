require "./spec_helper"

describe LibGit::ErrorCode do
  it "recognizes newer libgit2 error codes" do
    {
      -32 => "Retry",
      -33 => "Mismatch",
      -34 => "IndexDirty",
      -35 => "ApplyFail",
      -36 => "Owner",
      -37 => "Timeout",
      -38 => "Unchanged",
      -39 => "NotSupported",
      -40 => "ReadOnly",
    }.each do |code, name|
      LibGit::ErrorCode.from_value(code).to_s.should eq(name)
      Git::Error.new(code, 0, "test error").message.should eq("#{name}: test error")
    end
  end
end
