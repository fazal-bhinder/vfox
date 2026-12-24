BR=choices
gofmt -l $(git diff --name-only HEAD~1 2>/dev/null | grep go$) cmd/commands internal/config internal/sdk internal/shared/util
go vet ./cmd/commands ./internal/config ./internal/sdk ./internal/shared/util ./internal/plugin/...
go test ./cmd/commands ./internal/config ./internal/sdk ./internal/shared/util ./internal/plugin/... 2>&1 | grep -vE "no test files" | tail -40
old() { echo "MUTATION $1 (must fail)"; shift; go test "$@" 2>&1 | grep -E "^ *--- FAIL|^ok|^FAIL" | head || true; git checkout -q .; }
case $BR in
choices) sed -i.bak '/"path.mode": /d' internal/config/setting.go; old no-path-mode ./internal/config; sed -i.bak 's/, LatestAvailableStrategy}/}/' internal/config/setting.go; old no-latest-available ./internal/config;;
bar) sed -i.bak 's/NewDownloadBar(os.Stderr,/NewDownloadBar(os.Stdout,/' internal/sdk/sdk.go; old stdout ./internal/sdk; sed -i.bak 's/os.Getenv(progressEnv) != "" ||//; /^const progressEnv/d' internal/shared/util/download_bar.go; old no-env ./internal/shared/util ./internal/sdk;;
link) sed -i.bak 's/_, err := b.resolveLinkTarget(version, target)/err := b.validateLinkTarget(version, target)/' internal/sdk/link.go; old validate-only ./cmd/commands -run TestLinkDetect; sed -i.bak 's/if s.HasVersion(candidate.Version)/if false/' cmd/commands/link.go; old no-hasversion ./cmd/commands -run TestLinkDetect;;
esac
