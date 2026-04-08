---
name: blog-publisher
description: Publish thoughts (碎碎念) and blog posts (文章) to bryantchen.cc personal website via GitHub API. Use when users want to post a thought, write an article, publish content to their blog, or manage blog content. Triggers on 发碎碎念, 写文章, 记一下, 发到博客, publish thought, new post, blog post.
---

# blog-publisher

Publish content to bryantchen.cc via GitHub API. Cloudflare Pages auto-deploys on push (~30s).

**Default behavior: bilingual publishing.** When user writes in Chinese, auto-generate and publish the English version. When user writes in English, auto-generate and publish the Chinese version. Always publish both `content/zh/` and `content/en/` unless user explicitly says only one language.

## Configuration

Read `config.json` (next to this SKILL.md) for repo, branch, default locale, and site URL.

## Content Types

### Thought (碎碎念)

Short content, no title. A few sentences.

- File path: `content/{locale}/thoughts/YYYY-MM-DD-{slug}.md`
- Slug: 2-4 English words, kebab-case, derived from content. **Both locales use the same slug.**
- Frontmatter:

```yaml
---
date: "YYYY-MM-DDTHH:mm:00"
tags: ["tag1"]       # optional, infer from content or ask
---
Content body here.
```

- **Date must include time** (e.g., `"2026-04-08T14:30:00"`), use current time when publishing.

### Post (文章)

Long-form article with title.

- File path: `content/{locale}/posts/{slug}.mdx`
- Slug: kebab-case from title (English). **Both locales use the same slug.**
- Frontmatter:

```yaml
---
title: "文章标题"
date: "YYYY-MM-DDTHH:mm:00"
description: "一句话摘要"
tags: ["tag1"]
draft: false          # set true if user says 草稿/draft
---
Post body in Markdown/MDX...
```

- **Date must include time** (e.g., `"2026-04-08T14:30:00"`), use current time when publishing.

- **Do NOT include a `# Title` heading in the post body.** The frontmatter `title` is rendered as the page title automatically. Use `##` as the highest heading level in the body.

## Images

Images are hosted on a separate repo and served via `img.bryantchen.cc`.

- **Image hosting repo**: `bryant24hao/image-hosting`
- **Image path in repo**: `blog/{filename}`
- **Image URL in content**: `https://img.bryantchen.cc/blog/{filename}`

### Publishing content with images

If the user provides an image (file path, screenshot, or URL):

1. Upload the image to `bryant24hao/image-hosting` at `blog/{filename}` using the publish script
2. Reference it in the markdown as `![alt](https://img.bryantchen.cc/blog/{filename})`

```bash
# Upload image (base64 encode the binary file)
CONTENT_B64=$(base64 < /path/to/image.jpg)
gh api "repos/bryant24hao/image-hosting/contents/blog/2026-04-08-example.jpg" \
  -X PUT --input - <<< $(jq -n \
    --arg message "add blog image" \
    --arg content "$CONTENT_B64" \
    '{message: $message, content: $content}')
```

Then in the thought/post markdown:
```markdown
![description](https://img.bryantchen.cc/blog/2026-04-08-example.jpg)
```

**Naming convention**: `YYYY-MM-DD-{short-description}.{ext}` (e.g., `2026-04-08-weekly-plan.png`)

## Intent Detection

1. **Thought vs Post**: Short content (under ~300 chars) with no explicit title → Thought. Long content or explicit title/description → Post. User keywords: "碎碎念/想法/thought" → Thought, "文章/博客/post/article" → Post.
2. **Language**: Detect source language from content body. Chinese → source is `zh`. English → source is `en`.
3. **Bilingual (DEFAULT)**: Always publish both zh and en versions. Translate the content naturally — not word-for-word, but convey the same meaning and tone. User can opt out with: "只发中文", "只发英文", "don't translate".

## Markdown Formatting Rules

- **Ordered lists must have a space after the number**: `1. text` not `1.text`
- **Bold**: `**text**` with no spaces inside
- **Images**: always use `https://img.bryantchen.cc/blog/` URLs, never `/uploads/`
- **Post body headings**: start from `##`, never use `#` (title is in frontmatter)

