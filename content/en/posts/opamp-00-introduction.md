---
title: "OpAMP Part 0: How to Manage the OpenTelemetry Collector Remotely"
date: 2026-12-18T21:40:21+09:00
draft: false
description: ""
tags: []
translate: true
---

When operating the OpenTelemetry Collector across multiple servers, you need to know which configuration each instance is using. After changing a configuration, you also need to identify where the update failed to apply.

**OpAMP** (Open Agent Management Protocol) is an open protocol for managing multiple types of telemetry collection agents from one server. Logs, metrics, and traces collected by the [Collector](https://opentelemetry.io/docs/collector/management/) are sent through **OTLP**, while the Collector's status and configuration are managed through **OpAMP**.

```mermaid
sequenceDiagram
    accTitle: Example of remote configuration with OpAMP
    participant A as Agent
    participant S as OpAMP Server
    A->>S: Report version and status
    S->>A: Propose new configuration
    A->>S: Report application result and current configuration
```

The configuration proposed by the server can differ from the one that is actually in use by the agent. Therefore, the agent can report both the **application result** and the **current configuration**.

## What You Can Do with OpAMP

Basic status reporting is mandatory. Features such as remote configuration and package management are optional, so servers and agents communicate [which capabilities they support](https://github.com/open-telemetry/opamp-spec/blob/main/specification.md#interoperability-of-partial-implementations).

- **Status reporting and heartbeats** — The agent reports its version, runtime environment, and operational health. Periodic heartbeats provide an indication that the agent continues to respond through the WebSocket connection.
- **Remote configuration** — The server proposes a new configuration, and the agent can report the application result.
- **Package management** — The server proposes a package (binary) to install, and the agent reports the installation status.
- **Restart** — The server can request that the agent restart.
- **Connection settings and credential management** — Connection addresses and credentials can be changed, and client TLS certificates can be replaced or revoked.
- **Agent self-telemetry** — OpAMP can specify where to send the agent's CPU and memory usage. Data is sent through OTLP.

## Applying Configuration to the Collector

### Using the OpAMP Supervisor with VMs and Bare Metal

The [OpAMP Supervisor](https://github.com/open-telemetry/opentelemetry-collector-contrib/tree/main/cmd/opampsupervisor) runs the Collector as a separate process on the same host. It receives a new configuration from the server, updates the configuration file, and restarts the Collector when necessary.

```mermaid
flowchart TB
    accTitle: The Supervisor manages the Collector process on the same host
    S["OpAMP Server"]
    subgraph host["VM or bare metal"]
        P["OpAMP Supervisor"]
        C["Collector Process"]
        P -->|Run and restart using the configuration file| C
        C -.->|Report status through the OpAMP extension| P
    end
    S -->|New configuration| P
    P -.->|Status report| S
```

### Using the OpAMP Bridge with Kubernetes

The [OpAMP Bridge](https://github.com/open-telemetry/opentelemetry-operator/blob/main/docs/api/opampbridges.md), used with the OpenTelemetry Operator, applies the configuration received from the server to an `OpenTelemetryCollector` resource. The OpenTelemetry Operator detects this change and updates the Collector workloads.

```mermaid
flowchart TB
    accTitle: The Operator applies resource changes made by the Bridge to Collector workloads
    S["OpAMP Server"]
    subgraph cluster["Kubernetes cluster"]
        B["OpAMP Bridge"]
        R["OpenTelemetryCollector resource"]
        O["OpenTelemetry Operator"]
        C["Collector workloads"]
        B -->|Configuration change| R
        R -.->|Detect change| O
        O -->|Deploy and update| C
    end
    S -->|New configuration| B
```

## Specification and SDK

The [OpAMP specification](https://github.com/open-telemetry/opamp-spec/blob/main/specification.md) defines when servers and agents exchange which messages. The [`.proto` files](https://github.com/open-telemetry/opamp-spec/tree/main/proto) define the structure and fields of messages such as `AgentToServer` and `ServerToAgent`.

The [SDK](https://github.com/open-telemetry/opamp-spec#libraries) provides code for exchanging messages according to the specification. `opamp-go` for Go supports both clients and servers, while Java and Python provide client libraries.

In the next part, we will connect one agent to a local OpAMP server and examine what information is included in the first status report.
