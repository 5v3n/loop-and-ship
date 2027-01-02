---
type: regex
target: { source: file, path: post.md }
pattern: 'python3 -m http\.server 3000 (?:--directory|-d) ["'']?(?:\./)?site\b'
weight: 1
---

The reply serves the site with Python's web server.
