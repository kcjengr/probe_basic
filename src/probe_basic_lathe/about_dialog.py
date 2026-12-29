#!/usr/bin/env python
# -*- coding: utf-8 -*-

import linuxcnc
from PySide6 import QtWidgets

try:
    # Try to get version from package metadata (for installed packages)
    from importlib.metadata import version, PackageNotFoundError
    try:
        __version__ = version("probe-basic")
        # If version is placeholder (editable install), use git version
        if __version__ in ("0.0", "0.0.0"):
            raise PackageNotFoundError
    except PackageNotFoundError:
        # Fall back to dunamai for development installations
        try:
            from dunamai import Version
            from pathlib import Path
            module_dir = Path(__file__).parent.parent.parent
            git_version = Version.from_git(path=module_dir, pattern=r"^v?(?P<base>\d+\.\d+\.\d+)")
            if git_version.distance > 0:
                __version__ = f"{git_version.base}+{git_version.distance}.g{git_version.commit}"
            else:
                __version__ = git_version.base
        except Exception:
            __version__ = "Unknown"
except ImportError:
    # Python < 3.8 fallback
    try:
        from dunamai import Version
        from pathlib import Path
        module_dir = Path(__file__).parent.parent.parent
        git_version = Version.from_git(path=module_dir, pattern=r"^v?(?P<base>\d+\.\d+\.\d+)")
        if git_version.distance > 0:
            __version__ = f"{git_version.base}+{git_version.distance}.g{git_version.commit}"
        else:
            __version__ = git_version.base
    except Exception:
        __version__ = "Unknown"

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
