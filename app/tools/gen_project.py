#!/usr/bin/env python3
"""Regenerate the MeesterSchrift.xcodeproj (minimal hand-rolled project file).

Usage: python3 app/tools/gen_project.py
Edit swift_files / resource_files below when adding files.
"""
import hashlib
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PROJ = os.path.join(ROOT, "MeesterSchrift.xcodeproj")


def uuid(name: str) -> str:
    return hashlib.sha1(name.encode()).hexdigest()[:24].upper()


swift_files = [
    "MeesterSchriftApp.swift",
    "Models/AppStore.swift",
    "Data/StrokeData.swift",
    "Data/Words.swift",
    "Tracing/TracingEngine.swift",
    "Audio/SpeechService.swift",
    "Views/RootView.swift",
    "Views/OnboardingView.swift",
    "Views/ParentGateView.swift",
    "Views/ProfilePickerView.swift",
    "Views/HomeView.swift",
    "Views/TraceExerciseView.swift",
    "Views/LetterCanvasView.swift",
    "Views/CompanionView.swift",
    "Views/StickerAlbumView.swift",
    "Views/SettingsView.swift",
]
resource_files = ["Data/Letters.json", "Assets.xcassets"]

u = {}
for f in swift_files + resource_files:
    u[("fileref", f)] = uuid("fileref:" + f)
    u[("buildfile", f)] = uuid("buildfile:" + f)
u["app_fileref"] = uuid("fileref:MeesterSchrift.app")
u["group_main"] = uuid("group:main")
u["group_src"] = uuid("group:MeesterSchrift")
u["group_products"] = uuid("group:Products")
u["target"] = uuid("target:MeesterSchrift")
u["sources_phase"] = uuid("phase:sources")
u["resources_phase"] = uuid("phase:resources")
u["frameworks_phase"] = uuid("phase:frameworks")
u["configlist_proj"] = uuid("configlist:project")
u["configlist_target"] = uuid("configlist:target")
u["config_proj_debug"] = uuid("config:project:Debug")
u["config_proj_release"] = uuid("config:project:Release")
u["config_tgt_debug"] = uuid("config:target:Debug")
u["config_tgt_release"] = uuid("config:target:Release")
u["project"] = uuid("project")

lines = []
lines.append("// !$*UTF8*$!")
lines.append("{")
lines.append("\tarchiveVersion = 1;")
lines.append("\tclasses = {")
lines.append("\t};")
lines.append("\tobjectVersion = 56;")
lines.append("\tobjects = {")
lines.append("")

lines.append("/* Begin PBXBuildFile section */")
for f in swift_files:
    lines.append(f'\t\t{u[("buildfile", f)]} /* {os.path.basename(f)} in Sources */ = {{isa = PBXBuildFile; fileRef = {u[("fileref", f)]} /* {os.path.basename(f)} */; }};')
for f in resource_files:
    lines.append(f'\t\t{u[("buildfile", f)]} /* {os.path.basename(f)} in Resources */ = {{isa = PBXBuildFile; fileRef = {u[("fileref", f)]} /* {os.path.basename(f)} */; }};')
lines.append("/* End PBXBuildFile section */")
lines.append("")

lines.append("/* Begin PBXFileReference section */")
lines.append(f'\t\t{u["app_fileref"]} /* MeesterSchrift.app */ = {{isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = MeesterSchrift.app; sourceTree = BUILT_PRODUCTS_DIR; }};')
for f in swift_files:
    lines.append(f'\t\t{u[("fileref", f)]} /* {os.path.basename(f)} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = "{f}"; sourceTree = "<group>"; }};')
for f in resource_files:
    if f.endswith("xcassets"):
        lines.append(f'\t\t{u[("fileref", f)]} /* Assets.xcassets */ = {{isa = PBXFileReference; lastKnownFileType = folder.assetcatalog; path = Assets.xcassets; sourceTree = "<group>"; }};')
    else:
        lines.append(f'\t\t{u[("fileref", f)]} /* Letters.json */ = {{isa = PBXFileReference; lastKnownFileType = text.json; path = "{f}"; sourceTree = "<group>"; }};')
lines.append("/* End PBXFileReference section */")
lines.append("")

