BINARY  := tachtop
VERSION ?= $(shell git describe --tags --always --dirty 2>/dev/null || echo 0.1.0)
PREFIX  ?= /usr/local
BINDIR  ?= $(PREFIX)/bin
DATADIR ?= $(PREFIX)/share

GO      ?= go
LDFLAGS := -s -w -X main.version=$(VERSION)

GREEN  := \033[32m
YELLOW := \033[33m
RED    := \033[31m
BOLD   := \033[1m
RESET  := \033[0m

.PHONY: all build run test vet fmt install install-desktop uninstall clean

all: build

build:
	@CGO_ENABLED=0 $(GO) build -trimpath -ldflags "$(LDFLAGS)" -o $(BINARY) ./cmd/tachtop
	@if [ -f $(BINARY) ]; then \
		printf "$(GREEN)Success!$(RESET) $(BOLD)Your executable is in the root directory. Run 'make install' to install tachtop, or run 'make install-desktop' to install as a desktop application.$(RESET)\n"; \
	else \
		printf "$(RED)Failed to build executable! Please report to maintainers or dig deeper.$(RESET)\n"; \
		exit 1; \
	fi

run: build
	./$(BINARY)

test:
	$(GO) test ./...

vet:
	$(GO) vet ./...

fmt:
	@gofmt -w ./cmd ./internal

install: build
	@install -d $(DESTDIR)$(BINDIR)
	@install -m 0755 $(BINARY) $(DESTDIR)$(BINDIR)/$(BINARY)
	@if [ -f $(DESTDIR)$(BINDIR)/$(BINARY) ]; then \
		printf "$(GREEN)Success!$(RESET) $(BOLD)Run 'tachtop' to launch.$(RESET)\n"; \
	else \
		printf "$(RED)Failed to install tachtop! Please report to maintainer or dig deeper.$(RESET)\n"; \
		exit 1; \
	fi

install-desktop:
	@install -d $(DESTDIR)$(DATADIR)/applications
	@install -m 0644 internal/config/tachtop.desktop $(DESTDIR)$(DATADIR)/applications/tachtop.desktop
	@if [ -f $(DESTDIR)$(DATADIR)/applications/tachtop.desktop ]; then \
		printf "$(GREEN)Success!$(RESET) $(BOLD)Installed to desktop.$(RESET)\n"; \
	else \
		printf "$(RED)Failed to install tachtop to desktop! Please report to maintainer or dig deeper.$(RESET)\n"; \
		exit 1; \
	fi

uninstall:
	@rm -f $(DESTDIR)$(BINDIR)/$(BINARY)
	@rm -f $(DESTDIR)$(DATADIR)/applications/tachtop.desktop
	@if [ -e $(DESTDIR)$(BINDIR)/$(BINARY) ] || [ -e $(DESTDIR)$(DATADIR)/applications/tachtop.desktop ]; then \
		printf "$(RED)Failed to uninstall tachtop! Please report to maintainer or dig deeper.$(RESET)\n"; \
		exit 1; \
	else \
		printf "$(GREEN)Successfully uninstalled tachtop!$(RESET)\n"; \
	fi

clean:
	@rm -f $(BINARY)
	@if [ -f $(BINARY) ]; then \
		printf "$(RED)Failed to clean executable. Please report to maintainers or dig deeper.$(RESET)\n"; \
		exit 1; \
	else \
		printf "$(GREEN)Successfully cleaned executable!$(RESET)\n"; \
	fi
	