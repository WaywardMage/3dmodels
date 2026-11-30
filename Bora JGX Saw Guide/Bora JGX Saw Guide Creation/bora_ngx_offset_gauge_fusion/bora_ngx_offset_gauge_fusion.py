"""Fusion entry point that loads the Bora NGX gauge sketch generator."""

import importlib.util
import os


_generator_path = os.path.normpath(os.path.join(
    os.path.dirname(__file__), '..', '..', 'bora_ngx_offset_gauge_fusion.py'
))
_spec = importlib.util.spec_from_file_location('bora_ngx_offset_gauge_generator', _generator_path)
_generator = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(_generator)


def run(context):
    _generator.run(context)
