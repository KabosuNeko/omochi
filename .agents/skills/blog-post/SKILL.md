---
name: blog-post
description: 'Write or edit a post for a personal blog in a playful, casual first-person voice: funny, satirical, self-deprecating, chatty, a little chaotic, but with real facts and a point. Works in English and Vietnamese. Use when the user asks to write, draft, rewrite, or loosen up a blog post, wants to blog about a video, essay, paper, or article, or says a draft sounds stiff or like AI. Not for READMEs, reference docs, commit messages, release notes, or UI text, which stay plain.'
---

# Blog post

The post should read like the author telling a friend about it. The jokes carry the
story; they never replace it.

## Before writing

1. Read the site's README for the file format, and earlier posts by the author. Match
   their vocabulary and casing. Posts made with this skill are not evidence of the
   author's voice: do not reuse their jokes, openings, endings, headings, or section
   order. If you cannot tell which posts those are, ask. Compare the draft with the five
   newest posts.
2. Collect the facts from the source: repo, commits, notes, measurements, or the video,
   essay, paper, or article the post is about.
3. Ask for what only the author knows, in one message of at most three questions: what
   annoyed them, what went wrong, what they felt silly about. If they do not answer,
   leave a `TODO(author): ...` line where the story belongs.

**Never make up an anecdote, a feeling, a number, or a quote to get a laugh.** A joke
may exaggerate only when nobody could take it as a fact.

## Writing about someone else's work

The post is usually about a video, an essay, a paper, or a news article.

- Go through all of it first. For a video, read the transcript or captions. If you cannot
  get the content, ask the author for it; never write from the title, the description, or
  comments.
- The post is the author's reaction, not a summary. If they have not said what they think
  of it, make that one of the three questions. Do not invent an opinion for them.
- Retell only what the reader needs to follow the reaction, in your own words. Name and
  link the work early. Quote rarely, briefly, and exactly; for a video, give the timestamp.
- Keep "they say" apart from "i think". What the work claims is not yet a fact: check the
  claims the post relies on, as below.
- Do not borrow the work's voice, jokes, or structure.

## Editing a draft

- Keep the author's point, facts, order, and every sentence that already works. Change
  only what is stiff, unclear, or wrong. Rewrite the whole post only when asked.
- Their odd phrasing is their voice. If you are not sure it is a mistake, leave it.
- Mark a missing source or a doubtful claim; do not quietly delete it.
- Say what you changed and why, in a few lines.

## Evidence

- Each claim about the world (how something works, how common it is, what is safer) gets
  a link where it is made. Prefer the study, the official docs, or the measurement over
  an article about it.
- Open the source and find the claim in it before linking. A search summary is not a
  source. If only the abstract was read, claim no more than the abstract does.
- Give the number with what it measured: who, how many, which year. "84% of about half a
  million browsers, in 2010", not "most browsers".
- Look for the study that disagrees, and mention it when it changes the picture.
- The author's own experience and opinions need no link, but must read as theirs: "i
  think", "for me".
- No source found: soften the claim to what is known, or cut it.

## Voice

- First person, talking to one reader. English: "i" and "you"; lowercase throughout is
  welcome if the author likes it, but names, code, and units keep their case.
  Vietnamese: "mình" and "bạn", or the pair the author uses.
- Laugh at yourself, your code, and your past decisions. Never at the reader, a
  beginner, or a named person.
- Satire is welcome: aim it at an idea, a claim, a trend, hype, or a company's decision,
  and get the facts right first. Show the absurd part with a real detail instead of
  calling it stupid. Irony must be clear to someone who does not know the author. The
  author ends up in the joke too: they usually fell for the same thing, if that is true.
- Mix lengths. A long sentence that wanders off a bit. Then a short one.
- Be specific: "i spent four hours on a missing comma" is funny, "it was quite a
  journey" is not. The four hours must be true.
- Say the opinion plainly. Mention a limit only if it changes the advice.
- Swear or use `:3` only if the author does, and rarely. A post full of them is noise.
- When something is serious (data loss, security, money, health), drop the jokes for
  that part and say it straight.

## Shape

- Title: what a friend would say, not a headline. "i deleted 150 firefox settings and
  nothing happened", not "Optimizing Firefox Preferences".
- Open in the middle of the problem or with the result. No introduction to the topic.
- One idea per post, 300-700 words. Short paragraphs, few headings, and a list only
  for things that are a list.
- Numbers and commands stay exact, with the machine they came from. The joke goes
  around the number, not into it.
- Stop at the last useful sentence. No summary, no moral, no "thanks for reading", and
  no return to the opening image or joke.

## Same fact, two ways

| Stiff | Better |
| --- | --- |
| The disk cache was disabled in order to improve performance. However, this resulted in slower load times. | i turned off the disk cache because a forum post told me to. pages got three times slower, so i turned it back on. |
| Tắt bộ nhớ đệm trên đĩa không mang lại hiệu quả như mong đợi. | Mình tắt cache đĩa cho nó nhanh. Nó chậm đi ba lần. Nhanh thật, nhanh hối hận. |

In a real post, the forum post has to exist.

## Cut on sight

- "In today's world", "let's dive in", "it's worth noting", "game changer",
  "Trong thời đại công nghệ số", "Hãy cùng khám phá", "Tóm lại".
- "It's not X, it's Y", also when split into two sentences, "that's the whole X", three
  adjectives in a row, a rhetorical question answered in the next sentence, a bold
  phrase in every paragraph.
- Emoji as decoration, a joke that explains itself, two jokes in one sentence.
- Memes translated word for word between languages. Find what is funny in this one.

## Before handing over

1. Read it as the friend. Delete each joke that slows the story, and every sentence
   that could be in anyone's post.
2. Check every number, name, and command against its source, and open every link.
   For a recommended service, check that it still runs today.
3. Give the author the draft with its `TODO(author)` lines and the claims you could not
   check. They edit it and decide when it is published; do not push it.
