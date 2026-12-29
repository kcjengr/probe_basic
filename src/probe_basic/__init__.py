import os
# Force PySide6 before any Qt-touching import (qtpy defaults to PyQt5 if both are installed)
os.environ.setdefault('QT_API', 'pyside6')
# Force OpenGL RHI backend for Qt Quick before any Qt context is created.
# Without this Qt6 defaults to Vulkan/Metal which causes a black screen +
# white triangle error indicator when those backends are unavailable.
os.environ.setdefault('QSG_RHI_BACKEND', 'opengl')

def _get_version():
    """Return the version number shown in the About window.

    Run from a git checkout, the number comes from git: the one stored when the
    checkout was installed does not change when it is updated. An installed
    package has no checkout around it and uses the number of the package.
    """
    import re
    import subprocess
    from importlib.metadata import version, PackageNotFoundError

    checkout = os.path.realpath(__file__)
    for _ in range(3):
        checkout = os.path.dirname(checkout)

    if os.path.exists(os.path.join(checkout, '.git')):
        try:
            described = subprocess.run(
                ['git', 'describe', '--tags', '--long',
                 '--match', 'v[0-9]*', '--match', '[0-9]*'],
                cwd=checkout, capture_output=True, text=True, timeout=5, check=True).stdout
        except (OSError, subprocess.SubprocessError):
            return "0.0.0+unknown"
        # release tag, changes since then, commit: v1.0.4-19-g4d5b6ebc
        parts = re.match(r'v?(\d+\.\d+\.\d+)\S*?-(\d+)-g(\w+)$', described.strip())
        if parts is None:
            return "0.0.0+unknown"
        base, distance, commit = parts.groups()
        return base if distance == '0' else f"{base}+{distance}.g{commit}"

    try:
        return version("probe-basic")
    except PackageNotFoundError:
        return "0.0.0+unknown"


__version__ = _get_version()

import qtpyvcp

# Register Qt resources early so icons are available during plugin init.
from . import probe_basic_rc  # noqa: F401

VCP_DIR = os.path.realpath(os.path.dirname(__file__))
VCP_CONFIG_FILE = os.path.join(VCP_DIR, 'probe_basic.yml')


def main(opts=None):

    # Must be called BEFORE QApplication is created.
    # Qt6 defaults to RHI/Vulkan which causes a black screen + white triangle
    # on systems that don't have Vulkan; force OpenGL instead.
    try:
        from PySide6.QtQuick import QQuickWindow, QSGRendererInterface
        QQuickWindow.setGraphicsApi(QSGRendererInterface.GraphicsApi.OpenGL)
    except Exception as _e:
        import sys
        print(f"[probe_basic] WARNING: could not set OpenGL graphics API: {_e}", file=sys.stderr)

    if opts is None:
        from qtpyvcp.utilities.opt_parser import parse_opts
        opts = parse_opts(vcp_cmd='probe_basic',
                          vcp_name='Probe Basic',
                          vcp_version=__version__)

    qtpyvcp.run_vcp(opts, VCP_CONFIG_FILE)


if __name__ == '__main__':
    main()
