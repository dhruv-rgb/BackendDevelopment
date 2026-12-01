#!/bin/sh
set -eu

mkdir -p "$DATA_DIR"
python manage.py migrate --noinput
exec "$@"
