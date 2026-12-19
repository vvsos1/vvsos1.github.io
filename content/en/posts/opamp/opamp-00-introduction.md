---
title: "OpAMP: How to Manage the OpenTelemetry Collector Remotely"
date: 2026-12-18T21:40:21+09:00
draft: false
description: ""
categories: ["OpAMP"]
tags: ["OpAMP", "OpenTelemetry Collector"]
translate: true
---

When operating OpenTelemetry Collector across multiple servers, you need to know which configuration each instance is using. After changing a configuration, you also need to identify where it failed to take effect.

**OpAMP** (Open Agent Management Protocol) is an open protocol for managing multiple types of telemetry collection agents from a central server. The logs, metrics, and traces collected by the [Collector](https://opentelemetry.io/docs/collector/management/) are sent over **OTLP**, while the Collector's status and configuration are managed through **OpAMP**.

```mermaid
sequenceDiagram
    accTitle: Example of OpAMP remote configuration
    participant A as Agent
    participant S as OpAMP Server
    A->>S: Report version and status
    S->>A: Propose new configuration
    A->>S: Report application result and current configuration
```

The configuration proposed by the server may differ from the configuration that the agent is actually using. That is why the agent can report both the **application result** and the **current configuration**.

## What You Can Do with OpAMP

Basic status reporting is required. Features such as remote configuration and package management are optional, so the server and agent indicate [which capabilities they support](https://github.com/open-telemetry/opamp-spec/blob/main/specification.md#interoperability-of-partial-implementations).

- **Status reporting and heartbeats** — The agent reports its version, runtime environment, and operational health. Periodic heartbeats help indicate whether the agent remains responsive over a WebSocket connection.
- **Remote configuration** — When the server proposes a new configuration, the agent can report whether it was applied successfully.
- **Package management** — The server proposes a package (binary) to install, and the agent reports the installation status.
- **Restart** — The server can request that the agent restart.
- **Connection settings and credential management** — Connection addresses or credentials can be changed, and client TLS certificates can be replaced or revoked.
- **Agent self-telemetry** — OpAMP can specify where to send the agent's CPU and memory usage data. The data is sent over OTLP.

## Applying Configuration to the Collector

### Using the OpAMP Supervisor with VMs and Bare Metal

The [OpAMP Supervisor](https://github.com/open-telemetry/opentelemetry-collector-contrib/tree/main/cmd/opampsupervisor) runs the Collector as a separate process on the same host. After receiving a new configuration from the server, it updates the configuration file and restarts the Collector when necessary.

```mermaid
flowchart TB
    accTitle: Supervisor managing a Collector process on the same host
    S["OpAMP Server"]
    subgraph host["VM or bare metal"]
        P["OpAMP Supervisor"]
        C["Collector process"]
        P -->|Run or restart with configuration file| C
        C -.->|Report status through OpAMP extension| P
    end
    S -->|New configuration| P
    P -.->|Status report| S
```

### Using the OpAMP Bridge with Kubernetes

Used together with the OpenTelemetry Operator, the [OpAMP Bridge](https://github.com/open-telemetry/opentelemetry-operator/blob/main/docs/api/opampbridges.md) applies configuration received from the server to an `OpenTelemetryCollector` resource. The OpenTelemetry Operator detects this change and updates the Collector workload.

```mermaid
flowchart TB
    accTitle: Operator applying resource changes made by the Bridge to the Collector workload
    S["OpAMP Server"]
    subgraph cluster["Kubernetes cluster"]
        B["OpAMP Bridge"]
        R["OpenTelemetryCollector resource"]
        O["OpenTelemetry Operator"]
        C["Collector workload"]
        B -->|Configuration change| R
        R -.->|Detect change| O
        O -->|Deploy or update| C
    end
    S -->|New configuration| B
```

## Specification and SDK

The [OpAMP specification](https://github.com/open-telemetry/opamp-spec/blob/main/specification.md) defines when and what messages the server and agent exchange. The [`.proto` files](https://github.com/open-telemetry/opamp-spec/tree/main/proto) define the structure and fields of messages such as `AgentToServer` and `ServerToAgent`.

The [SDK](https://github.com/open-telemetry/opamp-spec#libraries) provides code for exchanging messages according to the specification. `opamp-go` for Go supports both clients and servers, while Java and Python have client libraries.
