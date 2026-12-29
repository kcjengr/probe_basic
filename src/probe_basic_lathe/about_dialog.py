#!/usr/bin/env python
# -*- coding: utf-8 -*-

import os

import linuxcnc
from PySide6 import QtWidgets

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

from . import about_ui


class AboutDialog(QtWidgets.QDialog):
    """Custom About dialog with version information."""
    
    def __init__(self, parent=None, ui_file=None, **kwargs):
        super(AboutDialog, self).__init__(parent)
        self.ui = about_ui.Ui_Dialog()
        self.ui.setupUi(self)
        
        # Update label with version information
        version_text = (
            f"<html><head/><body><p align=\"center\">"
            f"<span style=\" font-weight:600;\">ProbeBasic Lathe</span><br/>"
            f"Version: {__version__}<br/>"
            f"LinuxCNC version: {linuxcnc.version}<br/>"
            f"https://kcjengr.github.io/probe_basic/"
            f"</p></body></html>"
        )
        self.ui.label.setText(version_text)
