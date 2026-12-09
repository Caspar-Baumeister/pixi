#!/bin/bash
# Checks the widget code on the Mac: the Swift year circle against the Dart
# one, the rules of the data contract, and PNG pictures of the widget views.
#
#   ios/PixiWidgets/dev/check.sh [work folder]
#
# The work folder (default: a temporary one) gets the files of the Dart test,
# the built checker and the pictures (<work>/png).
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
ios="$here/../.."
work="${1:-$(mktemp -d)}"
mkdir -p "$work"

(cd "$ios/.." && PIXI_WIDGET_DUMP="$work" flutter test test/widget_bridge_test.dart)

xcrun swiftc -O -o "$work/widget_check" \
  "$ios/Shared/PixiWidgetShared.swift" \
  "$ios/PixiWidgets/Mosaic.swift" "$ios/PixiWidgets/WidgetViews.swift" "$ios/PixiWidgets/Intents.swift" \
  "$here/main.swift"

"$work/widget_check" geo "$work"
"$work/widget_check" rules "$work"
"$work/widget_check" render "$work" "$work/png"
echo "pictures: $work/png"
