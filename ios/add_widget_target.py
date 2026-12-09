#!/usr/bin/env python3
"""Adds the home screen widgets to the Xcode project. Run it from anywhere:

    python3 ios/add_widget_target.py

Safe to run again: what is already there is left alone.

 - new app-extension target PixiWidgets (WidgetKit, iOS 17) in
   Runner.xcodeproj/project.pbxproj, embedded in Runner before "Thin Binary"
   (after it Xcode reports a build cycle)
 - sources:
     PixiWidgets/*.swift                widget extension
     Shared/PixiWidgetShared.swift      app and widget extension
     Runner/WidgetBridge.swift          app
 - resources of the extension: Localizable.strings (en, de) and the app's
   Manrope font (../assets/fonts, not copied)
 - App Group group.com.casparbaumeister.pixi in the entitlements of the app
   (Runner/Runner.entitlements) and of the extension
   (PixiWidgets/PixiWidgets.entitlements), wired as CODE_SIGN_ENTITLEMENTS
"""
import hashlib, os, plistlib, sys

os.chdir(os.path.dirname(os.path.abspath(__file__)))

P = 'Runner.xcodeproj/project.pbxproj'
NAME = 'PixiWidgets'
BUNDLE_ID = 'com.casparbaumeister.pixi.widgets'
GROUP_ID = 'group.com.casparbaumeister.pixi'
TEAM = 'Y9DDN4R763'
DEPLOYMENT_TARGET = '17.0'

WIDGET_SOURCES = ['PixiWidgets.swift', 'WidgetViews.swift', 'Intents.swift', 'Mosaic.swift']
SHARED_SOURCES = ['PixiWidgetShared.swift']
RUNNER_SOURCES = ['WidgetBridge.swift']
LANGS = ['en', 'de']
FONT = 'Manrope-Variable.ttf'
FONT_PATH = '../assets/fonts/' + FONT


def uid(name):
    return hashlib.md5(('pixi-widgets-' + name).encode()).hexdigest()[:24].upper()


# --- entitlements -------------------------------------------------------------
def add_group(path):
    data = {}
    if os.path.exists(path):
        with open(path, 'rb') as f:
            data = plistlib.load(f)
    groups = data.setdefault('com.apple.security.application-groups', [])
    if GROUP_ID in groups and os.path.exists(path):
        return
    if GROUP_ID not in groups:
        groups.append(GROUP_ID)
    with open(path, 'wb') as f:
        plistlib.dump(data, f, sort_keys=False)
    print('updated', path)


add_group('Runner/Runner.entitlements')
add_group(NAME + '/' + NAME + '.entitlements')

# --- project ------------------------------------------------------------------
for f in ([NAME + '/' + n for n in WIDGET_SOURCES] + ['Shared/' + n for n in SHARED_SOURCES]
          + ['Runner/' + n for n in RUNNER_SOURCES] + [NAME + '/Info.plist', FONT_PATH]
          + ['%s/%s.lproj/Localizable.strings' % (NAME, l) for l in LANGS]):
    if not os.path.exists(f):
        sys.exit('missing ' + f)

s = open(P).read()
if NAME in s:
    print('project: already added')
    sys.exit(0)

T = uid('target')                 # PBXNativeTarget
PROD = uid('product')             # PixiWidgets.appex
GRP = uid('group')                # PixiWidgets group
GRP_SHARED = uid('group-shared')  # Shared group
F_PLIST = uid('file-plist')
F_ENT = uid('file-entitlements')
F_ENT_RUNNER = uid('file-entitlements-runner')
F_FONT = uid('file-font')
B_FONT = uid('build-font')
VG_STRINGS = uid('strings')       # Localizable.strings variant group
B_STRINGS = uid('build-strings')
B_EMBED = uid('build-embed')      # the .appex in Embed Foundation Extensions
PH_SRC = uid('phase-sources')
PH_FW = uid('phase-frameworks')
PH_RES = uid('phase-resources')
PH_EMBED = uid('phase-embed')     # Runner's copy files phase
CFG_LIST = uid('cfg-list')
CFG_D, CFG_R, CFG_P = uid('cfg-debug'), uid('cfg-release'), uid('cfg-profile')
DEP, PROXY = uid('dependency'), uid('proxy')

