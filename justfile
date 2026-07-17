target := "js"

default: fmt-check check test

fmt:
    moon fmt folddown.mbt folddown_test.mbt folddown_wbtest.mbt cmd/main

fmt-check:
    moon fmt --check folddown.mbt folddown_test.mbt folddown_wbtest.mbt cmd/main

check:
    moon check --target {{target}} --package-path .

test:
    moon test --target {{target}} --package mizchi/folddown

info:
    moon info

ci: fmt-check check test
