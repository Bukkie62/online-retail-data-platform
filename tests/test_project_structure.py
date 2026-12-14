
from pathlib import Path


def test_required_project_directories_exist():
    """Check that the main project directories exist."""
    project_root = Path(__file__).resolve().parent.parent

    required_directories = [
        "src",
        "dbt",
        "docs",
        "sql",
        "data",
    ]

    for directory in required_directories:
        assert (project_root / directory).is_dir()
