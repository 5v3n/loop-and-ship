#!/usr/bin/env bash
# Render build for Rails 8. Set the service's Build Command to: bash bin/render-build.sh
set -o errexit

bundle install
bin/rails assets:precompile
bin/rails assets:clean
bin/rails db:migrate
