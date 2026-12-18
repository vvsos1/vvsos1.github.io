# vvsos1.github.io

OpenTelemetry · OpAMP · Go를 다루는 기술 블로그입니다. [Hugo](https://gohugo.io/)와 [PaperMod](https://github.com/adityatelange/hugo-PaperMod) 테마로 만들고 GitHub Pages로 배포합니다.

- 한국어(원본): https://vvsos1.github.io/
- English: https://vvsos1.github.io/en/

## 구조

```
content/ko/   # 한국어 원본: 여기에만 글을 씁니다
content/en/   # 영어 번역: CI가 자동으로 생성하고 수정합니다
```

두 디렉터리에서 같은 경로에 있는 파일은 Hugo가 서로의 번역으로 연결합니다.

## 글 쓰기

```bash
git clone --recurse-submodules https://github.com/vvsos1/vvsos1.github.io.git
hugo new content/ko/posts/my-post.md
hugo server -D
```

`draft: false`로 바꿔 `main`에 푸시하면 배포됩니다.

## 자동 번역 (Copilot CLI)

`content/ko/**.md`를 `main`에 푸시하면 `.github/workflows/translate.yml`이 실행됩니다.

1. 바뀐 한국어 파일을 [Copilot CLI](https://docs.github.com/en/copilot/how-tos/copilot-cli/use-copilot-cli-in-actions)로 번역해 `content/en/`의 같은 경로에 씁니다.
   이미 번역된 글은 원문이 바뀐 부분만 고쳐서 diff를 작게 유지합니다.
2. 한국어 파일이 삭제되면 영어 파일도 삭제합니다.
3. 번역을 `github-actions[bot]`으로 커밋하고, 배포 워크플로를 다시 실행합니다.

- 번역하지 않을 글은 front matter에 `translate: false`를 넣습니다.
- 특정 글만 다시 번역하려면 Actions → *Translate posts* → *Run workflow*에서 경로를 넣습니다.
- 사용할 모델은 저장소 변수 `COPILOT_MODEL`로 지정합니다 (비우면 기본값).

### 인증

워크플로의 `GITHUB_TOKEN`(`copilot-requests: write`)을 기본으로 씁니다. 계정에서 이 방식이 안 되면
**Copilot Requests** 권한을 준 fine-grained PAT를 `COPILOT_GITHUB_TOKEN` 시크릿으로 등록하세요.

```bash
gh secret set COPILOT_GITHUB_TOKEN
```

## 교차 게시

| 플랫폼 | 언어 | 방법 |
|---|---|---|
| GitHub Pages | ko / en | 자동 배포 (원본) |
| Velog | ko | `content/ko/...md` 본문을 붙여 넣고 원문 링크를 남깁니다 |
| Medium | en | *Import a story*에 `https://vvsos1.github.io/en/posts/...` URL을 넣으면 canonical 링크가 자동으로 걸립니다 |
