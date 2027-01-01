# A service

Run the program with no screen. It answers requests, one on each line.

```sh
ferro build --plugger plugger.daemon.lock hello.ferro -o hello && ./hello
```

## Requests

| Request | Answer |
|---|---|
| `GET /health` | Whether it is running |
| `GET /capabilities` | What the shell can do |
| `GET /tck` | The result of the contract test |
| `GET /render` | The page as HTML |
| `QUIT` | Stops the service |

```text
GET /health
HTTP/1.0 200 application/json
{"schema_version":1,"ok":true,"status":"healthy","backend":"ferro-daemon-service","target":"service-daemon"}
```

An unknown path gets a 404.

## It doesn’t open a port

The service reads requests from standard input and writes answers to standard output. To put it on a network, place a program in front of it that does.

## Start it with the system

`templates/daemon-service` has files for launchd on a Mac, systemd on Linux and the Windows service manager. We did not install them for these pages.
