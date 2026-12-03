IMAGE ?= coding-sandbox-go:local
CONTAINER_NAME ?= go-sandbox
PORT ?= 8888

.PHONY: build test run stop clean

build:
	docker build -t $(IMAGE) .

test: build
	docker run --rm $(IMAGE) sh -c '\
		set -eu; \
		go version; \
		go env GOROOT GOPATH; \
		test -d /workspace; \
		test -w /workspace; \
		test -w "$$GOPATH"; \
		cd /workspace; \
		printf "package main\nimport \"fmt\"\nfunc main() { fmt.Println(\"sandbox-ok\") }\n" > main.go; \
		go run main.go | grep -qx "sandbox-ok"; \
		rm -f main.go \
	'

run:
	docker run -d --rm --name $(CONTAINER_NAME) -p $(PORT):8888 $(IMAGE)

stop:
	docker stop $(CONTAINER_NAME)

clean:
	docker rmi -f $(IMAGE)
