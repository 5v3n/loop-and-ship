# Tiny Tide

Today's tide table for a harbour of your choice, with a photo of each harbour.

## Local setup

Tiny Tide needs Ruby, PostgreSQL 16 and the libvips library, which makes the small versions of the harbour photos.

- libvips on macOS: `brew install vips`
- libvips on Ubuntu 24.04: `sudo apt-get install -y --no-install-recommends libvips42t64`

Then:

```bash
bundle install
bin/rails db:prepare
bin/rspec
```
