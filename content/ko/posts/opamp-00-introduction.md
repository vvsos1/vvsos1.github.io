---
title: "OpAMP 0편. OpenTelemetry Collector를 원격으로 관리하는 법"
date: 2026-12-18T21:40:21+09:00
draft: true
description: ""
tags: []
# false로 두면 CI가 영어 번역을 만들지 않습니다.
translate: true
---

여러 서버에서 OpenTelemetry Collector를 운영하다 보면 어느 인스턴스가 어떤 설정으로 실행 중인지부터 확인해야 합니다. 설정을 바꾼 뒤에는 어느 인스턴스가 새 설정을 적용했고, 어디서 실패했는지도 알아야 합니다.

**OpAMP**(Open Agent Management Protocol)는 여러 텔레메트리 수집 에이전트를 중앙에서 관리하기 위한 공개 프로토콜입니다. [Collector](https://opentelemetry.io/docs/collector/management/)가 수집한 로그, 메트릭, 트레이스는 OTLP로 보내고, Collector 자체의 상태와 설정은 OpAMP로 관리하는 식입니다.

에이전트가 버전과 상태를 보고하면 서버는 새 설정을 제안할 수 있습니다.

```mermaid
sequenceDiagram
    accTitle: OpAMP 원격 설정 예시
    participant A as 에이전트
    participant S as OpAMP 서버
    A->>S: 버전과 상태 보고
    S->>A: 새 설정 제안
    A->>S: 적용 결과와 현재 설정 보고
```

서버가 새 설정을 보냈다고 해서 에이전트가 그 설정을 쓰고 있다는 뜻은 아닙니다. 그래서 에이전트는 설정을 적용했는지, 지금 어떤 설정을 쓰고 있는지까지 서버에 알릴 수 있습니다.

## 어디에서 쓰이나요?

OpAMP를 지원하면 서로 다른 종류의 에이전트를 한 서버에서 관리할 수 있습니다. 현재 OpenTelemetry 프로젝트의 대표 구현체 두 가지는 모두 Collector 관리에 초점을 맞춥니다.

- [OpAMP Supervisor](https://github.com/open-telemetry/opentelemetry-collector-contrib/tree/main/cmd/opampsupervisor)는 VM이나 베어메탈 같은 환경에서 Collector를 별도 프로세스로 실행하고 관리합니다. OpAMP 서버에서 새 설정을 받으면 Collector에 적용합니다.
- [OpAMP Bridge](https://github.com/open-telemetry/opentelemetry-operator/blob/main/docs/api/opampbridges.md)는 Kubernetes에서 OpenTelemetry Operator와 함께 씁니다. Bridge가 OpAMP 서버에 연결하고, 서버에서 받은 설정을 클러스터의 `OpenTelemetryCollector` 리소스에 반영합니다.

## 명세, SDK, 구현체

- [명세](https://github.com/open-telemetry/opamp-spec/blob/main/specification.md)는 에이전트와 서버가 언제 어떤 메시지를 주고받는지 설명합니다. 같은 저장소의 [`.proto` 파일](https://github.com/open-telemetry/opamp-spec/tree/main/proto)에는 `AgentToServer`, `ServerToAgent` 같은 메시지의 구조와 필드가 정의돼 있습니다.
- [SDK](https://github.com/open-telemetry/opamp-spec#libraries)는 그 규칙에 따라 메시지를 주고받는 코드를 제공합니다. Go의 `opamp-go`에는 클라이언트와 서버 라이브러리가 모두 있고, Java와 Python에는 클라이언트 라이브러리가 있습니다.
- **구현체**는 메시지를 받은 뒤 실제로 설정을 적용하는 일까지 맡습니다. Supervisor는 Collector 프로세스를 관리하고, Bridge는 Kubernetes 리소스를 수정합니다.

## OpAMP로 할 수 있는 일

[OpAMP 명세](https://github.com/open-telemetry/opamp-spec/blob/main/specification.md)에서 기본 상태 보고는 필수입니다. 원격 설정이나 패키지 관리 같은 기능은 선택 사항이라, 서버와 에이전트는 [각자 지원하는 기능](https://github.com/open-telemetry/opamp-spec/blob/main/specification.md#interoperability-of-partial-implementations)을 메시지로 알립니다.

- **상태 보고와 하트비트** — 에이전트가 버전, 실행 환경, 정상 동작 여부를 알립니다. 주기적으로 하트비트를 보내 에이전트 및 WebSocket 연결됨의 단서를 제공합니다
- **원격 설정** — 서버가 새 설정을 제안하면 에이전트는 적용 결과와 실제로 사용 중인 설정을 보고할 수 있습니다.
- **패키지 관리** — 서버가 설치할 패키지(바이너리)를 제안하고 에이전트가 설치 상태를 보고합니다
- **재시작 요청** — 서버가 에이전트에 재시작을 요청할 수 있습니다.
- **연결 설정과 인증 정보 관리** — 접속 주소나 인증 정보를 변경할 수 있습니다. 클라이언트 TLS 인증서 교체와 폐기도 포함합니다.
- **에이전트 자체 텔레메트리** — 에이전트가 자신의 CPU나 메모리 사용량을 어디로 보낼지 OpAMP로 설정할 수 있습니다. 에이전트는 그 데이터를 OTLP로 전송합니다.

다음 편에서는 로컬에서 OpAMP 서버에 에이전트 한 대를 연결하고, 첫 상태 보고에 어떤 정보가 담기는지 확인합니다.
