#!/usr/bin/env python3
"""Writes lib/core/icons_more.dart from tool/icons/icons.txt and the Lucide SVG files.

Get the SVG files (ISC licence, https://lucide.dev) once, for example:

    mkdir -p /tmp/lucide && cd /tmp/lucide
    npm pack lucide-static --ignore-scripts && tar -xzf lucide-static-*.tgz

then, from the project folder:

    python3 -I tool/icons/gen_icons.py /tmp/lucide/package

To add an icon, add a line to icons.txt and run the script again. The script
only reads the SVG files as data; it stops if a name is missing, a key is used
twice or an SVG holds something it does not know.
"""
import json
import os
import re
import sys
import xml.etree.ElementTree as ET

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
SPEC = os.path.join(HERE, 'icons.txt')
OUT = os.path.join(ROOT, 'lib', 'core', 'icons_more.dart')
OLD = os.path.join(ROOT, 'lib', 'core', 'icons.dart')

# The shapes Lucide draws with and the attributes that describe their form.
# Stroke and fill come from the app (PixiIcon): the few fill="currentColor"
# dots are dropped, the round stroke fills them anyway.
SHAPES = {
    'path': ['d'],
    'circle': ['cx', 'cy', 'r'],
    'ellipse': ['cx', 'cy', 'rx', 'ry'],
    'rect': ['x', 'y', 'width', 'height', 'rx', 'ry'],
    'line': ['x1', 'y1', 'x2', 'y2'],
    'polyline': ['points'],
    'polygon': ['points'],
}
IGNORED = {'fill', 'stroke', 'key'}
MAX_TAGS = 14


def fail(msg):
    sys.exit('gen_icons: ' + msg)


def read_svg(path):
    """The inner shapes of a Lucide SVG as one compact string."""
    root = ET.parse(path).getroot()
    if root.get('viewBox') != '0 0 24 24':
        fail('%s: viewBox is not 0 0 24 24' % path)
    out = []
    for el in root:
        tag = el.tag.split('}')[-1]
        if tag not in SHAPES:
            fail('%s: unknown element <%s>' % (path, tag))
        if len(el):
            fail('%s: nested elements in <%s>' % (path, tag))
        attrs = []
        for name, value in el.attrib.items():
            if name in IGNORED:
                continue
            if name not in SHAPES[tag]:
                fail('%s: unknown attribute %s on <%s>' % (path, name, tag))
            value = re.sub(r'\s+', ' ', value.strip())
            if not re.fullmatch(r'[0-9A-Za-z .,\-]+', value):
                fail('%s: odd value in %s' % (path, name))
            attrs.append('%s="%s"' % (name, value))
        out.append('<%s %s/>' % (tag, ' '.join(attrs)))
    if not out:
        fail('%s: no shapes' % path)
    return ''.join(out)


def words(text):
    seen, out = set(), []
    for w in text.lower().split():
        if w not in seen:
            seen.add(w)
            out.append(w)
    return out


def dart(s):
    return "'" + s.replace('\\', '\\\\').replace("'", "\\'").replace('$', '\\$') + "'"


