#!/usr/bin/env nu

# Upload assets to an existing GitHub release using the gh CLI.
# Reads RELEASE_NAME, INPUT_OVERRIDE and INPUT_ASSETS from the environment.
def main [] {
    let release_name = ($env.RELEASE_NAME? | default "" | str trim)
    if $release_name == "" {
        print "::error::The 'release-name' input is required."
        exit 1
    }
    let override = (($env.INPUT_OVERRIDE? | default "false" | str trim) =~ "(?i)^true$")
    let assets = ($env.INPUT_ASSETS? | default "" | lines | each { str trim } | where { $in != "" })

    if ($assets | is-empty) {
        print $"::error::The 'assets' input is empty."
        exit 1
    }

    let missing = ($assets | where { not ($in | path exists) })
    if ($missing | is-not-empty) {
        print $"::error::Asset files not found: ($missing | str join ', ')"
        exit 1
    }

#    # Resolve the release by tag first, then by name.
#    let list = (^gh release list --limit 1000 --json tagName,name | complete)
#    if $list.exit_code != 0 {
#        print $"::error::Could not list releases: ($list.stderr | str trim)"
#        exit 1
#    }
#    let matches = ($list.stdout | from json | where { $in.tagName == $release_name or $in.name == $release_name })
#    if ($matches | is-empty) {
#        print $"::error::Release '($release_name)' does not exist. Create it first."
#        exit 1
#    }
#    let tag = ($matches | first | get tagName)

    let flags = if $override { ["--clobber"] } else { [] }
    print $"Uploading ($assets | length) asset\(s\) to release '($release_name)' \(tag: ($tag)\) \(override: ($override)\)"

    let result = (^gh release upload $release_name ...$assets ...$flags | complete)
    if $result.exit_code != 0 {
        print $"::error::Upload failed: ($result.stderr | str trim)"
        exit $result.exit_code
    }
    print "Upload complete."
}