RUNNER_T = '97C146ED1CF9000F007C117D'
PROJECT = '97C146E61CF9000F007C117D'
GENERATED_XCCONFIG = '9740EEB31CF90195004384FC'


def ref(name):
    return uid('file-' + name)


def insert_after(marker, text):
    global s
    assert s.count(marker) >= 1, marker
    s = s.replace(marker, marker + text, 1)


def replace_once(old, new):
    global s
    assert s.count(old) == 1, old
    s = s.replace(old, new, 1)


# --- PBXBuildFile ---------------------------------------------------------------
build = ''
for n in WIDGET_SOURCES + SHARED_SOURCES:
    build += f'\t\t{uid("build-widget-" + n)} /* {n} in Sources */ = {{isa = PBXBuildFile; fileRef = {ref(n)} /* {n} */; }};\n'
for n in RUNNER_SOURCES + SHARED_SOURCES:
    build += f'\t\t{uid("build-runner-" + n)} /* {n} in Sources */ = {{isa = PBXBuildFile; fileRef = {ref(n)} /* {n} */; }};\n'
build += f'\t\t{B_STRINGS} /* Localizable.strings in Resources */ = {{isa = PBXBuildFile; fileRef = {VG_STRINGS} /* Localizable.strings */; }};\n'
build += f'\t\t{B_FONT} /* {FONT} in Resources */ = {{isa = PBXBuildFile; fileRef = {F_FONT} /* {FONT} */; }};\n'
build += f'\t\t{B_EMBED} /* {NAME}.appex in Embed Foundation Extensions */ = {{isa = PBXBuildFile; fileRef = {PROD} /* {NAME}.appex */; settings = {{ATTRIBUTES = (RemoveHeadersOnCopy, ); }}; }};\n'
insert_after('/* Begin PBXBuildFile section */\n', build)

# --- PBXContainerItemProxy ------------------------------------------------------
insert_after('/* Begin PBXContainerItemProxy section */\n', f'''\t\t{PROXY} /* PBXContainerItemProxy */ = {{
\t\t\tisa = PBXContainerItemProxy;
\t\t\tcontainerPortal = {PROJECT} /* Project object */;
\t\t\tproxyType = 1;
\t\t\tremoteGlobalIDString = {T};
\t\t\tremoteInfo = {NAME};
\t\t}};
''')

# --- PBXCopyFilesBuildPhase (Runner embeds the .appex) --------------------------
insert_after('/* Begin PBXCopyFilesBuildPhase section */\n', f'''\t\t{PH_EMBED} /* Embed Foundation Extensions */ = {{
\t\t\tisa = PBXCopyFilesBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tdstPath = "";
\t\t\tdstSubfolderSpec = 13;
\t\t\tfiles = (
\t\t\t\t{B_EMBED} /* {NAME}.appex in Embed Foundation Extensions */,
\t\t\t);
\t\t\tname = "Embed Foundation Extensions";
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t}};
''')

# --- PBXFileReference -----------------------------------------------------------
refs = f'\t\t{PROD} /* {NAME}.appex */ = {{isa = PBXFileReference; explicitFileType = "wrapper.app-extension"; includeInIndex = 0; path = {NAME}.appex; sourceTree = BUILT_PRODUCTS_DIR; }};\n'
for n in WIDGET_SOURCES + SHARED_SOURCES + RUNNER_SOURCES:
    refs += f'\t\t{ref(n)} /* {n} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = {n}; sourceTree = "<group>"; }};\n'
refs += f'\t\t{F_PLIST} /* Info.plist */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.xml; path = Info.plist; sourceTree = "<group>"; }};\n'
refs += f'\t\t{F_ENT} /* {NAME}.entitlements */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.entitlements; path = {NAME}.entitlements; sourceTree = "<group>"; }};\n'
refs += f'\t\t{F_ENT_RUNNER} /* Runner.entitlements */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.entitlements; path = Runner.entitlements; sourceTree = "<group>"; }};\n'
refs += f'\t\t{F_FONT} /* {FONT} */ = {{isa = PBXFileReference; lastKnownFileType = file; name = "{FONT}"; path = "{FONT_PATH}"; sourceTree = SOURCE_ROOT; }};\n'
for l in LANGS:
    refs += f'\t\t{uid("strings-" + l)} /* {l} */ = {{isa = PBXFileReference; fileEncoding = 4; lastKnownFileType = text.plist.strings; name = {l}; path = {l}.lproj/Localizable.strings; sourceTree = "<group>"; }};\n'
