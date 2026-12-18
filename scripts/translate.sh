#!/usr/bin/env bash
# content/ko에서 바뀐 마크다운을 Copilot CLI로 번역해 content/en의 같은 경로에 씁니다.
#
# 사용법:
#   scripts/translate.sh <base-sha> [head-sha]   # 두 커밋 사이에 바뀐 파일만 번역
#   FILES="content/ko/posts/a.md ..." scripts/translate.sh   # 지정한 파일만 번역
#
# 환경 변수:
#   COPILOT_MODEL  사용할 모델 (비우면 Copilot CLI 기본값)
set -euo pipefail

SRC_DIR="content/ko"
DST_DIR="content/en"

changes=()
if [[ -n "${FILES:-}" ]]; then
  for f in $FILES; do changes+=("M"$'\t'"$f"); done
else
  base="${1:?base sha가 필요합니다}"
  head="${2:-HEAD}"
  mapfile -t changes < <(git diff --name-status --no-renames "$base" "$head" -- "$SRC_DIR" | grep -E '\.md$' || true)
fi

if [[ ${#changes[@]} -eq 0 ]]; then
  echo "번역할 파일이 없습니다."
  exit 0
fi

# front matter에 translate: false가 있으면 건너뜁니다.
skip_translation() {
  awk 'NR==1 && $0!="---"{exit 1} NR>1 && $0=="---"{exit 1} /^translate:[[:space:]]*false[[:space:]]*$/{found=1; exit 0} END{exit !found}' "$1"
}

failed=0
for line in "${changes[@]}"; do
  status="${line%%$'\t'*}"
  src="${line#*$'\t'}"
  dst="$DST_DIR/${src#"$SRC_DIR"/}"

  if [[ "$status" == "D" ]]; then
    if [[ -f "$dst" ]]; then
      echo "삭제: $dst"
      git rm -q "$dst"
    fi
    continue
  fi

  [[ -f "$src" ]] || continue
  if skip_translation "$src"; then
    echo "건너뜀 (translate: false): $src"
    continue
  fi

  echo "번역: $src -> $dst"
  mkdir -p "$(dirname "$dst")"

  existing=""
  if [[ -f "$dst" ]]; then
    existing="
The file $dst already contains a previous English translation, shown below between <existing> tags.
Update it so it matches the current Korean source. Keep sentences whose source did not change
exactly as they are, so the diff stays minimal.

<existing>
$(cat "$dst")
</existing>
"
  fi

  prompt="Translate the Korean Markdown blog post below into English and write the result to the file $dst
(overwrite it if it exists). Write only that file. Do not modify any other file and do not run shell commands.

Rules:
- Keep the YAML front matter and its keys. Translate the values of title, description, summary and tags
  into natural English. Keep date, draft, slug, weight, translate and every other value unchanged.
- Keep the Markdown structure exactly: headings, lists, tables, links, images, footnotes and
  Hugo shortcodes ({{< ... >}} and {{% ... %}}).
- Do not translate code, inline code, commands, URLs, file paths or identifiers.
  Translate Korean comments and Korean strings inside code blocks.
- Keep standard English names for technical terms (OpAMP, OpenTelemetry, Collector, Supervisor, etc.).
- Write fluent, natural technical English rather than a literal translation.
- Output nothing but the translated document into the file: no notes, no surrounding code fence.
$existing
<source path=\"$src\">
$(cat "$src")
</source>"

  model_args=()
  [[ -n "${COPILOT_MODEL:-}" ]] && model_args=(--model "$COPILOT_MODEL")

  if ! copilot -p "$prompt" -s --no-ask-user --allow-tool='write' "${model_args[@]}"; then
    echo "::error file=$src::Copilot 번역 실패"
    failed=1
    continue
  fi

  if [[ ! -s "$dst" ]] || [[ "$(head -n1 "$dst")" != "---" ]]; then
    echo "::error file=$src::번역 결과가 비어 있거나 front matter로 시작하지 않습니다"
    git checkout -q -- "$dst" 2>/dev/null || rm -f "$dst"
    failed=1
    continue
  fi
  git add "$dst"
done

exit "$failed"
