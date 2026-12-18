---
title: "Starting This Blog"
date: 2026-12-18T00:00:00+09:00
draft: false
description: "Kicking off a tech blog about OpenTelemetry and OpAMP."
tags: ["blog", "opamp"]
translate: true
---

This blog is where I write about remotely managing observability agents with OpenTelemetry.
The main focus is **OpAMP (Open Agent Management Protocol)**.

Upcoming topics:

- OpAMP concepts and protocol structure
- Implementing a server and client with `opamp-go`
- Integrating with the OpenTelemetry Collector and Supervisor

```go
// Example: creating an OpAMP client
client := client.NewWebSocket(logger)
```