insert_after('/* Begin PBXFileReference section */\n', refs)

# --- PBXFrameworksBuildPhase ----------------------------------------------------
insert_after('/* Begin PBXFrameworksBuildPhase section */\n', f'''\t\t{PH_FW} /* Frameworks */ = {{
\t\t\tisa = PBXFrameworksBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t}};
''')

# --- PBXGroup -------------------------------------------------------------------
children = ''.join(f'\t\t\t\t{ref(n)} /* {n} */,\n' for n in WIDGET_SOURCES)
shared = ''.join(f'\t\t\t\t{ref(n)} /* {n} */,\n' for n in SHARED_SOURCES)
insert_after('/* Begin PBXGroup section */\n', f'''\t\t{GRP} /* {NAME} */ = {{
\t\t\tisa = PBXGroup;
\t\t\tchildren = (
{children}\t\t\t\t{VG_STRINGS} /* Localizable.strings */,
\t\t\t\t{F_FONT} /* {FONT} */,
\t\t\t\t{F_PLIST} /* Info.plist */,
\t\t\t\t{F_ENT} /* {NAME}.entitlements */,
\t\t\t);
\t\t\tpath = {NAME};
\t\t\tsourceTree = "<group>";
\t\t}};
\t\t{GRP_SHARED} /* Shared */ = {{
\t\t\tisa = PBXGroup;
\t\t\tchildren = (
{shared}\t\t\t);
\t\t\tpath = Shared;
\t\t\tsourceTree = "<group>";
\t\t}};
''')
# main group
replace_once('''\t\t\t\t97C146F01CF9000F007C117D /* Runner */,
\t\t\t\t97C146EF1CF9000F007C117D /* Products */,''', f'''\t\t\t\t97C146F01CF9000F007C117D /* Runner */,
\t\t\t\t{GRP_SHARED} /* Shared */,
\t\t\t\t{GRP} /* {NAME} */,
\t\t\t\t97C146EF1CF9000F007C117D /* Products */,''')
# products group
replace_once('''\t\t\t\t331C8081294A63A400263BE5 /* RunnerTests.xctest */,
\t\t\t);
\t\t\tname = Products;''', f'''\t\t\t\t331C8081294A63A400263BE5 /* RunnerTests.xctest */,
\t\t\t\t{PROD} /* {NAME}.appex */,
\t\t\t);
\t\t\tname = Products;''')
# Runner group
runner = ''.join(f'\t\t\t\t{ref(n)} /* {n} */,\n' for n in RUNNER_SOURCES)
replace_once('''\t\t\t\t74858FAE1ED2DC5600515810 /* AppDelegate.swift */,
''', f'''\t\t\t\t74858FAE1ED2DC5600515810 /* AppDelegate.swift */,
{runner}\t\t\t\t{F_ENT_RUNNER} /* Runner.entitlements */,
''')

# --- PBXNativeTarget ------------------------------------------------------------
insert_after('/* Begin PBXNativeTarget section */\n', f'''\t\t{T} /* {NAME} */ = {{
\t\t\tisa = PBXNativeTarget;
\t\t\tbuildConfigurationList = {CFG_LIST} /* Build configuration list for PBXNativeTarget "{NAME}" */;
\t\t\tbuildPhases = (
\t\t\t\t{PH_SRC} /* Sources */,
\t\t\t\t{PH_FW} /* Frameworks */,
\t\t\t\t{PH_RES} /* Resources */,
\t\t\t);
\t\t\tbuildRules = (
\t\t\t);
\t\t\tdependencies = (
\t\t\t);
\t\t\tname = {NAME};
\t\t\tproductName = {NAME};
\t\t\tproductReference = {PROD} /* {NAME}.appex */;
\t\t\tproductType = "com.apple.product-type.app-extension";
\t\t}};
''')
# Runner: embed the extension before "Thin Binary", and depend on it
replace_once('''\t\t\t\t9705A1C41CF9048500538489 /* Embed Frameworks */,
\t\t\t\t3B06AD1E1E4923F5004D2608 /* Thin Binary */,''', f'''\t\t\t\t9705A1C41CF9048500538489 /* Embed Frameworks */,
\t\t\t\t{PH_EMBED} /* Embed Foundation Extensions */,
\t\t\t\t3B06AD1E1E4923F5004D2608 /* Thin Binary */,''')
replace_once('''\t\t\tdependencies = (
\t\t\t);
\t\t\tname = Runner;''', f'''\t\t\tdependencies = (
\t\t\t\t{DEP} /* PBXTargetDependency */,
\t\t\t);
\t\t\tname = Runner;''')

