# Releasing

1. `scripts/bump-version.sh X.Y.Z`
2. Update `CHANGELOG.md`.
3. Commit, then `git tag vX.Y.Z && git push --tags`.

The release workflow (`.github/workflows/release.yml`) tests, packages and publishes `fleet-X.Y.Z.tar.gz`, `install.sh` and `SHA256SUMS` to the GitHub release. The landing page's `/install.sh` always follows `releases/latest`.