lines.append("/* Begin PBXFrameworksBuildPhase section */")
lines.append(f'\t\t{u["frameworks_phase"]} /* Frameworks */ = {{')
lines.append("\t\t\tisa = PBXFrameworksBuildPhase;")
lines.append("\t\t\tbuildActionMask = 2147483647;")
lines.append("\t\t\tfiles = (")
lines.append("\t\t\t);")
lines.append("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
lines.append("\t\t};")
lines.append("/* End PBXFrameworksBuildPhase section */")
lines.append("")

lines.append("/* Begin PBXGroup section */")
src_children = "\n".join(f'\t\t\t\t{u[("fileref", f)]} /* {os.path.basename(f)} */,' for f in swift_files)
res_children = "\n".join(f'\t\t\t\t{u[("fileref", f)]} /* {os.path.basename(f)} */,' for f in resource_files)
lines.append(f'\t\t{u["group_main"]} = {{')
lines.append("\t\t\tisa = PBXGroup;")
lines.append("\t\t\tchildren = (")
lines.append(f'\t\t\t\t{u["group_src"]} /* MeesterSchrift */,')
lines.append(f'\t\t\t\t{u["group_products"]} /* Products */,')
lines.append("\t\t\t);")
lines.append('\t\t\tsourceTree = "<group>";')
lines.append("\t\t};")
lines.append(f'\t\t{u["group_src"]} /* MeesterSchrift */ = {{')
lines.append("\t\t\tisa = PBXGroup;")
lines.append("\t\t\tchildren = (")
lines.append(src_children)
lines.append(res_children)
lines.append("\t\t\t);")
lines.append('\t\t\tpath = MeesterSchrift;')
lines.append('\t\t\tsourceTree = "<group>";')
lines.append("\t\t};")
lines.append(f'\t\t{u["group_products"]} /* Products */ = {{')
lines.append("\t\t\tisa = PBXGroup;")
lines.append("\t\t\tchildren = (")
lines.append(f'\t\t\t\t{u["app_fileref"]} /* MeesterSchrift.app */,')
lines.append("\t\t\t);")
lines.append('\t\t\tname = Products;')
lines.append('\t\t\tsourceTree = "<group>";')
lines.append("\t\t};")
lines.append("/* End PBXGroup section */")
lines.append("")

lines.append("/* Begin PBXNativeTarget section */")
lines.append(f'\t\t{u["target"]} /* MeesterSchrift */ = {{')
lines.append("\t\t\tisa = PBXNativeTarget;")
lines.append(f'\t\t\tbuildConfigurationList = {u["configlist_target"]} /* Build configuration list for PBXNativeTarget "MeesterSchrift" */;')
lines.append("\t\t\tbuildPhases = (")
lines.append(f'\t\t\t\t{u["sources_phase"]} /* Sources */,')
lines.append(f'\t\t\t\t{u["resources_phase"]} /* Resources */,')
lines.append(f'\t\t\t\t{u["frameworks_phase"]} /* Frameworks */,')
lines.append("\t\t\t);")
lines.append("\t\t\tbuildRules = (")
lines.append("\t\t\t);")
lines.append("\t\t\tdependencies = (")
lines.append("\t\t\t);")
lines.append("\t\t\tname = MeesterSchrift;")
lines.append("\t\t\tproductName = MeesterSchrift;")
lines.append(f'\t\t\tproductReference = {u["app_fileref"]} /* MeesterSchrift.app */;')
lines.append('\t\t\tproductType = "com.apple.product-type.application";')
lines.append("\t\t};")
lines.append("/* End PBXNativeTarget section */")
lines.append("")

lines.append("/* Begin PBXProject section */")
lines.append(f'\t\t{u["project"]} /* Project object */ = {{')
lines.append("\t\t\tisa = PBXProject;")
lines.append("\t\t\tattributes = {")
lines.append("\t\t\t\tLastSwiftUpdateCheck = 2600;")
lines.append("\t\t\t\tLastUpgradeCheck = 2600;")
lines.append("\t\t\t\tTargetAttributes = {")
lines.append(f'\t\t\t\t\t{u["target"]} = {{')
lines.append("\t\t\t\t\t\tCreatedOnToolsVersion = 26.0;")
lines.append("\t\t\t\t\t};")
lines.append("\t\t\t\t};")
lines.append("\t\t\t};")
lines.append(f'\t\t\tbuildConfigurationList = {u["configlist_proj"]} /* Build configuration list for PBXProject */;')
lines.append('\t\t\tcompatibilityVersion = "Xcode 14.0";')
lines.append("\t\t\tdevelopmentRegion = en;")
lines.append("\t\t\thasScannedForEncodings = 0;")
lines.append(f'\t\t\tmainGroup = {u["group_main"]};')
lines.append(f'\t\t\tproductRefGroup = {u["group_products"]} /* Products */;')
lines.append('\t\t\tprojectDirPath = "";')
lines.append('\t\t\tprojectRoot = "";')
lines.append("\t\t\ttargets = (")
lines.append(f'\t\t\t\t{u["target"]} /* MeesterSchrift */,')
lines.append("\t\t\t);")
lines.append("\t\t};")
lines.append("/* End PBXProject section */")
lines.append("")

lines.append("/* Begin PBXResourcesBuildPhase section */")
lines.append(f'\t\t{u["resources_phase"]} /* Resources */ = {{')
lines.append("\t\t\tisa = PBXResourcesBuildPhase;")
lines.append("\t\t\tbuildActionMask = 2147483647;")
lines.append("\t\t\tfiles = (")
for f in resource_files:
    lines.append(f'\t\t\t\t{u[("buildfile", f)]} /* {os.path.basename(f)} in Resources */,')
lines.append("\t\t\t);")
lines.append("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
lines.append("\t\t};")
lines.append("/* End PBXResourcesBuildPhase section */")
lines.append("")

lines.append("/* Begin PBXSourcesBuildPhase section */")
lines.append(f'\t\t{u["sources_phase"]} /* Sources */ = {{')
lines.append("\t\t\tisa = PBXSourcesBuildPhase;")
lines.append("\t\t\tbuildActionMask = 2147483647;")
lines.append("\t\t\tfiles = (")
for f in swift_files:
    lines.append(f'\t\t\t\t{u[("buildfile", f)]} /* {os.path.basename(f)} in Sources */,')
lines.append("\t\t\t);")
lines.append("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
lines.append("\t\t};")
lines.append("/* End PBXSourcesBuildPhase section */")
lines.append("")


def build_config(uid, name, settings):
    s = f'\t\t{uid} /* {name} */ = {{\n\t\t\tisa = XCBuildConfiguration;\n\t\t\tbuildSettings = {{\n'
    for k, v in settings:
        s += f'\t\t\t\t{k} = {v};\n'
    s += "\t\t\t};\n\t\t\tname = %s;\n\t\t};" % name
    return s


proj_common = [
    ("ALWAYS_SEARCH_USER_PATHS", "NO"),
    ("CLANG_ENABLE_MODULES", "YES"),
    ("CLANG_ENABLE_OBJC_ARC", "YES"),
    ("COPY_PHASE_STRIP", "NO"),
    ("ENABLE_STRICT_OBJC_MSGSEND", "YES"),
    ("GCC_C_LANGUAGE_STANDARD", "gnu11"),
    ("GCC_DYNAMIC_NO_PIC", "NO"),
    ("GCC_OPTIMIZATION_LEVEL", "0"),
    ("IPHONEOS_DEPLOYMENT_TARGET", "17.0"),
    ("MTL_FAST_MATH", "YES"),
    ("ONLY_ACTIVE_ARCH", "YES"),
    ("SDKROOT", "iphoneos"),
    ("SWIFT_ACTIVE_COMPILATION_CONDITIONS", '"DEBUG $(inherited)"'),
    ("SWIFT_OPTIMIZATION_LEVEL", "-Onone"),
]
proj_release = [
    ("ALWAYS_SEARCH_USER_PATHS", "NO"),
    ("CLANG_ENABLE_OBJC_ARC", "YES"),
    ("COPY_PHASE_STRIP", "YES"),
    ("DEBUG_INFORMATION_FORMAT", '"dwarf-with-dsym"'),
    ("ENABLE_NS_ASSERTIONS", "NO"),
    ("IPHONEOS_DEPLOYMENT_TARGET", "17.0"),
    ("SDKROOT", "iphoneos"),
    ("SWIFT_COMPILATION_MODE", "wholemodule"),
    ("SWIFT_OPTIMIZATION_LEVEL", "-O"),
    ("VALIDATE_PRODUCT", "YES"),
]
tgt_common = [
    ("ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS", "YES"),
    ("CODE_SIGN_STYLE", "Automatic"),
    ("CURRENT_PROJECT_VERSION", "1"),
    ("INFOPLIST_FILE", "MeesterSchrift/Info.plist"),
    ("MARKETING_VERSION", "1.0"),
    ("PRODUCT_BUNDLE_IDENTIFIER", "com.mmeister.MeesterSchrift"),
    ("PRODUCT_NAME", '"$(TARGET_NAME)"'),
    ("SWIFT_EMIT_LOC_STRINGS", "NO"),
    ("SWIFT_VERSION", "5.0"),
    ("TARGETED_DEVICE_FAMILY", "2"),
]
tgt_debug = tgt_common + [
    ("SWIFT_OPTIMIZATION_LEVEL", "-Onone"),
    ("ENABLE_TESTABILITY", "YES"),
    ("SWIFT_ACTIVE_COMPILATION_CONDITIONS", '"DEBUG $(inherited)"'),
    ("CODE_SIGN_IDENTITY", '"-"'),
    ("CODE_SIGNING_REQUIRED", "NO"),
    ("CODE_SIGNING_ALLOWED", "NO"),
]
tgt_release = tgt_common + [("SWIFT_OPTIMIZATION_LEVEL", "-O"), ("VALIDATE_PRODUCT", "YES")]

lines.append("/* Begin XCBuildConfiguration section */")
lines.append(build_config(u["config_proj_debug"], "Debug", proj_common))
lines.append(build_config(u["config_proj_release"], "Release", proj_release))
lines.append(build_config(u["config_tgt_debug"], "Debug", tgt_debug))
lines.append(build_config(u["config_tgt_release"], "Release", tgt_release))
lines.append("/* End XCBuildConfiguration section */")
lines.append("")

lines.append("/* Begin XCConfigurationList section */")
lines.append(f'\t\t{u["configlist_proj"]} /* Build configuration list for PBXProject */ = {{')
lines.append("\t\t\tisa = XCConfigurationList;")
lines.append("\t\t\tbuildConfigurations = (")
lines.append(f'\t\t\t\t{u["config_proj_debug"]} /* Debug */,')
lines.append(f'\t\t\t\t{u["config_proj_release"]} /* Release */,')
lines.append("\t\t\t);")
lines.append("\t\t\tdefaultConfigurationIsVisible = 0;")
lines.append("\t\t\tdefaultConfigurationName = Release;")
lines.append("\t\t};")
lines.append(f'\t\t{u["configlist_target"]} /* Build configuration list for PBXNativeTarget "MeesterSchrift" */ = {{')
lines.append("\t\t\tisa = XCConfigurationList;")
lines.append("\t\t\tbuildConfigurations = (")
lines.append(f'\t\t\t\t{u["config_tgt_debug"]} /* Debug */,')
lines.append(f'\t\t\t\t{u["config_tgt_release"]} /* Release */,')
lines.append("\t\t\t);")
lines.append("\t\t\tdefaultConfigurationIsVisible = 0;")
lines.append("\t\t\tdefaultConfigurationName = Release;")
lines.append("\t\t};")
lines.append("/* End XCConfigurationList section */")
lines.append("\t};")
lines.append(f'\trootObject = {u["project"]} /* Project object */;')
lines.append("}")

os.makedirs(PROJ, exist_ok=True)
with open(os.path.join(PROJ, "project.pbxproj"), "w") as fh:
    fh.write("\n".join(lines) + "\n")

# NOTE: no shared scheme is generated on purpose — Xcode 27's xcodebuild crashes
# unarchiving hand-written BuildableProductRunnable XML. Build with -target instead:
#   xcodebuild -project MeesterSchrift.xcodeproj -target MeesterSchrift -destination 'platform=iOS Simulator,name=iPad Pro 13-inch (M5)' build

print("project written to", PROJ)
