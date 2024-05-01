#!/bin/bash
pylint site_feasibility_ingest
mypy site_feasibility_ingest
bandit site_feasibility_ingest -r -c pyproject.toml