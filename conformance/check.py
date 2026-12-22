"""Verify portable Gherkin, or compare a binding to this committed suite."""
import argparse
from hashlib import sha256
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).resolve().parents[1]
KIT = ROOT / 'conformance/kit'


def read_kit(folder):
    files = {}
    declared = []
    for path in sorted(folder.iterdir()):
        if path.is_symlink() or not path.is_file() or not (
            path.name == 'required.txt' or re.fullmatch(r'[a-z0-9_-]+\.feature', path.name)
        ):
            raise ValueError(f'Unexpected kit entry {path}')
        data = path.read_bytes()
        files[path.name] = data
        if path.suffix != '.feature':
            continue
        pending = []
        count = 0
        feature = False
        for line in data.decode('utf-8').splitlines():
            line = line.strip()
            if not line or line.startswith('#'):
                continue
            if line.startswith('Feature:') and not feature:
                feature = True
            elif line.startswith('@') and (feature or '@case.' not in line):
                pending.extend(t for t in line.split() if t.startswith('@case.'))
            elif line.startswith('Scenario:') and feature and line[9:].strip():
                if len(pending) != 1 or not re.fullmatch(r'@case\.[a-z0-9.-]+', pending[0]):
                    raise ValueError(f'{path.name}: expected one case ID for {line}')
                declared.extend(pending)
                pending.clear()
                count += 1
            elif pending or not count or not line.startswith(
                ('Given ', 'When ', 'Then ', 'And ', 'But ', '|')
            ):
                raise ValueError(f'{path.name}: unsupported portable syntax {line}')
        if pending or not count:
            raise ValueError(f'{path.name}: missing scenario')
    required = files.get('required.txt', b'').decode('utf-8').splitlines()
    if not required or sorted(set(required)) != required or sorted(declared) != required:
        raise ValueError('Expected one scenario for each sorted, distinct required ID')
    return files


def lock(files, revision):
    digest = sha256()
    for name, data in sorted(files.items()):
        digest.update(name.encode() + b'\0' + sha256(data).digest())
    return f'{revision}\n{digest.hexdigest()}\n'.encode()


def compare(files, pin, folder, pin_file):
    if pin_file.read_bytes() != pin:
        raise ValueError(f'Suite revision or kit digest differs at {pin_file}')
    names = {p.name for p in folder.glob('*.feature')} | {'required.txt'}
    if names != set(files):
        raise ValueError(f'Feature inventory differs at {folder}')
    for name, expected in files.items():
        path = folder / name
        if path.is_symlink() or path.read_bytes() != expected:
            raise ValueError(f'Fixture differs at {path}')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--moonbit', type=Path)
    parser.add_argument('--scala', type=Path)
    parser.add_argument('--lock', action='store_true', help='print the two-line binding pin')
    args = parser.parse_args()
    files = read_kit(KIT)
    if args.lock or args.moonbit or args.scala:
        def git(*args):
            return subprocess.check_output(['git', '--no-replace-objects', *args], cwd=ROOT)
        revision = git('rev-parse', 'HEAD').decode().strip()
        names = git('ls-tree', '--name-only', revision + ':conformance/kit').decode().splitlines()
        if sorted(files) != names or any(
            git('show', f'{revision}:conformance/kit/{name}') != files[name] for name in names
        ):
            raise ValueError('Commit the kit before exporting or comparing a pin')
        pin = lock(files, revision)
        if args.moonbit:
            folder = args.moonbit / 'tests/scala-reference'
            compare(files, pin, folder, folder / 'suite.lock')
        if args.scala:
            compare(files, pin, args.scala / 'modules/acceptance/src/test/resources/features/tck',
                    args.scala / 'conformance/suite.lock')
        if args.lock:
            print(pin.decode(), end='')
            return
    print(len(files['required.txt'].splitlines()), 'shared cases verified')


if __name__ == '__main__':
    main()