def main():
    if len(sys.argv) != 2:
        fail('usage: gen_icons.py <unpacked lucide-static package folder>')
    pkg = sys.argv[1]
    icon_dir = os.path.join(pkg, 'icons')
    if not os.path.isdir(icon_dir):
        fail('no icons folder in ' + pkg)
    tags = {}
    tags_file = os.path.join(pkg, 'tags.json')
    if os.path.isfile(tags_file):
        with open(tags_file, encoding='utf-8') as f:
            tags = json.load(f)
    version = '?'
    with open(os.path.join(pkg, 'package.json'), encoding='utf-8') as f:
        version = json.load(f).get('version', '?')
    with open(os.path.join(pkg, 'LICENSE'), encoding='utf-8') as f:
        licence = f.read().strip()

    with open(OLD, encoding='utf-8') as f:
        old_src = f.read()
    old_block = old_src[old_src.index('kHandIconPaths = {'):]
    old_block = old_block[:old_block.index('\n};')]
    old_keys = set(re.findall(r"^  '([a-z0-9_]+)': '", old_block, re.M))
    if not old_keys:
        fail('found no hand drawn icons in ' + OLD)

    groups, paths, kw = [], {}, {}
    current = None
    with open(SPEC, encoding='utf-8') as f:
        for no, raw in enumerate(f, 1):
            line = raw.strip()
            if not line or line.startswith('#'):
                continue
            if line.startswith('@group '):
                current = (line.split()[1], [])
                groups.append(current)
                continue
            if line == '@hidden':
                current = None
                continue
            cols = [c.strip() for c in line.split('|')]
            if len(cols) != 3 or not cols[1] or not cols[2]:
                fail('icons.txt:%d: need "name | English words | German words"' % no)
            name, en, de = cols
            if name.startswith('='):
                key, source = name[1:], None
                if key not in old_keys:
                    fail('icons.txt:%d: %s is not in lib/core/icons.dart' % (no, key))
            else:
                key, source = name.split('=') if '=' in name else (name.replace('-', '_'), name)
                if key in old_keys:
                    fail('icons.txt:%d: key %s is a hand drawn icon already; write "other=%s"' % (no, key, source))
                if not re.fullmatch(r'[a-z][a-z0-9_]*', key):
                    fail('icons.txt:%d: bad key %s' % (no, key))
            if key in kw:
                fail('icons.txt:%d: %s is listed twice' % (no, key))
            if source is not None:
                svg = os.path.join(icon_dir, source + '.svg')
                if not os.path.isfile(svg):
                    fail('icons.txt:%d: Lucide has no icon %s' % (no, source))
                paths[key] = read_svg(svg)
                extra = ' '.join(t for t in tags.get(source, [])[:MAX_TAGS] if re.fullmatch(r'[a-z0-9 \-]+', t))
                en = en + ' ' + source.replace('-', ' ') + ' ' + extra.replace('-', ' ')
            kw[key] = (' '.join(words(en)), ' '.join(words(de)))
            if current is not None:
                current[1].append(key)

    n = sum(len(g[1]) for g in groups)
    o = []
    o.append('// GENERATED by tool/icons/gen_icons.py from tool/icons/icons.txt. Do not edit by hand.')
    o.append('// Path data: Lucide %s (https://lucide.dev), ISC licence, see [kLucideLicense].' % version)
    o.append('// %d icons in the picker, %d of them from Lucide, in %d groups.' % (n, sum(1 for g in groups for k in g[1] if k in paths), len(groups)))
    o.append('')
    o.append('/// Lucide icons: key to SVG shapes on a 24 x 24 grid, drawn by `PixiIcon`.')
    o.append('const Map<String, String> kMoreIconPaths = {')
    for key in paths:
        o.append('  %s: %s,' % (dart(key), dart(paths[key])))
    o.append('};')
    o.append('')
    o.append('/// The groups of the icon picker, in its order: id and icon keys.')
    o.append('const List<(String, List<String>)> kIconGroups = [')
    for gid, keys in groups:
        o.append('  (%s, [' % dart(gid))
        for i in range(0, len(keys), 8):
            o.append('    ' + ', '.join(dart(k) for k in keys[i:i + 8]) + ',')
        o.append('  ]),')
    o.append('];')
    o.append('')
    o.append('/// Search words of every icon: English, German.')
    o.append('const Map<String, (String, String)> kIconWords = {')
    for key in kw:
        o.append('  %s: (%s, %s),' % (dart(key), dart(kw[key][0]), dart(kw[key][1])))
    o.append('};')
    o.append('')
    o.append('/// Licence of the Lucide icons, shown with the other licences of the app.')
    o.append("const String kLucideLicense = '''")
    o.append(licence.replace('\\', '\\\\').replace('$', '\\$').replace("'''", "\\'\\'\\'"))
    o.append("''';")
    o.append('')
    with open(OUT, 'w', encoding='utf-8') as f:
        f.write('\n'.join(o))
    print('wrote %s: %d picker icons in %d groups, %d Lucide shapes' % (os.path.relpath(OUT, ROOT), n, len(groups), len(paths)))
    for gid, keys in groups:
        print('  %-8s %d' % (gid, len(keys)))


if __name__ == '__main__':
    main()
