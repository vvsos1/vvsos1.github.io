---
title: "OpAMP 0편. OpenTelemetry Collector를 원격으로 관리하는 법"
date: 2026-12-18T21:40:21+09:00
draft: false
description: ""
tags: []
translate: true
---

여러 서버에서 OpenTelemetry Collector를 운영할 때는 각 인스턴스가 어떤 설정을 쓰는지 알아야 합니다. 설정을 바꾼 뒤에는 어디서 적용에 실패했는지도 확인해야 합니다.

**OpAMP**(Open Agent Management Protocol)는 여러 종류의 텔레메트리 수집 에이전트를 한 서버에서 관리할 수 있는 공개 프로토콜입니다. [Collector](https://opentelemetry.io/docs/collector/management/)가 수집한 로그, 메트릭, 트레이스는 **OTLP**로 보내고, Collector의 상태와 설정은 **OpAMP**로 관리합니다.

```mermaid
sequenceDiagram
    accTitle: OpAMP 원격 설정 예시
    participant A as 에이전트
    participant S as OpAMP 서버
    A->>S: 버전과 상태 보고
    S->>A: 새 설정 제안
    A->>S: 적용 결과와 현재 설정 보고
```

서버가 제안한 설정과 에이전트가 실제로 쓰는 설정은 다를 수 있습니다. 그래서 에이전트는 **적용 결과**와 **현재 설정**을 함께 보고할 수 있습니다.

## OpAMP로 할 수 있는 일

기본 상태 보고는 필수입니다. 원격 설정이나 패키지 관리 등은 선택 사항이라 서버와 에이전트는 [서로 어떤 기능을 지원하는지](https://github.com/open-telemetry/opamp-spec/blob/main/specification.md#interoperability-of-partial-implementations) 알립니다.

- **상태 보고와 하트비트** — 에이전트가 버전, 실행 환경, 정상 동작 여부를 알립니다. 주기적인 하트비트로 에이전트가 WebSocket 연결을 통해 계속 응답하는지도 가늠할 수 있습니다.
- **원격 설정** — 서버가 새 설정을 제안하면 에이전트가 적용 결과를 보고할 수 있습니다.
- **패키지 관리** — 서버가 설치할 패키지(바이너리)를 제안하고 에이전트가 설치 상태를 보고합니다.
- **재시작** — 서버가 에이전트에 재시작을 요청할 수 있습니다.
- **연결 설정과 인증 정보 관리** — 접속 주소나 인증 정보를 바꾸고 클라이언트 TLS 인증서를 교체하거나 폐기할 수 있습니다.
- **에이전트 자체 텔레메트리** — OpAMP로 에이전트의 CPU·메모리 사용량을 보낼 곳을 지정할 수 있습니다. 데이터는 OTLP로 보냅니다.

## Collector에 설정을 적용하는 방법

### VM·베어메탈에서 쓰는 OpAMP Supervisor

[OpAMP Supervisor](https://github.com/open-telemetry/opentelemetry-collector-contrib/tree/main/cmd/opampsupervisor)는 같은 호스트에서 Collector를 별도 프로세스로 실행합니다. 서버에서 새 설정을 받으면 설정 파일을 갱신하고 필요에 따라 Collector를 재시작합니다.

```mermaid
flowchart TB
    accTitle: Supervisor가 같은 호스트의 Collector 프로세스를 관리하는 구조
    S["OpAMP 서버"]
    subgraph host["VM 또는 베어메탈"]
        P["OpAMP Supervisor"]
        C["Collector 프로세스"]
        P -->|설정 파일로 실행·재시작| C
        C -.->|OpAMP 확장으로 상태 보고| P
    end
    S -->|새 설정| P
    P -.->|상태 보고| S
```

### Kubernetes에서 쓰는 OpAMP Bridge

OpenTelemetry Operator와 함께 쓰는 [OpAMP Bridge](https://github.com/open-telemetry/opentelemetry-operator/blob/main/docs/api/opampbridges.md)는 서버에서 받은 설정을 `OpenTelemetryCollector` 리소스에 반영합니다. OpenTelemetry Operator가 이 변경을 감지해 Collector 워크로드를 갱신합니다.

```mermaid
flowchart TB
    accTitle: Bridge가 변경한 리소스를 Operator가 Collector 워크로드에 반영하는 구조
    S["OpAMP 서버"]
    subgraph cluster["Kubernetes 클러스터"]
        B["OpAMP Bridge"]
        R["OpenTelemetryCollector 리소스"]
        O["OpenTelemetry Operator"]
        C["Collector 워크로드"]
        B -->|설정 변경| R
        R -.->|변경 감지| O
        O -->|배포·갱신| C
    end
    S -->|새 설정| B
```

## 명세와 SDK

[OpAMP 명세](https://github.com/open-telemetry/opamp-spec/blob/main/specification.md)는 서버와 에이전트가 언제 어떤 메시지를 주고받을지 정합니다. [`.proto` 파일](https://github.com/open-telemetry/opamp-spec/tree/main/proto)에는 `AgentToServer`, `ServerToAgent` 같은 메시지의 구조와 필드가 정의돼 있습니다.

[SDK](https://github.com/open-telemetry/opamp-spec#libraries)는 명세에 따라 메시지를 주고받는 코드를 제공합니다. Go의 `opamp-go`는 클라이언트와 서버를 모두 지원하고, Java와 Python에는 클라이언트 라이브러리가 있습니다.

다음 편에서는 로컬에서 OpAMP 서버에 에이전트 한 대를 연결해 첫 상태 보고에 어떤 정보가 담기는지 확인합니다.
