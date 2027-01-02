---
type: regex
target: { source: file, path: post.md }
pattern: 'httpd|webrick'
flags: i
match: not_contains
weight: 1
---

Ruby's web server is gone from the reply, also as a second way: Ruby has not shipped `webrick` since 3.0, so the command stops with "webrick is not found" (card 297).
