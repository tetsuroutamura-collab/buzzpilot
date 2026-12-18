#!/usr/bin/env bash
# Renderのビルド時に実行するスクリプト
set -o errexit

bundle install
bin/rails assets:precompile
bin/rails assets:clean
bin/rails db:prepare
