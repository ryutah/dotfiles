---
name: pr-review
description: >-
  Use this skill when the user asks to review a GitHub Pull Request (PR),
  re-review a PR after updates, or post a PR review comment. Provides a
  structured 14-point review checklist, color-coded severity formatting, and
  gh CLI workflow for inspecting diffs and posting comments.
---

# Pull Request Review Workflow

## 1. Gather PR Context
Use `gh` CLI to collect complete context before reviewing:
1. Metadata, description, comments, commits, and changed files:
   `gh pr view <PR_NUMBER> --json title,body,state,baseRefName,headRefName,author,files,comments,reviews,commits`
2. Inline review comments:
   `gh api repos/<OWNER>/<REPO>/pulls/<PR_NUMBER>/comments`
3. CI status:
   `gh pr checks <PR_NUMBER>`
4. Full diff:
   `gh pr diff <PR_NUMBER>`

Cross-check the diff against the local repository to verify:
- Added/modified files are placed at paths actually imported or loaded by the app (do not rely solely on passing lint/typecheck).
- Deleted CSS selectors, functions, or components are unused across the codebase.

## 2. 14-Point Review Checklist

Evaluate the PR against all 14 criteria (mark non-applicable items clearly as `🟢 問題なし` with brief rationale):

### Core 8 Criteria
1. **既存コードとの不整合・規約違反がないこと** — Style, naming, directory layout, file placement, and framework conventions.
2. **PR 上の指摘の取り込みが行われていること** — If prior review comments exist, verify every item and summarize status in a table.
3. **変更範囲が適切であること** — No unintended out-of-scope edits, accidental full-file copies, or stale PR description.
4. **既存コードの再利用が適切に行われていること** — No redundant copies or re-implementations of existing utilities/styles/components.
5. **セキュリティ上の問題がないこと** — XSS, injection, auth/access control, unsafe HTML/links, etc.
6. **コンフィデンシャルな情報の記載がないこと** — No secrets, tokens, internal credentials, or personal data.
7. **パフォーマンス劣化につながる問題がないこと** — No N+1 queries, unnecessary nested loops, or avoidable bundle bloat.
8. **偽装実装が存在しないこと** — No mock/stub/dummy returns or empty implementations masquerading as finished code. Acceptable only when the PR explicitly states it is unimplemented and includes clear `TODO` comments in the code.

### Additional 6 Criteria
9. **実動作・表示（レスポンシブ含む）の確認** — Verify actual rendering impact, breakpoints, and responsive behavior (not just CI green).
10. **他ページ・既存機能への影響（リグレッション）** — Check global CSS, shared components, or API contracts for unintended side effects.
11. **アクセシビリティ（a11y）・SEO / セマンティクス** — Heading hierarchy, ARIA attributes, contrast ratio, focus visibility, link affordance, alt text, metadata.
12. **エッジケース・テストの網羅性** — Empty/null states, boundary conditions, and whether automated tests or manual verification steps cover the change.
13. **ログ出力・エラーハンドリング・トレーサビリティ** — Appropriate logging, error handling, and error propagation/raising without swallowing errors, ensuring traceability for troubleshooting.
14. **ビジネス・運用要件との整合性** — Public wording/terminology, external links, contact addresses, and stakeholder confirmation records.

## 3. Output Format (Color-Coded Severity)

Always include the legend and summary counts at the top of the review:

> **凡例**: 🔴 **Blocker**（マージ不可・要修正） / 🟠 **Major**（重要） / 🟡 **Minor**（軽微・推奨） / 🔵 **確認事項** / 🟢 **問題なし**

Structure the review as:
1. **総合判定**: Counts per severity (`🔴 Blocker: X 件 / 🟠 Major: X 件 / 🟡 Minor: X 件 / 🔵 確認事項: X 件`).
2. **観点別レビュー結果** (or severity-grouped findings when posting a concise PR comment): Prefix each item with the matching colored mark.
3. **前回レビュー指摘の取り込み状況テーブル** (when prior review comments exist).
4. **修正の優先アクションまとめ**: Ordered by priority (`🔴 必須` → `🟠 重要` → `🔵 確認` → `🟡 推奨`).

## 4. Posting Comments to GitHub PR
- **Never post automatically**: Only post to GitHub when explicitly requested by the user.
- **No local file links**: Strip `file://` URIs and use plain repo-relative backtick paths (e.g., `` `webapp/app/app.css` ``).
- Write the formatted Markdown to a scratch file and post with:
  `gh pr comment <PR_NUMBER> --body-file <SCRATCH_FILE_PATH>`
- Return the posted comment URL to the user.
