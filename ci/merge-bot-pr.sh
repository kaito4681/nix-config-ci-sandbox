#!/usr/bin/env bash
# 自動更新ワークフローが作った PR だけに GitHub の auto-merge を設定する．
# PR の作成者，ブランチ，全コミットの author/committer が bot のものでなければ，
# 人の手が入ったとみなして何もしない．マージは必須チェックが通ってから行われる．
#
# Usage: ci/merge-bot-pr.sh <PR number> <branch> <head SHA> <bot login>
# GH_TOKEN (bot のトークン) と GITHUB_REPOSITORY が必要．
set -euo pipefail

number=$1
branch=$2
sha=$3
bot=$4

pr=$(gh api "repos/$GITHUB_REPOSITORY/pulls/$number")
author=$(jq -r '.user.login' <<<"$pr")
head_ref=$(jq -r '.head.ref' <<<"$pr")
head_repo=$(jq -r '.head.repo.full_name' <<<"$pr")

if [[ $author != "$bot" ]]; then
  echo "::error::PR #$number was opened by $author, not $bot; not merging."
  exit 1
fi
if [[ $head_ref != "$branch" || $head_repo != "$GITHUB_REPOSITORY" ]]; then
  echo "::error::PR #$number is from $head_repo:$head_ref, not $GITHUB_REPOSITORY:$branch; not merging."
  exit 1
fi

others=$(
  gh api --paginate "repos/$GITHUB_REPOSITORY/pulls/$number/commits" \
    --jq ".[] | select(.author.login != \"$bot\" or .committer.login != \"$bot\") | .sha"
)
if [[ -n $others ]]; then
  echo "::error::PR #$number has commits not made by $bot; not merging:"
  echo "$others"
  exit 1
fi

# 設定したときのコミットのままのときだけマージされる．
gh pr merge "$number" --repo "$GITHUB_REPOSITORY" --auto --squash --match-head-commit "$sha"
