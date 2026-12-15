# gha-github-release-assets

A composite GitHub Action that uploads assets to an **already existing** GitHub
release. If the release does not exist, the action fails.

Scripts run with [Nushell](https://www.nushell.sh/), installed by the action
through [hustcer/setup-nu](https://github.com/hustcer/setup-nu), and use the
[`gh` CLI](https://cli.github.com/) (preinstalled on GitHub-hosted runners).

## Usage

```yaml
permissions:
  contents: write

steps:
  - uses: actions/checkout@v4

  - uses: goodenoughforproduction/gha-github-release-assets@v1
    with:
      release-name: v1.2.3
      override: false
      assets: |
        dist/app.zip
        dist/checksums.txt
```

## Inputs

| Name           | Required | Default | Description                                                                                  |
| -------------- | -------- | ------- | -------------------------------------------------------------------------------------------- |
| `release-name` | yes      |         | Tag of the existing release. `gh release upload` takes the tag, so pass the release tag.     |
| `assets`       | yes      |         | Newline-separated list of file paths to upload. Blank lines are ignored.                     |
| `override`     | no       | `false` | When `true`, replace assets that already exist on the release (`gh release upload --clobber`). |

## Behavior

1. Fails if `release-name` or `assets` is empty.
2. Fails if any listed file does not exist.
3. Runs `gh release upload <release-name> <files...>`, adding `--clobber` only
   when `override` is `true`. The step fails if the upload fails, for example
   because the release does not exist or an asset with the same name is already
   attached and `override` is `false`.

## Requirements

- The workflow or job needs `contents: write`.
- The release must already exist. Create it first, for example with
  [gha-github-release](https://github.com/goodenoughforproduction/gha-github-release).

## Testing

`.github/workflows/testing.yaml` runs on pull requests (opened, synchronize,
reopened) and manual dispatch. It creates release `999.999.999`, creates
`foo.txt`, uploads it with this action, checks that it is attached to the
release, and deletes the release and tag at the end.

## Releasing

Run the `Release` workflow (`.github/workflows/release.yaml`) manually and pass
a version such as `v1.2.3`. It creates that release with notes from git-cliff
and recreates the floating `v1` release so `@v1` points at the latest code.

## Layout

- `action.yml`: the composite action.
- `scripts/upload.nu`: validates inputs and uploads the assets.
- `cliff.toml`: minimal git-cliff config used by the test workflow.
