import json

from setuptools import setup

# pyproject.toml cannot read JSON, so the version is taken from the profile definition here
with open("profile_definition.json", "r", encoding="utf-8") as f:
    setup(version=json.load(f)["metadata"]["version"])
