#!/bin/sh
# Inside the container, in an empty folder that stands for the new repository.
set -eu
files="$(cd "$(dirname "$0")" && pwd)"
export HOME=/home/vscode
post=content/posts/first-post.md

# run SHOWN COMMAND... : the line a learner types, what it prints, and a failure
run() {
  printf '$ %s\n' "$1"
  shift
  status=0
  "$@" 2>&1 || status=$?
  case "${status}" in
    0) ;;
    *) printf '[exit %s]\n' "${status}" ;;
  esac
  printf '\n'
}
add_to_path() { export PATH="${HOME}/bin:${PATH}"; }
add_theme() { printf "theme = 'ananke'\n" >>hugo.toml; }
add_text() { printf 'Hello from my first Hugo page.\n' >>"${post}"; }
page_count() { hugo | grep -w Pages; }
pattern='<title>.*</title>'
title_of() { curl -s http://localhost:1313/posts/first-post/ | grep -o "${pattern}"; }

git config --global --add safe.directory /workspaces/hugo-site
git init -q -b main .
printf '# my-site\n' >README.md
cp "${files}/install-hugo.sh" "${files}/tools.sha256" .

# the tool
run 'sh install-hugo.sh' sh install-hugo.sh
run 'export PATH="$HOME/bin:$PATH"' add_to_path
run 'which hugo' which hugo
run 'hugo version' hugo version

# the site
run 'hugo new project . --force --quiet' hugo new project . --force --quiet
run 'git submodule add https://github.com/theNewDynamic/gohugo-theme-ananke themes/ananke' \
  git submodule add -q https://github.com/theNewDynamic/gohugo-theme-ananke themes/ananke
run 'git -C themes/ananke checkout -q v2.29.0' git -C themes/ananke checkout -q v2.29.0
# 'submodule add' staged the theme's newest commit; this stages the release just checked out
run 'git add themes/ananke' git add themes/ananke
run "echo \"theme = 'ananke'\" >> hugo.toml" add_theme
run 'cat hugo.toml' cat hugo.toml
run 'hugo new content posts/first-post.md' hugo new content posts/first-post.md
# the date of the post is the only line that changes from run to run
run "grep -v '^date' ${post}" grep -v '^date' "${post}"
run 'hugo | grep -w Pages' page_count
run 'ls public/posts' ls public/posts
run "sed -i 's/draft = true/draft = false/' ${post}" sed -i 's/draft = true/draft = false/' "${post}"
run "echo 'Hello from my first Hugo page.' >> ${post}" add_text
run 'hugo | grep -w Pages' page_count
run 'ls public/posts' ls public/posts
printf '$ hugo server --port 1313 &\n\n'
hugo server --port 1313 >"${HOME}/server.log" 2>&1 &
server=$!
curl -s -o /dev/null --retry 60 --retry-delay 1 --retry-connrefused http://localhost:1313/
run "curl -s http://localhost:1313/posts/first-post/ | grep -o '${pattern}'" title_of
kill "${server}"
printf 'public/\n.hugo_build.lock\n' >>.gitignore
run 'cat .gitignore' cat .gitignore
run 'git status --short' git status --short

# publishing. The workflow runs on GitHub, not here.
mkdir -p .github/workflows
cp "${files}/pages.yml" .github/workflows/pages.yml
run 'ls .github/workflows' ls .github/workflows
