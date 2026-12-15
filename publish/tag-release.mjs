import { execFileSync } from "node:child_process";
import { analyzeCommits } from "@semantic-release/commit-analyzer";
import semver from "semver";
import config from "../release.config.js";

function git(args, env = process.env) {
  return execFileSync("git", args, { encoding: "utf8", env, stdio: ["ignore", "pipe", "inherit"] }).trim();
}

const [branch] = config.branches;
const remoteHead = `refs/remotes/origin/${branch}`;
const head = git(["rev-parse", "HEAD"]);
if (head !== git(["rev-parse", remoteHead])) {
  throw new Error(`HEAD must match origin/${branch}.`);
}

const dryRun = process.argv.includes("--dry-run");
const stableTag = /^v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$/;
const previous = git(["tag", "--merged", head, "--list", "v*"])
  .split("\n")
  .filter((tag) => stableTag.test(tag) && semver.valid(tag))
  .sort(semver.rcompare)[0];

if (!previous) {
  throw new Error("Expected an existing vX.Y.Z release tag in main history.");
}

const history = git(["log", "--format=%H%x00%B%x00", `${previous}..${head}`]);
const entries = history.split("\0");
const commits = [];
for (let i = 0; i + 1 < entries.length; i += 2) {
  commits.push({ hash: entries[i].trim(), message: entries[i + 1].trim() });
}

const [, analyzerOptions] = config.plugins[0];
const type = await analyzeCommits(analyzerOptions, {
  cwd: process.cwd(),
  commits,
  logger: console,
});
if (type) {
  const version = semver.inc(previous, type);
  const tag = config.tagFormat.replace("${version}", version);
  console.log(`Next release: ${tag} at ${head}`);
  if (!dryRun) {
    const server = process.env.GITHUB_SERVER_URL;
    const repository = process.env.GITHUB_REPOSITORY;
    const token = process.env.GH_TOKEN;
    const expectedRemote = `${server}/${repository}`;
    if (
      process.env.GITHUB_EVENT_NAME !== "push" ||
      process.env.GITHUB_REF !== `refs/heads/${branch}` ||
      !server?.startsWith("https://") ||
      !repository ||
      !token ||
      ![expectedRemote, `${expectedRemote}.git`].includes(git(["remote", "get-url", "--push", "origin"]))
    ) {
      throw new Error("Publishing requires the trusted main push workflow and its configured GitHub remote.");
    }
    const auth = Buffer.from(`x-access-token:${token}`).toString("base64");
    git(["tag", tag, head]);
    const ref = `refs/tags/${tag}`;
    git(["push", "origin", `${ref}:${ref}`], {
      ...process.env,
      GIT_CONFIG_COUNT: "1",
      GIT_CONFIG_KEY_0: `http.${server}/.extraheader`,
      GIT_CONFIG_VALUE_0: `AUTHORIZATION: basic ${auth}`,
    });
  }
} else {
  console.log("No release required.");
}
