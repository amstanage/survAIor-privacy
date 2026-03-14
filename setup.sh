#!/bin/bash
# Run this script once to create the GitHub repo and publish the privacy policy.
# Usage: bash setup.sh YOUR_GITHUB_TOKEN

TOKEN=$1
if [ -z "$TOKEN" ]; then
    echo "Usage: bash setup.sh YOUR_GITHUB_TOKEN"
    echo "Create a token at: https://github.com/settings/tokens/new"
    echo "Required scopes: repo (or public_repo)"
    exit 1
fi

GITHUB_USER="amstanage"
REPO_NAME="survAIor-privacy"

echo "Creating repository..."
curl -s -X POST \
  -H "Authorization: token $TOKEN" \
  -H "Accept: application/vnd.github+json" \
  https://api.github.com/user/repos \
  -d "{\"name\":\"$REPO_NAME\",\"description\":\"Privacy Policy for the survAIor iOS app\",\"homepage\":\"https://$GITHUB_USER.github.io/$REPO_NAME\",\"public\":true,\"auto_init\":false}" \
  | grep -E '"full_name"|"html_url"|"message"'

echo ""
echo "Pushing files..."

cd "$(dirname "$0")"
git init
git checkout -b main
git add index.html
git commit -m "Add privacy policy"
git remote add origin "https://$GITHUB_USER:$TOKEN@github.com/$GITHUB_USER/$REPO_NAME.git"
git push -u origin main

echo ""
echo "Enabling GitHub Pages..."
curl -s -X POST \
  -H "Authorization: token $TOKEN" \
  -H "Accept: application/vnd.github+json" \
  "https://api.github.com/repos/$GITHUB_USER/$REPO_NAME/pages" \
  -d '{"source":{"branch":"main","path":"/"}}' \
  | grep -E '"html_url"|"status"|"message"'

echo ""
echo "Done! Your privacy policy will be live at:"
echo "https://$GITHUB_USER.github.io/$REPO_NAME"
echo "(GitHub Pages can take 1-2 minutes to go live.)"
