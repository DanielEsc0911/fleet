# Releasing

1. `scripts/bump-version.sh X.Y.Z`
2. Update `CHANGELOG.md`.
3. Commit, then `git tag vX.Y.Z && git push --tags`.

The release workflow (`.github/workflows/release.yml`) tests, packages and publishes `fleet-X.Y.Z.tar.gz`, `install.sh` and `SHA256SUMS` to the GitHub release. The landing page's `/install.sh` always follows `releases/latest`.

## npm

The `fleet-skill` package bundles the installer and that version's release files. npm versions cannot be replaced, so never publish by hand from a tree that differs from its tag. One-time setup:

1. Release a new version with the steps above, one that includes `scripts/npm-package.sh`. Do not publish 1.0.2: its tag does not have this package.
2. `npm login`
3. From a clean checkout of that new tag, run `scripts/npm-package.sh`.
4. `cd dist-npm && npm publish`
5. On npmjs.com, open the package settings and add a trusted publisher: GitHub Actions, user `DanielEsc0911`, repository `fleet`, workflow `release.yml`. Allow `npm publish`. npm drops the publisher if nothing is published through it within 2 days, so tag a release soon or add it again.
6. In the GitHub repository, set the Actions variable `NPM_PUBLISH` to `true`.

The first automatic publish is the next tag after the one you published by hand (the same version cannot be published twice). From then on, tags publish by themselves. No token is needed.
