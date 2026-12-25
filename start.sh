#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(/usr/bin/time -p realpath "$(dirname -- "${BASH_SOURCE[0]}")")"
: "${OPENCODE_WEB_DIR:?OPENCODE_WEB_DIR must point to the worker metadata directory}"
BUILD_DIR="$PROJECT_DIR/dist"
PORT="${PORT:-3000}"
export PORT

cd "$PROJECT_DIR"
/usr/bin/time -p mkdir -p "$OPENCODE_WEB_DIR" "$BUILD_DIR"
/usr/bin/time -p npm install --ignore-scripts --no-audit --no-fund
/usr/bin/time -p rm -rf "$BUILD_DIR"/*
/usr/bin/time -p cp -a "$PROJECT_DIR/public/." "$BUILD_DIR/"
/usr/bin/time -p ln -sf sisu.glb "$BUILD_DIR/models/vehicle.glb"
/usr/bin/time -p ln -sf sisu.glb "$BUILD_DIR/models/tank.glb"
/usr/bin/time -p node -e 'const fs=require("node:fs"); const p=process.argv[1]; let html=fs.readFileSync(p,"utf8"); const map="<script type=\"importmap\">"+JSON.stringify({imports:{three:"https://cdn.jsdelivr.net/npm/three@0.170.0/build/three.module.js","three/addons/":"https://cdn.jsdelivr.net/npm/three@0.170.0/examples/jsm/"}})+"</script>"; if (!html.includes("type=\"importmap\"")) { const next=html.replace("</head>",map+"</head>"); if (next===html) throw new Error("Could not inject Three.js import map"); fs.writeFileSync(p,next); }' "$BUILD_DIR/index.html"
/usr/bin/time -p test -f "$BUILD_DIR/index.html"
/usr/bin/time -p node -e 'const fs=require("node:fs"); fs.writeFileSync(process.argv[1], JSON.stringify({project:process.argv[2],directory:process.argv[3]}));' "$OPENCODE_WEB_DIR/deployment-output.json" "$PROJECT_DIR" "$BUILD_DIR"
exec /usr/bin/time -p node "$PROJECT_DIR/server.js"
