# frozen_string_literal: true

require "cmd/source"
require "cmd/shared_examples/args_parse"

RSpec.describe Homebrew::Cmd::Source do
  it_behaves_like "parseable arguments"

  it "opens the Homebrew repo when no formula is specified", :integration_test do
    expect { brew "source", "HOMEBREW_BROWSER" => "echo" }
      .to output(%r{https://github\.com/Homebrew/brew}).to_stdout
      .and not_to_output.to_stderr
      .and be_a_success
  end

  it "opens the repository for a given Formula with a GitHub head URL", :integration_test do
    setup_test_formula "testball", <<~RUBY
      head "https://github.com/Homebrew/testball.git"
    RUBY

    expect { brew "source", "testball", "HOMEBREW_BROWSER" => "echo" }
      .to output(%r{https://github\.com/Homebrew/testball}).to_stdout
      .and not_to_output.to_stderr
      .and be_a_success
  end

  it "opens the repository for a given Formula with a GitHub stable URL", :integration_test do
    formula_content = <<~RUBY
      url "https://github.com/Homebrew/testball/archive/refs/tags/v0.1.tar.gz"
      sha256 "#{TEST_SHA256}"
    RUBY

    (CoreTap.instance.path/"Formula").mkpath
    (CoreTap.instance.path/"Formula/testball_github.rb").write <<~RUBY
      class TestballGithub < Formula
        desc "Test formula with GitHub URL"
        homepage "https://example.com"
        #{formula_content}
      end
    RUBY
    CoreTap.instance.clear_cache

    expect { brew "source", "testball_github", "HOMEBREW_BROWSER" => "echo" }
      .to output(%r{https://github\.com/Homebrew/testball}).to_stdout
      .and not_to_output.to_stderr
      .and be_a_success
  end

  it "warns when repository URL cannot be determined", :integration_test do
    formula_content = <<~RUBY
      url "https://example.com/testball-1.0.tar.gz"
      sha256 "#{TEST_SHA256}"
    RUBY

    (CoreTap.instance.path/"Formula").mkpath
    (CoreTap.instance.path/"Formula/testball_nourl.rb").write <<~RUBY
      class TestballNourl < Formula
        desc "Test formula without repo URL"
        homepage "https://example.com"
        #{formula_content}
      end
    RUBY
    CoreTap.instance.clear_cache

    expect { brew "source", "testball_nourl", "HOMEBREW_BROWSER" => "echo" }
      .to not_to_output.to_stdout
      .and output(/Could not determine repository URL/).to_stderr
      .and be_a_success
  end

  it "opens the repository for a GitLab URL with nested groups", :integration_test do
    formula_content = <<~RUBY
      url "https://gitlab.com/group/subgroup/project/-/archive/v1.0/project-v1.0.tar.gz"
      sha256 "#{TEST_SHA256}"
    RUBY

    (CoreTap.instance.path/"Formula").mkpath
    (CoreTap.instance.path/"Formula/testball_gitlab.rb").write <<~RUBY
      class TestballGitlab < Formula
        desc "Test formula with GitLab URL"
        homepage "https://example.com"
        #{formula_content}
      end
    RUBY
    CoreTap.instance.clear_cache

    expect { brew "source", "testball_gitlab", "HOMEBREW_BROWSER" => "echo" }
      .to output(%r{https://gitlab\.com/group/subgroup/project}).to_stdout
      .and not_to_output.to_stderr
      .and be_a_success
  end

  it "opens the repository for a Bitbucket URL", :integration_test do
    formula_content = <<~RUBY
      url "https://bitbucket.org/user/repo/get/v1.0.tar.gz"
      sha256 "#{TEST_SHA256}"
    RUBY

    (CoreTap.instance.path/"Formula").mkpath
    (CoreTap.instance.path/"Formula/testball_bitbucket.rb").write <<~RUBY
      class TestballBitbucket < Formula
        desc "Test formula with Bitbucket URL"
        homepage "https://example.com"
        #{formula_content}
      end
    RUBY
    CoreTap.instance.clear_cache

    expect { brew "source", "testball_bitbucket", "HOMEBREW_BROWSER" => "echo" }
      .to output(%r{https://bitbucket\.org/user/repo}).to_stdout
      .and not_to_output.to_stderr
      .and be_a_success
  end

  it "opens the repository for a Codeberg URL", :integration_test do
    formula_content = <<~RUBY
      url "https://codeberg.org/user/repo/archive/v1.0.tar.gz"
      sha256 "#{TEST_SHA256}"
    RUBY

    (CoreTap.instance.path/"Formula").mkpath
    (CoreTap.instance.path/"Formula/testball_codeberg.rb").write <<~RUBY
      class TestballCodeberg < Formula
        desc "Test formula with Codeberg URL"
        homepage "https://example.com"
        #{formula_content}
      end
    RUBY
    CoreTap.instance.clear_cache

    expect { brew "source", "testball_codeberg", "HOMEBREW_BROWSER" => "echo" }
      .to output(%r{https://codeberg\.org/user/repo}).to_stdout
      .and not_to_output.to_stderr
      .and be_a_success
  end

  it "opens the repository for a SourceHut URL", :integration_test do
    formula_content = <<~RUBY
      url "https://git.sr.ht/~user/repo/archive/v1.0.tar.gz"
      sha256 "#{TEST_SHA256}"
    RUBY

    (CoreTap.instance.path/"Formula").mkpath
    (CoreTap.instance.path/"Formula/testball_sourcehut.rb").write <<~RUBY
      class TestballSourcehut < Formula
        desc "Test formula with SourceHut URL"
        homepage "https://example.com"
        #{formula_content}
      end
    RUBY
    CoreTap.instance.clear_cache

    expect { brew "source", "testball_sourcehut", "HOMEBREW_BROWSER" => "echo" }
      .to output(%r{https://sr\.ht/~user/repo}).to_stdout
      .and not_to_output.to_stderr
      .and be_a_success
  end

  it "falls back to homepage when head and stable URLs don't contain repo info", :integration_test do
    formula_content = <<~RUBY
      url "https://example.com/testball-1.0.tar.gz"
      sha256 "#{TEST_SHA256}"
    RUBY

    (CoreTap.instance.path/"Formula").mkpath
    (CoreTap.instance.path/"Formula/testball_homepage.rb").write <<~RUBY
      class TestballHomepage < Formula
        desc "Test formula with repo in homepage"
        homepage "https://github.com/Homebrew/testball"
        #{formula_content}
      end
    RUBY
    CoreTap.instance.clear_cache

    expect { brew "source", "testball_homepage", "HOMEBREW_BROWSER" => "echo" }
      .to output(%r{https://github\.com/Homebrew/testball}).to_stdout
      .and not_to_output.to_stderr
      .and be_a_success
  end
end
