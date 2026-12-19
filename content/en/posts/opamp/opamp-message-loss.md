---
title: "OpAMP Message Loss"
date: 2026-12-19T10:10:38+09:00
draft: true
description: "How OpAMP handles message loss from agents"
tags: ["OpAMP"]
translate: true
---
This post explains how an OpAMP server should handle message loss from agents.

### Message Types
OpAMP has two types of messages:
- [AgentToServer](https://opentelemetry.io/docs/specs/opamp/#agenttoserver-message): A message sent by an agent to the server
- [ServerToAgent](https://opentelemetry.io/docs/specs/opamp/#servertoagent-message): A message sent by the server to an agent

Of these, OpAMP only addresses the loss of AgentToServer messages.

### Agent Status Compression
The reason loss detection is provided only for AgentToServer messages is a feature called **Agent Status Compression**.

By default, an agent sends a message when its state changes[^1], and includes only the changed parts (protobuf fields), not its entire state[^2]. This is called [Agent Status Compression](https://opentelemetry.io/docs/specs/opamp/#agent-status-compression).

**Because of this compression mechanism, if even one agent message is lost, the state the server knows for that agent becomes incorrect.**

### Mechanism for Detecting Loss

Agent messages include a `sequence_num` field so that the server can detect message loss.


### Server Implementation Example

#### Considerations
After sending a full state request, the server needs to ignore agent messages other than a "full state response" until the agent sends that response. This accounts for the possibility that the "full state request" message was lost.

In other words, the server needs a way to identify a "full state response".

Rather than adding a new flag to agent messages to indicate that a message is a "full state response", the OpAMP project considers using the following approach:
> If a field corresponding to a capability declared by the agent is non-null, treat the message as a full state response.

Expressed as opamp-go example code, this looks like this:
```go
    // https://github.com/open-telemetry/opamp-go/blob/v0.26.0/internal/examples/server/data/agent.go
	effectiveConfigOmitted := newStatus.EffectiveConfig == nil &&
		agent.hasCapability(protobufs.AgentCapabilities_AgentCapabilities_ReportsEffectiveConfig)
	packageStatusesOmitted := newStatus.PackageStatuses == nil &&
		agent.hasCapability(protobufs.AgentCapabilities_AgentCapabilities_ReportsPackageStatuses)
	remoteConfigStatusOmitted := newStatus.RemoteConfigStatus == nil &&
		agent.hasCapability(protobufs.AgentCapabilities_AgentCapabilities_ReportsRemoteConfig)
	healthOmitted := newStatus.Health == nil &&
		agent.hasCapability(protobufs.AgentCapabilities_AgentCapabilities_ReportsHealth)
	
	statusIsCompressed := effectiveConfigOmitted || packageStatusesOmitted || remoteConfigStatusOmitted || healthOmitted

	if statusIsCompressed && lostPreviousUpdate {
		response.Flags |= uint64(protobufs.ServerToAgentFlags_ServerToAgentFlags_ReportFullState)
	}
```


### References
#### [AgentToServer Protobuf](https://opentelemetry.io/docs/specs/opamp/#agenttoserver-message)
```protobuf
message AgentToServer { // opamp-spec@v0.21.0
    bytes instance_uid = 1;
    uint64 sequence_num = 2;
    AgentDescription agent_description = 3;
    uint64 capabilities = 4;
    ComponentHealth health = 5;
    EffectiveConfig effective_config = 6;
    RemoteConfigStatus remote_config_status = 7;
    PackageStatuses package_statuses = 8;
    AgentDisconnect agent_disconnect = 9;
    uint64 flags = 10;
    ConnectionSettingsRequest connection_settings_request = 11; // Status: [Development]
    CustomCapabilities custom_capabilities = 12; // Status: [Development]
    CustomMessage custom_message = 13; // Status: [Development]
    AvailableComponents available_components = 14; // Status: [Development]
    ConnectionSettingsStatus connection_settings_status = 15; // Status: [Development]
    CommandStatus command_status = 16; // Status: [Development]
}
```

[^1]: There are exceptions, such as heartbeats.
[^2]: Special-purpose fields such as `instance_uid`, `sequence_num`, and `capabilities` are included in every message.
