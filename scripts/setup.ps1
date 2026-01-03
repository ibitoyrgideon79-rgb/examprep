<#
Setup script for Windows PowerShell

This will:
- verify `python --version` is Python 3.12.x
- create a `.venv` virtual environment in the project root
- upgrade `pip` inside the venv
- install dependencies from `requirements-pinned.txt` (if present and accepted) or `requirements.txt`

Run from the project root (where this repo's `requirements.txt` lives):
.
    .\scripts\setup.ps1

#>

Write-Host "Running project setup..."

try {
    $pyver = & python --version 2>&1
} catch {
    Write-Error "Python not found in PATH. Install Python 3.12 and ensure 'python' is on PATH."
    exit 1
}

if ($pyver -notlike "Python 3.12*") {
    Write-Warning "Detected Python version: $pyver"
    Write-Error "This project targets Python 3.12. Please install Python 3.12 and retry."
    exit 2
}

Write-Host "Creating virtual environment .venv..."
& python -m venv .venv

$venvPython = Join-Path -Path (Resolve-Path .venv) -ChildPath "Scripts\python.exe"
if (-not (Test-Path $venvPython)) {
    Write-Error "Virtual environment creation failed or path not found: $venvPython"
    exit 3
}

Write-Host "Upgrading pip inside venv..."
& $venvPython -m pip install --upgrade pip

# Choose requirements file
$reqFile = "requirements.txt"
if (Test-Path "requirements-pinned.txt") {
    $usePinned = Read-Host "Found requirements-pinned.txt — use pinned versions? (y/n)"
    if ($usePinned -eq 'y') { $reqFile = "requirements-pinned.txt" }
}

Write-Host "Installing dependencies from $reqFile..."
& $venvPython -m pip install -r $reqFile

# Optionally generate a pinned requirements file
$genPinned = Read-Host "Generate pinned requirements file (requirements-pinned.txt)? (y/n)"
if ($genPinned -eq 'y') {
    Write-Host "Generating requirements-pinned.txt from venv pip freeze..."
    & $venvPython -m pip freeze | Out-File -Encoding utf8 "requirements-pinned.txt"
    Write-Host "Wrote requirements-pinned.txt"
}

Write-Host "Installation finished. Next steps:"
Write-Host "  .\.venv\Scripts\Activate.ps1    # activate the venv in this shell"
Write-Host "  python src\manage.py migrate"
Write-Host "  python src\manage.py createsuperuser"
Write-Host "  python src\manage.py runserver"

Write-Host "If you plan to work on frontend assets (Tailwind), run:"
Write-Host "  cd src\theme\static_src; npm install; npm run build"

exit 0
