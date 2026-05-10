$ErrorActionPreference = "Stop"

$repoName = "kleinrechnung-pro"
$owner = "monst"
$remoteUrl = "https://github.com/$owner/$repoName.git"

Write-Host "Ziel-URL nach Deployment:"
Write-Host "https://$owner.github.io/$repoName/privacy.html"
Write-Host ""

if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    throw "GitHub CLI fehlt. Bitte GitHub CLI installieren oder manuell hochladen."
}

$auth = gh auth status 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "GitHub CLI ist noch nicht eingeloggt."
    Write-Host "Starte Login..."
    gh auth login
}

if (-not (Test-Path -LiteralPath ".git")) {
    git init
    git branch -M main
}

git add .
git commit -m "Add KleinRechnung Pro privacy policy" 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Kein neuer Commit nötig oder Commit existiert bereits."
}

$exists = gh repo view "$owner/$repoName" 2>$null
if ($LASTEXITCODE -ne 0) {
    gh repo create "$owner/$repoName" --public --source . --remote origin --push
} else {
    git remote remove origin 2>$null
    git remote add origin $remoteUrl
    git push -u origin main
}

gh api -X POST "repos/$owner/$repoName/pages" -f source.branch=main -f source.path="/" 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "GitHub Pages war vermutlich bereits aktiv oder muss einmalig in GitHub Settings > Pages aktiviert werden."
}

Write-Host ""
Write-Host "Fertig. Prüfe in 1-3 Minuten:"
Write-Host "https://$owner.github.io/$repoName/privacy.html"
