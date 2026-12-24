# Game tracking tools

Shared tools and scripts for the game tracker repositories. Game updates run in GitHub Actions through the [reusable workflow](/.github/workflows/gametracking.yml), on Linux or Windows runners.

## How it works

Each game has its own repository, such as [GameTracking-Dota2](https://github.com/SteamTracking/GameTracking-Dota2) or [GameTracking-CS2](https://github.com/SteamTracking/GameTracking-CS2), with:

- `.github/workflows/update.yml`, which calls the reusable workflow
- `files.json`, which maps depot ids to the files to download from them
- `update.sh`, which processes the downloaded files

On a game update, the reusable workflow:

1. Checks out this repository and the game repository.
2. Downloads the pre-built tools.
3. Downloads the files in `files.json` with [SteamFileDownloader](https://github.com/SteamTracking/SteamFileDownloader). For VPK entries (`<path>_dir.vpk:<entry>`), it downloads only the chunks that hold them.
4. Runs `update.sh`, which commits and pushes the result.
5. Starts a sync of [Protobufs](https://github.com/SteamTracking/Protobufs), if the workflow runs on the default branch.
6. Pushes schemas to SchemaExplorer and notifies Source2Wiki, if the game enables them and the commit is new.
7. Diffs the code of changed DLLs against the previous build, and summarizes the commit, if commit summaries are enabled and the commit is new.

## Workflow inputs

- `appid`: the Steam app to track. Required.
- `branch`: the Steam branch, `public` by default.
- `run-on-windows`: run on a Windows runner instead of Linux.
- `save-manifest`: save the depot manifests in `manifests/`, on by default.
- `reset-gametracking`: delete every folder of the game repository except `.git`, `.github` and `node_modules` before downloading.
- `dumpsource2-schema-json`: the folder name for DumpSource2 schemas in [SchemaExplorer](https://github.com/ValveResourceFormat/SchemaExplorer). Empty skips the push.
- `dispatch-source2wiki`: notify [Source2Wiki](https://github.com/Source2Wiki/Source2Wiki) of the update.

## Secrets

Game repositories pass their secrets with `secrets: inherit`.

- `STEAM_USERNAME` and `STEAM_PASSWORD`: the Steam login. Required.
- `STEAMTRACKING_APP_CLIENT_ID` and `STEAMTRACKING_APP_PRIVATE_KEY`: the GitHub App that pushes to SchemaExplorer and starts the Protobufs sync.
- `DISPATCH_TOKEN_SOURCE2WIKI`: the token that notifies Source2Wiki.

## Adding a game

1. Create a `GameTracking-<Game>` repository with `update.yml`, `files.json` and `update.sh`, copied from a game like it.
2. Add the app to the SteamUpdateDispatcher config.
3. If the game has protobufs, add its repository to `update.sh` in Protobufs.

## Tools

[`tools/build.sh`](/tools/build.sh) builds the tools from the submodules, and needs .NET, Go and CMake. Every push to this repository builds the tools and uploads them to GitHub Releases, where game repositories download them.

Submodules do not update themselves. To pick up changes to a submodule tool, run this and push the result:

```sh
git submodule update --remote
```

## Scripts

- [`common.sh`](/common.sh): functions for dumping protobufs, processing VPKs, fixing encodings and creating commits.
- [`tools/diff_code.sh`](/tools/diff_code.sh): downloads the previous build of the changed DLLs and writes a code diff report for each, with DumpStrings.
- [`.github/actions/commit-summary`](/.github/actions/commit-summary): posts a summary of each new game commit as a commit comment. It runs only when the `CLAUDE_CODE_OAUTH_TOKEN` or `ANTHROPIC_FEDERATION_RULE_ID` secret is set.

## Re-running an update

Run a game repository's update workflow by [workflow dispatch](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/manually-run-a-workflow), for example after fixing a tool. The reusable workflow does not run in this repository.
