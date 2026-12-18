---
title: "{{ replace .File.ContentBaseName "-" " " | title }}"
date: {{ .Date }}
draft: true
description: ""
tags: []
# false로 두면 CI가 영어 번역을 만들지 않습니다.
translate: true
---
