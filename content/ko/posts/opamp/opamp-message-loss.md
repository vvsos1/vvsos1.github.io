---
title: "OpAMP Message Loss"
date: 2026-12-19T10:10:38+09:00
draft: true
description: "OpAMP가 에이전트의 메세지 유실을 다루는 방법"
tags: ["OpAMP"]
translate: true
---
OpAMP 서버 입장에서 에이전트의 메세지 유실을 어떻게 다뤄야 할지 소개합니다

### 메세지 종류
OpAMP 에는 두 종류의 메세지가 있습니다
- [AgentToServer](https://opentelemetry.io/docs/specs/opamp/#agenttoserver-message): 에이전트가 서버에거 보내는 메세지
- [ServerToAgent](https://opentelemetry.io/docs/specs/opamp/#servertoagent-message): 서버가 에이전트에게 보내는 메세지

OpAMP 에서는 이 중 AgentToServer 메세지의 유실에 대해서만 다루고 있습니다.

### 에이전트 상태 압축
AgentToServer 에만 유실 감지 메커니즘이 있는 이유는, **에이전트 상태 압축** 이라는 기능 때문입니다.

에이전트가 메세지를 보내는건 기본적으로 상태가 변경된 경우이며[^1], 모든 상태가 아니라 변경된 부분(protobuf 필드)만을 메시지에 실어서 보냅니다[^2]. 이를 [Agent Status Compression](https://opentelemetry.io/docs/specs/opamp/#agent-status-compression) 이라고 합니다.

**압축 매커니즘으로 인해, 에이전트의 메세지가 하나라도 누락/유실 될 경우, 서버가 알고있는 에이전트의 상태가 잘못되게 됩니다.**

### 유실 감지를 위한 수단

에이전트 메세지에는 서버가 유실을 감지할 수 있도록 sequence_num 필드를 제공합니다


### 서버 구현 예시

#### 유의사항
서버는 full state 요청을 보낸 뒤, "full state 요청" 메세지가 유실되었을 때를 대비하여 에이전트가 "full state 응답" 메세지를 보낼 때 까지는, "full state 응답" 이 아닌 에이전트 메세지를 무시해야 할 필요가 있습니다.

즉 , "full state 응답" 을 판별할 기준이 필요합니다.

OpAMP 측에서는, "full state 응답" 임을 표시할 flag를 에이전트 메세지에 새롭게 넣는 대신, 아래의 방법을 사용하는 쪽을 생각합니다
> 에이전트가 선언한 capablility 들과 대응되는 필드가 null 이 아니면 full state 응답

opamp-go 예시 코드로 표현하자면 아래 형태입니다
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


### 참고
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

[^1]: heartbeat 등 예외사항이 있습니다
[^2]: instance_uid, sequence_num, capabilities 등 특수 용도 필드는 모든 메세지에 담깁니다.