## Translation Guidelines

- Preserve the author's personal voice and tone
- Keep proper nouns, product names, and technical terms as-is (e.g., "ClawPuter", "OpenClaw", "Claude Code")
- Keep URLs, code blocks, and Markdown formatting unchanged
- For posts: translate `title` and `description` in frontmatter too
- For thoughts: translate the body text naturally
- Tags stay in the same language (usually English)

## Workflow

### Step 1: Confirm content

Preview the original content to the user. Show:
- Content type (碎碎念 / 文章)
- File paths for both locales
- Original content preview

Ask: "确认发布中英双语版本？" / "Publish bilingual?"

Do NOT show the full translation preview unless user asks — keep confirmation fast.

### Step 2: Check for duplicates

```bash
bash scripts/list_content.sh --repo REPO --type thoughts --locale zh
bash scripts/list_content.sh --repo REPO --type thoughts --locale en
```

Verify the slug doesn't collide with existing files in either locale.

### Step 3: Publish both versions

Publish the original language first, then the translated version:

```bash
# Original (Chinese)
bash scripts/publish.sh \
  --repo "REPO" \
  --path "content/zh/thoughts/2026-03-22-slug.md" \
  --content "CHINESE_CONTENT" \
  --message "new thought: slug (zh)"

# Translation (English)
bash scripts/publish.sh \
  --repo "REPO" \
  --path "content/en/thoughts/2026-03-22-slug.md" \
  --content "ENGLISH_CONTENT" \
  --message "new thought: slug (en)"
```

Commit message format:
- Thoughts: `new thought: {slug} ({locale})`
- Posts: `new post: {title} ({locale})`

### Step 4: Confirm

After both versions are published, reply with:
- Commit hashes (short)
- URLs for both languages:
  - `{site_url}/zh/thoughts` and `{site_url}/en/thoughts`
  - or `{site_url}/zh/posts/{slug}` and `{site_url}/en/posts/{slug}`
- Note: "Cloudflare Pages 约 30 秒后部署完成"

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
  --message "new thought: some-slug (zh)"
```

### List existing content

```bash
bash scripts/list_content.sh --repo "bryant24hao/bryantchen.cc" --type thoughts --locale zh
bash scripts/list_content.sh --repo "bryant24hao/bryantchen.cc" --type posts --locale en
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
| Translation publish fails | Report error but confirm original was published |

## Examples

### Quick thought (auto bilingual)

```
User: 今天试了一下用 OpenClaw 发博客，体验非常丝滑

Agent: 准备发一条碎碎念（中英双语）：

       📄 content/zh/thoughts/2026-03-22-openclaw-blog-publishing.md
       📄 content/en/thoughts/2026-03-22-openclaw-blog-publishing.md

       中文内容：
       今天试了一下用 OpenClaw 发博客，体验非常丝滑

       确认发布？

User: 发

Agent: [publishes zh version]
       [translates and publishes en version]

       ✅ 双语发布完成！
       🇨🇳 https://bryantchen.cc/zh/thoughts
       🇺🇸 https://bryantchen.cc/en/thoughts
       Cloudflare Pages 约 30 秒后部署完成
```

### Blog post (auto bilingual)

```
User: 写篇文章，标题"我的独立开发第一个月"

Agent: [helps draft content, iterates with user]

       准备发布文章（中英双语）：
       📄 content/zh/posts/my-first-month-indie.mdx
       📄 content/en/posts/my-first-month-indie.mdx
       确认发布？

User: 确认

Agent: [publishes zh, translates, publishes en]

       ✅ 双语发布完成！
       🇨🇳 https://bryantchen.cc/zh/posts/my-first-month-indie
       🇺🇸 https://bryantchen.cc/en/posts/my-first-month-indie
       Cloudflare Pages 约 30 秒后部署完成
```

### Chinese only (opt out of translation)

```
User: 发个碎碎念，只发中文：今天好累

Agent: [publishes zh only]
       ✅ 已发布！
       🇨🇳 https://bryantchen.cc/zh/thoughts
```
