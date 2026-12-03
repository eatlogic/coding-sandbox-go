# coding-sandbox-go

Isolated container sandbox and HTTP API server for running Go 1.26 coding agents safely, built on [`kubernetes-sigs/agent-sandbox`](https://github.com/kubernetes-sigs/agent-sandbox).

## Quick Start

```bash
# Pull from GHCR (or build locally with: docker build -t coding-sandbox-go .)
docker pull ghcr.io/eatlogic/coding-sandbox-go:latest

# Start the sandbox server on port 8888
docker run -d --rm --name go-sandbox -p 8888:8888 ghcr.io/eatlogic/coding-sandbox-go:latest

# Check health
curl http://localhost:8888/
```

## Usage: Checkout, Build, and Test

Send shell commands to `POST /execute` (`command` and optional `timeout_seconds`):

### 1. Checkout code

```bash
curl -s -X POST http://localhost:8888/execute \
  -H "Content-Type: application/json" \
  -d '{
    "command": "cd /workspace && git clone https://github.com/golang/example.git repo && cd repo && git checkout master"
  }'
```

### 2. Build (`go build`)

```bash
curl -s -X POST http://localhost:8888/execute \
  -H "Content-Type: application/json" \
  -d '{
    "command": "cd /workspace/repo/hello && go build -v ./..."
  }'
```

### 3. Test (`go test`)

```bash
curl -s -X POST http://localhost:8888/execute \
  -H "Content-Type: application/json" \
  -d '{
    "command": "cd /workspace/repo/hello && go test -v ./...",
    "timeout_seconds": 120
  }'
```

**Response format:**

```json
{
  "stdout": "=== RUN   Test...\n--- PASS: Test... (0.00s)\nPASS\n",
  "stderr": "",
  "exit_code": 0,
  "timed_out": false
}
```

## API Endpoints

| Endpoint | Description |
| :--- | :--- |
| `GET /` | Health check |
| `POST /execute` | Run a shell command (`{"command": "...", "timeout_seconds": 60}`) |
| `POST /upload` | Upload a file (`multipart/form-data`, `file=@...`) |
| `GET /download/{path}` | Download a file from the sandbox |
| `GET /list/{path}` | List directory entries |
| `GET /exists/{path}` | Check if a file or directory exists |

## Release

Push a `v*` tag to trigger verification, publish to `ghcr.io/eatlogic/coding-sandbox-go`, and create a GitHub Release:

```bash
git tag v0.1.0 && git push origin v0.1.0
```
