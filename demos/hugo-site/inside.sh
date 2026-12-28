#!/bin/sh
# Inside the container, in an empty folder that stands for the new repository: the lessons' commands,
# each with what it prints.
set -eu
files="$(cd "$(dirname "$0")" && pwd)"
export HOME=/home/vscode
export PATH="${HOME}/bin:${PATH}"

# run SHOWN COMMAND... : the line a learner types, what it prints, and how it ended
run() {
  printf '$ %s\n' "$1"
  shift
  status=0
  "$@" 2>&1 || status=$?
  printf '[exit %s]\n\n' "${status}"
}
add_theme_line() { printf "theme = 'ananke'\n" >>hugo.toml; }
pattern='<title>[^<]*</title>'
title_of() {
  curl -s "$1" | grep -o "${pattern}"
}

git config --global --add safe.directory /workspaces/hugo-site
git init -q -b main .
printf '# my-site\n' >README.md
: >.gitignore
cp "${files}/install-hugo.sh" "${files}/tools.sha256" .

# lesson 38: the tool
run 'sh install-hugo.sh' sh install-hugo.sh
run 'which hugo' which hugo
run 'hugo version' hugo version

# lesson 39: the site
run 'hugo new project . --force' hugo new project . --force
run 'git submodule add https://github.com/theNewDynamic/gohugo-theme-ananke themes/ananke' \
  git submodule add -q https://github.com/theNewDynamic/gohugo-theme-ananke themes/ananke
run 'git -C themes/ananke checkout -q v2.29.0' git -C themes/ananke checkout -q v2.29.0
run "echo \"theme = 'ananke'\" >> hugo.toml" add_theme_line
run 'cat hugo.toml' cat hugo.toml
run 'hugo new content posts/first-post.md' hugo new content posts/first-post.md
run 'cat content/posts/first-post.md' cat content/posts/first-post.md
run 'hugo' hugo
run 'ls public/posts' ls public/posts
cp "${files}/first-post.md" content/posts/first-post.md
run 'cat content/posts/first-post.md' cat content/posts/first-post.md
run 'hugo' hugo
run 'ls public/posts' ls public/posts
hugo server --port 1313 >"${HOME}/server.log" 2>&1 &
server=$!
n=0
while ! curl -s -o /dev/null http://localhost:1313/; do
  n=$((n + 1))
  if [ "${n}" -ge 60 ]; then
    cat "${HOME}/server.log"
    exit 1
  fi
  sleep 1
done
run "curl -s http://localhost:1313/posts/first-post/ | grep -o '${pattern}'" \
  title_of http://localhost:1313/posts/first-post/
kill "${server}"
printf 'public/\n.hugo_build.lock\n' >>.gitignore
run 'cat .gitignore' cat .gitignore
run 'git status --short' git status --short

# lesson 40: publishing
mkdir -p .github/workflows
cp "${files}/pages.yml" .github/workflows/pages.yml
run 'ls .github/workflows' ls .github/workflows
