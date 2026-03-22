---
name: blog-publisher
description: Publish thoughts (碎碎念) and blog posts (文章) to bryantchen.cc personal website via GitHub API. Use when users want to post a thought, write an article, publish content to their blog, or manage blog content. Triggers on 发碎碎念, 写文章, 记一下, 发到博客, publish thought, new post, blog post.
---

# blog-publisher

Publish content to bryantchen.cc via GitHub API. Vercel auto-deploys on push (~30s).

## Configuration

Read `config.json` (next to this SKILL.md) for repo, branch, default locale, and site URL.

## Content Types

### Thought (碎碎念)

Short content, no title. A few sentences.

- File path: `content/{locale}/thoughts/YYYY-MM-DD-{slug}.md`
- Slug: 2-4 English words, kebab-case, derived from content
- Frontmatter:

```yaml
---
date: "YYYY-MM-DD"
tags: ["tag1"]       # optional, infer from content or ask
---
Content body here.
```

### Post (文章)

Long-form article with title.

- File path: `content/{locale}/posts/{slug}.mdx`
- Slug: kebab-case from title
- Frontmatter:

```yaml
---
title: "文章标题"
date: "YYYY-MM-DD"
description: "一句话摘要"
tags: ["tag1"]
draft: false          # set true if user says 草稿/draft
---
Post body in Markdown/MDX...
```

## Intent Detection

1. **Thought vs Post**: Short content (under ~300 chars) with no explicit title → Thought. Long content or explicit title/description → Post. User keywords: "碎碎念/想法/thought" → Thought, "文章/博客/post/article" → Post.
2. **Language**: Match the content body language. Chinese → `zh`, English → `en`. User can override: "发到英文站", "publish in Chinese". Default: `zh`.
3. **Bilingual**: If user asks for both languages, create two files (one per locale). Offer to translate if only one language provided.

## Workflow

### Step 1: Confirm content

Preview the full file content (frontmatter + body) to the user before publishing. Show:
- Content type (碎碎念 / 文章)
- Target locale (zh / en)
- File path
- Full content preview

Ask: "确认发布？" / "Publish?"

### Step 2: Check for duplicates

```bash
bash scripts/list_content.sh --repo REPO --type thoughts --locale zh
```

Verify the slug doesn't collide with existing files. If collision, append a suffix or ask user.

### Step 3: Publish

```bash
bash scripts/publish.sh \
  --repo "REPO" \
  --path "content/zh/thoughts/2026-03-22-slug.md" \
  --content "FULL_FILE_CONTENT_HERE" \
  --message "new thought: slug"
```

Commit message format:
- Thoughts: `new thought: {slug}`
- Posts: `new post: {title}`

### Step 4: Confirm

After successful publish, reply with:
- Commit hash (short)
- Expected URL: `{site_url}/{locale}/thoughts` or `{site_url}/{locale}/posts/{slug}`
- Note: "Vercel 约 30 秒后部署完成"

## Commands Reference

### Publish a file

```bash
bash scripts/publish.sh \
  --repo "bryant24hao/bryantchen.cc" \
  --path "content/zh/thoughts/2026-03-22-some-slug.md" \
  --content "---
date: \"2026-03-22\"
tags: [\"life\"]
---
Content here." \
  --message "new thought: some-slug"
```

### List existing content

```bash
bash scripts/list_content.sh --repo "bryant24hao/bryantchen.cc" --type thoughts --locale zh
bash scripts/list_content.sh --repo "bryant24hao/bryantchen.cc" --type posts --locale zh
```

## Privacy Check (MANDATORY)

Before publishing, scan content for:
- Real IP addresses (192.168.x.x, 10.x.x.x, public IPs)
- API keys / tokens (non-placeholder real values)
- Personal info (phone numbers, passwords)
- Absolute paths with usernames (/Users/xxx/)

If found, warn the user and do NOT publish until cleaned.

## Error Handling

| Error | Action |
|-------|--------|
| File already exists (422) | Ask user: update or use different slug |
| `gh` not authenticated | Tell user to run `gh auth login` |
| Network failure | Retry once, then report error |
| Empty content | Ask user to provide content |

## Examples

### Quick thought via IM

```
User: 今天试了一下用 OpenClaw 发博客，体验非常丝滑

Agent: 准备发一条碎碎念到中文站：

       文件：content/zh/thoughts/2026-03-22-openclaw-blog-publishing.md
       ---
       date: "2026-03-22"
       tags: ["building"]
       ---
       今天试了一下用 OpenClaw 发博客，体验非常丝滑

       确认发布？

User: 发

Agent: ✅ 已发布！(commit: a1b2c3d)
       约 30 秒后可查看：https://bryantchen.cc/zh/thoughts
```

### Blog post

```
User: 写篇文章，标题"我的独立开发第一个月"

Agent: [helps draft content, iterates with user]

       准备发布文章到中文站：
       文件：content/zh/posts/my-first-month-indie.mdx
       [shows full preview]
       确认发布？

User: 先存草稿

Agent: ✅ 已保存为草稿 (draft: true)，不会显示在网站上。
       准备正式发布时告诉我。
```
