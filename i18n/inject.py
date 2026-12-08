#!/usr/bin/env python3
"""Add LC_LOAD_DYLIB for the translation dylib to an app bundle's Mach-O.

Usage: inject.py <path to Nyxian.app> <path to libnxzh.dylib>
"""
import os
import plistlib
import shutil
import sys

DYLIB_NAME = 'libnxzh.dylib'
INSTALL_NAME = '@executable_path/Frameworks/' + DYLIB_NAME


def executable_name(app_dir):
    info = os.path.join(app_dir, 'Info.plist')
    if os.path.exists(info):
        with open(info, 'rb') as handle:
            try:
                payload = plistlib.load(handle)
                name = payload.get('CFBundleExecutable')
                if name:
                    return name
            except Exception:  # noqa: BLE001 - binary plists still load, this is a fallback
                pass
    for entry in os.listdir(app_dir):
        candidate = os.path.join(app_dir, entry)
        if os.path.isfile(candidate) and not entry.endswith(('.plist', '.png', '.dylib')):
            return entry
    raise SystemExit('cannot find the app executable in %s' % app_dir)


def main():
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    app_dir, dylib_path = sys.argv[1], sys.argv[2]

    import lief

    frameworks = os.path.join(app_dir, 'Frameworks')
    os.makedirs(frameworks, exist_ok=True)
    target = os.path.join(frameworks, DYLIB_NAME)
    shutil.copyfile(dylib_path, target)
    print('copied %s -> %s (%d bytes)' % (dylib_path, target, os.path.getsize(target)))

    executable = os.path.join(app_dir, executable_name(app_dir))
    fat = lief.MachO.parse(executable)
    slices = 0
    for index in range(len(fat)):
        binary = fat.at(index)
        if binary is None:
            continue
        existing = [c.name for c in binary.commands if isinstance(c, lief.MachO.DylibCommand)]
        if INSTALL_NAME in existing:
            print('slice %d already links %s' % (index, INSTALL_NAME))
            continue
        command = binary.add_library(INSTALL_NAME)
        if command is None:
            raise SystemExit('lief refused to add the load command to slice %d' % index)
        slices += 1
        print('slice %d: %s added, %d commands now' % (index, INSTALL_NAME, len(binary.commands)))
    if slices == 0:
        raise SystemExit('nothing injected')
    fat.write(executable)
    print('wrote %s (%d bytes, %d slice(s) patched)' % (executable, os.path.getsize(executable), slices))


if __name__ == '__main__':
    main()
