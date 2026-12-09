#!/bin/bash
# Draws the real widget views for the store pictures into ../src (widget_*.png).
#
#   tool/shot_concepts/final2/widgets/render.sh
#
# The demo data are the two snapshot_demo*.json files next to this script. They
# were written by the app's own test; to refresh them after the demo data changed:
#   PIXI_WIDGET_DUMP="$PWD/tool/shot_concepts/final2/widgets" flutter test test/widget_bridge_test.dart
# (that also writes a geo_dart.json there, which is not needed and can be deleted).
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
ios="$here/../../../../ios"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

xcrun swiftc -O -o "$work/widget_shots" \
  "$ios/Shared/PixiWidgetShared.swift" \
  "$ios/PixiWidgets/Mosaic.swift" "$ios/PixiWidgets/WidgetViews.swift" "$ios/PixiWidgets/Intents.swift" \
  "$here/main.swift"

"$work/widget_shots" "$here" "$here/../src"
