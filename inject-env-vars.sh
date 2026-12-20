#!/bin/sh

set -e

INDEX_HTML_PATH="/public/index.html"
ENV_JS_FILE_PATH="/public/env-config.js"
ENV_PREFIX="${ENV_PREFIX:-VITE_}"

# The container may restart without being recreated, so both files are rewritten, never appended to.
{
    echo "window._env_ = {"
    for var in $(env | grep "^${ENV_PREFIX}" | cut -d= -f1)
    do
        echo "    $var: \"$(printenv "$var")\","
    done
    echo "}"
} > "$ENV_JS_FILE_PATH"

HASH=$(md5sum "$ENV_JS_FILE_PATH" | cut -c1-8)

sed -i 's|<script src="/env-config.js[^"]*"></script>||' "$INDEX_HTML_PATH"
sed -i "s|</head>|<script src=\"/env-config.js?v=${HASH}\"></script></head>|" "$INDEX_HTML_PATH"

echo "Injected env vars (v=${HASH}) into $INDEX_HTML_PATH"

if [ "${1#-}" != "$1" ]; then
    set -- static-web-server "$@"
fi

exec "$@"
