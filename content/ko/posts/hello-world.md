---
title: "블로그를 시작합니다"
date: 2026-12-18T00:00:00+09:00
draft: false
description: "OpenTelemetry와 OpAMP를 다루는 기술 블로그를 시작합니다."
tags: ["blog", "opamp"]
translate: true
---

이 블로그에는 OpenTelemetry로 관측성 에이전트를 원격 관리하는 방법을 정리합니다.
주로 다룰 것은 **OpAMP(Open Agent Management Protocol)** 입니다.

앞으로 다룰 주제:

- OpAMP의 개념과 프로토콜 구조
- `opamp-go`로 서버/클라이언트 구현하기
- OpenTelemetry Collector와 Supervisor 연동

```go
// OpAMP 클라이언트 생성 예시
client := client.NewWebSocket(logger)
```
