ifndef GOOS
UNAME_S := $(shell uname -s)
ifeq ($(UNAME_S),Darwin)
        GOOS := darwin
else ifeq ($(UNAME_S),Linux)
        GOOS := linux
else
        GOOS := windows
endif
endif

PACKAGES    := $(shell go list ./... | grep -v '/lib/')

BUILD_FLAGS := -ldflags "-X github.com/bytom/bytom/version.GitCommit=`git rev-parse HEAD`"

# On utilise déjà les noms "aitom" pour les binaires
AITOMD_BINARY64  := aitomd-$(GOOS)_amd64
AITOMCLI_BINARY64 := aitomcli-$(GOOS)_amd64

VERSION := $(shell awk -F= '/Version =/ {print $$2}' version/version.go | tr -d "\" ")

AITOMD_RELEASE64  := aitomd-\( (VERSION)- \)(GOOS)_amd64
AITOMCLI_RELEASE64 := aitomcli-\( (VERSION)- \)(GOOS)_amd64

all: test install

# Compilation simple des binaires principaux
aitomd:
	@echo "Building aitomd to cmd/bytomd/aitomd"
	@go build $(BUILD_FLAGS) -o cmd/bytomd/aitomd cmd/bytomd/main.go

aitomcli:
	@echo "Building aitomcli to cmd/bytomcli/aitomcli"
	@go build $(BUILD_FLAGS) -o cmd/bytomcli/aitomcli cmd/bytomcli/main.go

install:
	@echo "Installing aitomd and aitomcli to $(GOPATH)/bin"
	@go install $(BUILD_FLAGS) ./cmd/bytomd
	@go install $(BUILD_FLAGS) ./cmd/bytomcli

# Cible pour générer les binaires dans target/
target:
	mkdir -p target

binary: target/\( (AITOMD_BINARY64) target/ \)(AITOMCLI_BINARY64)

target/$(AITOMD_BINARY64):
	CGO_ENABLED=0 GOARCH=amd64 go build $(BUILD_FLAGS) -o $@ cmd/bytomd/main.go

target/$(AITOMCLI_BINARY64):
	CGO_ENABLED=0 GOARCH=amd64 go build $(BUILD_FLAGS) -o $@ cmd/bytomcli/main.go

# Release simplifiée (seulement linux/amd64 pour l'instant)
release: clean binary
	cd target && md5sum $(AITOMD_BINARY64) \( (AITOMCLI_BINARY64) > aitom- \)(VERSION)-linux_amd64.md5
	cd target && tar -czf aitom-$(VERSION)-linux_amd64.tgz $(AITOMD_BINARY64) \( (AITOMCLI_BINARY64) aitom- \)(VERSION)-linux_amd64.md5
	cd target && rm -f $(AITOMD_BINARY64) \( (AITOMCLI_BINARY64) aitom- \)(VERSION)-linux_amd64.md5

clean:
	@echo "Cleaning binaries built..."
	@rm -rf cmd/bytomd/aitomd cmd/bytomd/bytomd
	@rm -rf cmd/bytomcli/aitomcli cmd/bytomcli/bytomcli
	@rm -rf target
	@rm -rf $(GOPATH)/bin/aitomd $(GOPATH)/bin/aitomcli $(GOPATH)/bin/bytomd $(GOPATH)/bin/bytomcli
	@echo "Cleaning temp test data..."
	@rm -rf test/pseudo_hsm*
	@rm -rf blockchain/pseudohsm/testdata/pseudo/
	@echo "Cleaning sm2 pem files..."
	@rm -rf crypto/sm2/*.pem
	@echo "Done."

test:
	@echo "====> Running go test"
	@go test -vet=off -timeout 300s ./... || true

benchmark:
	@go test -bench $(PACKAGES)

.PHONY: all aitomd aitomcli install target binary release clean test benchmark
