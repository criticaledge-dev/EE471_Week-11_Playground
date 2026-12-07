module.exports = {
  branches: ["main"],
  tagFormat: "v${version}",
  plugins: [
    ["@semantic-release/commit-analyzer", { preset: "conventionalcommits" }],
    ["@semantic-release/release-notes-generator", { preset: "conventionalcommits" }],
    "@semantic-release/changelog",
    ["@semantic-release/exec", {
      prepareCmd: "python publish/bump_version.py ${nextRelease.version}",
    }],
    ["@semantic-release/git", {
      assets: ["CHANGELOG.md", "VERSION"],
      message: "chore(release): ${nextRelease.version} [skip ci]",
    }],
  ],
};
