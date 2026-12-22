# Releasing

1. `scripts/bump-version.sh X.Y.Z`
2. Update `CHANGELOG.md`.
3. Commit, then `git tag vX.Y.Z && git push --tags`.

The release workflow (`.github/workflows/release.yml`) tests, packages and publishes `fleet-X.Y.Z.tar.gz`, `install.sh` and `SHA256SUMS` to the GitHub release. The landing page's `/install.sh` always follows `releases/latest`.

## npm

The `fleet-skill` package bundles the installer and that version's release files. After the GitHub release, the `npm` job in the same workflow publishes it through npm trusted publishing, so no token is stored. It runs only while the Actions variable `NPM_PUBLISH` is `true`.

If the job fails, fix the cause and re-run it from the Actions page. npm versions cannot be replaced, so never publish by hand from a tree that differs from its tag.

The trusted publisher is set once, from a terminal, by an owner of the npm package (needs npm 11.15 or later and asks for 2FA):

```sh
npm trust github fleet-skill --file release.yml --repo DanielEsc0911/fleet --allow-publish
```

npm drops a new publisher if nothing is published through it within 2 days, so release soon after adding it. `npm trust list fleet-skill` shows whether it is set.
