test -z "$(gofmt -l internal cmd)" || { gofmt -d internal cmd; exit 1; }
if [ $SHARD = 1 ]; then sed -i '/"path.mode": *{PathMode/d' internal/config/setting.go; echo MUTANT; go test ./internal/config 2>&1 | grep -E "^--- FAIL|^ok|^FAIL" ; exit 0; fi
go vet ./internal/config ./cmd/commands; go test ./... 2>&1 | grep -v "no test files" | tail -40
