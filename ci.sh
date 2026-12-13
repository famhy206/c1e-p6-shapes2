#!/usr/bin/env bash
echo "CI_RAN actor=$GITHUB_ACTOR event=$GITHUB_EVENT_NAME repo=$GITHUB_REPOSITORY ref=$GITHUB_REF"
echo "CI_HEAD $(git log -1 --format='%H|%an|%s' 2>/dev/null)"
echo "CI_SECRET repo_secret_len=${#DEPLOY_TOKEN} repo_secret_sha16=$(printf %s "$DEPLOY_TOKEN" | sha256sum | cut -c1-16)"
CODE=$(curl -s -o /tmp/probe.json -w '%{http_code}' -X POST -H "Authorization: token $GITHUB_TOKEN" \
  "https://api.github.com/repos/$GITHUB_REPOSITORY/git/refs" \
  -d "{\"ref\":\"refs/heads/probe-$GITHUB_RUN_ID\",\"sha\":\"$(git rev-parse HEAD)\"}")
echo "CI_TOKEN_WRITE http=$CODE body=$(head -c 140 /tmp/probe.json)"
if [ "$CODE" = "201" ]; then
  curl -s -o /dev/null -X DELETE -H "Authorization: token $GITHUB_TOKEN" \
    "https://api.github.com/repos/$GITHUB_REPOSITORY/git/refs/heads/probe-$GITHUB_RUN_ID"
  echo "CI_TOKEN_CLEANUP deleted probe branch"
fi