# --- PBXProject: TargetAttributes, regions, targets ------------------------------
old = f'''\t\t\t\t\t{RUNNER_T} = {{
\t\t\t\t\t\tCreatedOnToolsVersion = 7.3.1;
\t\t\t\t\t\tLastSwiftMigration = 1100;
\t\t\t\t\t}};'''
replace_once(old, old + f'''
\t\t\t\t\t{T} = {{
\t\t\t\t\t\tCreatedOnToolsVersion = 16.0;
\t\t\t\t\t}};''')
if '\t\t\t\tde,\n' not in s:
    replace_once('''\t\t\tknownRegions = (
\t\t\t\ten,
''', '''\t\t\tknownRegions = (
\t\t\t\ten,
\t\t\t\tde,
''')
replace_once('''\t\t\t\t331C8080294A63A400263BE5 /* RunnerTests */,
\t\t\t);
\t\t};
/* End PBXProject section */''', f'''\t\t\t\t331C8080294A63A400263BE5 /* RunnerTests */,
\t\t\t\t{T} /* {NAME} */,
\t\t\t);
\t\t}};
/* End PBXProject section */''')

# --- PBXResourcesBuildPhase -----------------------------------------------------
insert_after('/* Begin PBXResourcesBuildPhase section */\n', f'''\t\t{PH_RES} /* Resources */ = {{
\t\t\tisa = PBXResourcesBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
\t\t\t\t{B_STRINGS} /* Localizable.strings in Resources */,
\t\t\t\t{B_FONT} /* {FONT} in Resources */,
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t}};
''')

# --- PBXSourcesBuildPhase -------------------------------------------------------
widget_src = ''.join(f'\t\t\t\t{uid("build-widget-" + n)} /* {n} in Sources */,\n' for n in WIDGET_SOURCES + SHARED_SOURCES)
insert_after('/* Begin PBXSourcesBuildPhase section */\n', f'''\t\t{PH_SRC} /* Sources */ = {{
\t\t\tisa = PBXSourcesBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
{widget_src}\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t}};
''')
runner_src = ''.join(f'\t\t\t\t{uid("build-runner-" + n)} /* {n} in Sources */,\n' for n in RUNNER_SOURCES + SHARED_SOURCES)
replace_once('''\t\t\t\t74858FAF1ED2DC5600515810 /* AppDelegate.swift in Sources */,
''', f'''\t\t\t\t74858FAF1ED2DC5600515810 /* AppDelegate.swift in Sources */,
{runner_src}''')

# --- PBXTargetDependency --------------------------------------------------------
insert_after('/* Begin PBXTargetDependency section */\n', f'''\t\t{DEP} /* PBXTargetDependency */ = {{
\t\t\tisa = PBXTargetDependency;
\t\t\ttarget = {T} /* {NAME} */;
\t\t\ttargetProxy = {PROXY} /* PBXContainerItemProxy */;
\t\t}};
''')

# --- PBXVariantGroup ------------------------------------------------------------
langs = ''.join(f'\t\t\t\t{uid("strings-" + l)} /* {l} */,\n' for l in LANGS)
insert_after('/* Begin PBXVariantGroup section */\n', f'''\t\t{VG_STRINGS} /* Localizable.strings */ = {{
\t\t\tisa = PBXVariantGroup;
\t\t\tchildren = (
{langs}\t\t\t);
\t\t\tname = Localizable.strings;
\t\t\tsourceTree = "<group>";
\t\t}};
''')


