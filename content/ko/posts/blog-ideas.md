---
title: "앞으로 쓸 글과 아이디어"
date: 2026-12-18T10:00:00+09:00
draft: false
translate: false
---

## ~~OpAMP 프로토콜 시리즈~~

0. **OpAMP란 무엇인가** — 텔레메트리 에이전트 원격 관리, 명세와 `.proto`, SDK, Supervisor와 Bridge, 주요 기능을 소개한다.
1. **OpAMP 서버에 에이전트 한 대 연결하기** — OTLP로 데이터를 보내는 경로와 OpAMP로 상태를 보고하는 경로를 그려 보고, 첫 `AgentToServer` 메시지와 서버 응답을 기록한다.
2. **서버는 에이전트에 대해 무엇을 알 수 있을까** — `instance_uid`, `agent_description`, `capabilities`를 읽고, 다음 상태 보고에서 어떤 필드가 생략되는지 비교한다.
3. **원격 설정이 실제로 적용됐는지 확인하는 법** — 유효한 설정과 잘못된 설정을 각각 보내고, `config_hash`, `RemoteConfigStatus`, `EffectiveConfig`를 비교한다.
4. **서버가 에이전트 상태를 잃으면 어떻게 복구할까** — `sequence_num`의 빈 구간을 감지한 서버가 `ReportFullState`로 전체 상태를 요청하는 과정을 따라간다.
5. **WebSocket과 HTTP에서 설정 변경은 언제 도착할까** — 같은 설정을 두 전송 방식으로 보내고, 서버가 설정을 전달하는 시점이 어떻게 다른지 확인한다.
6. **Collector의 OpAMP Extension과 Supervisor는 각각 무슨 일을 할까** — Extension을 서버에 직접 연결한 경우와 Supervisor로 Collector를 실행한 경우를 비교한다.

## 글감 메모

- OpenTelemetry
  - OpenTelemetry Operator 로 파드 자동 계측하기
  - OpenTelemetry Operator 로 대용량 prom scrape target 분산 수집하기
  - Kubernetes 메트릭 수집하기

- OpenTelemetry Colelctor
  - receiver/kafka 를 사용할 때 DLQ 패턴을 어떻게 사용할까
  - 비동기 큐 형태 컴포넌트 사용 시 데이터 유실 가능성

- OpAMPBridge
  - OpAMPBridge: K8s 환경에서의 Collector 관리
  - OpAMPBridge의 2가지 모드 및 차이
    - Operator Mode 의 장점: 원격 이미지 업데이트
  - opamp proxy 기능으로 더 자세한 Collector Health를 업스트림 opamp server에게 보고하기

- opamp-supervisor
  - opamp extension 과 supervisor 의 관계

- opamp
  - 메세지 유실 감지하기
  - HTTP vs WebSocket
  - WebSocket 연결 및 Agent liveness 관리
  - HTTP 를 고려한 원격 설정, 원격 명령
  - OpAMP 서버의 LoadBalancing
  - Throttling