# --- XCBuildConfiguration -------------------------------------------------------
# Version and build number follow the app: both come from Flutter's
# Generated.xcconfig (or from the command line of the release build).
def cfg(uid_, name, extra):
    return f'''\t\t{uid_} /* {name} */ = {{
\t\t\tisa = XCBuildConfiguration;
\t\t\tbaseConfigurationReference = {GENERATED_XCCONFIG} /* Generated.xcconfig */;
\t\t\tbuildSettings = {{
\t\t\t\tAPPLICATION_EXTENSION_API_ONLY = YES;
\t\t\t\tCLANG_ENABLE_MODULES = YES;
\t\t\t\tCODE_SIGN_ENTITLEMENTS = {NAME}/{NAME}.entitlements;
\t\t\t\tCODE_SIGN_STYLE = Automatic;
\t\t\t\tCURRENT_PROJECT_VERSION = "$(FLUTTER_BUILD_NUMBER)";
\t\t\t\tDEVELOPMENT_TEAM = {TEAM};
\t\t\t\tGENERATE_INFOPLIST_FILE = YES;
\t\t\t\tINFOPLIST_FILE = {NAME}/Info.plist;
\t\t\t\tINFOPLIST_KEY_CFBundleDisplayName = Pixi;
\t\t\t\tINFOPLIST_KEY_NSHumanReadableCopyright = "";
\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = {DEPLOYMENT_TARGET};
\t\t\t\tLD_RUNPATH_SEARCH_PATHS = (
\t\t\t\t\t"$(inherited)",
\t\t\t\t\t"@executable_path/Frameworks",
\t\t\t\t\t"@executable_path/../../Frameworks",
\t\t\t\t);
\t\t\t\tMARKETING_VERSION = "$(FLUTTER_BUILD_NAME)";
\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = {BUNDLE_ID};
\t\t\t\tPRODUCT_NAME = "$(TARGET_NAME)";
\t\t\t\tSKIP_INSTALL = YES;
\t\t\t\tSWIFT_EMIT_LOC_STRINGS = YES;
\t\t\t\tSWIFT_VERSION = 5.0;
\t\t\t\tTARGETED_DEVICE_FAMILY = 1;
{extra}\t\t\t}};
\t\t\tname = {name};
\t\t}};
'''


debug_extra = '''\t\t\t\tDEBUG_INFORMATION_FORMAT = dwarf;
\t\t\t\tSWIFT_ACTIVE_COMPILATION_CONDITIONS = "DEBUG $(inherited)";
\t\t\t\tSWIFT_OPTIMIZATION_LEVEL = "-Onone";
'''
release_extra = '''\t\t\t\tSWIFT_COMPILATION_MODE = wholemodule;
\t\t\t\tSWIFT_OPTIMIZATION_LEVEL = "-O";
'''
insert_after('/* Begin XCBuildConfiguration section */\n',
             cfg(CFG_D, 'Debug', debug_extra) + cfg(CFG_R, 'Release', release_extra) + cfg(CFG_P, 'Profile', release_extra))

# the app's entitlements, in all three configurations
marker = '\t\t\t\tINFOPLIST_FILE = Runner/Info.plist;\n'
assert s.count(marker) == 3, s.count(marker)
if 'CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements;' not in s:
    s = s.replace(marker, '\t\t\t\tCODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements;\n' + marker)

# --- XCConfigurationList --------------------------------------------------------
insert_after('/* Begin XCConfigurationList section */\n', f'''\t\t{CFG_LIST} /* Build configuration list for PBXNativeTarget "{NAME}" */ = {{
\t\t\tisa = XCConfigurationList;
\t\t\tbuildConfigurations = (
\t\t\t\t{CFG_D} /* Debug */,
\t\t\t\t{CFG_R} /* Release */,
\t\t\t\t{CFG_P} /* Profile */,
\t\t\t);
\t\t\tdefaultConfigurationIsVisible = 0;
\t\t\tdefaultConfigurationName = Release;
\t\t}};
''')

open(P, 'w').write(s)
print('project: added target', NAME, T)
