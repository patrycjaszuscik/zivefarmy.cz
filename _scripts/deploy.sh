#!/bin/sh
# Build and publish zivefarmy.cz.
#   ./_scripts/deploy.sh "what changed"
#
# Edits go into _src/czech-farm-atlas.html. This turns that into index.html,
# then regenerates the crawlable pages from the very same data so the two can
# never drift apart -- a farm added to the map but missing from /farma/ would
# be invisible to search engines and AI crawlers, and a farm removed from the
# map would linger on a page nobody maintains.
#
# Directories starting with _ are not served by GitHub Pages, so the public
# site is index.html, CNAME, og.png, pages.css, robots.txt, sitemap.xml and
# the generated farmy/ farma/ kraj/ co-koupit/ trees.
set -e
cd "$(dirname "$0")/.."
ruby _scripts/asciify.rb
ruby _scripts/build.rb

# Regenerating needs Chrome, because the farm data is read back out of the
# page's own JavaScript. Better to stop than to publish stale farm pages.
if [ ! -x "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" ]; then
  echo "Google Chrome not found - cannot refresh the farm pages." >&2
  echo "Install Chrome, or deploy by hand if you are certain the farm data did not change." >&2
  exit 1
fi
./_scripts/dump-farms.sh
ruby _scripts/make-pages.rb
ruby _scripts/build.rb   # the homepage counts farms, so rebuild after the dump

# The share picture carries the farm count and a dot per farm, so it is
# generated from the same data. Re-rendering the PNG is only worth it when the
# card itself actually changed.
ruby _scripts/make-og-card.rb
if ! git diff --quiet -- _og/card.html; then
  ./_scripts/make-og.sh
fi

# Pushing is not publishing. GitHub Pages builds the site after the push, and
# that build can fail on GitHub's side -- it did on 7 Dec 2026, and the script
# printed "live in a minute or two" while the old site stayed up for 25
# minutes. So: take a file this commit actually changed, and poll the real
# site until it serves that file's current contents.
verify_published() {
  probe=$(git show --name-only --pretty=format: HEAD |
          grep -vE '^_|^$' | grep -E '\.(html|xml|css|txt)$' | head -1)
  if [ -z "$probe" ]; then
    echo "published: nothing public changed in this commit, nothing to check"
    return 0
  fi

  # farma/x/index.html -> /farma/x/ ; index.html -> / ; sitemap.xml -> /sitemap.xml
  case "$probe" in
    */index.html) path="/${probe%index.html}" ;;
    index.html)   path="/" ;;
    *)            path="/$probe" ;;
  esac
  want=$(shasum -a 256 < "$probe" | cut -d' ' -f1)

  i=0
  while [ "$i" -lt 30 ]; do
    i=$((i + 1))
    got=$(curl -s --max-time 25 "https://zivefarmy.cz${path}?cb=$$$i" | shasum -a 256 | cut -d' ' -f1)
    if [ "$got" = "$want" ]; then
      echo "published and verified - https://zivefarmy.cz/ is serving this commit"
      return 0
    fi
    sleep 10
  done

  echo "" >&2
  echo "WARNING: pushed, but zivefarmy.cz is STILL serving the old version after 5 minutes." >&2
  echo "  checked: https://zivefarmy.cz${path}" >&2
  echo "  The commit is safely on GitHub; only the publish step is stuck or failed." >&2
  echo "  Look for a red run here: https://github.com/patrycjaszuscik/zivefarmy.cz/actions" >&2
  echo "  A build that 'failed at startup' is usually GitHub's fault, not yours -- retry with:" >&2
  echo "    git commit --allow-empty -m 'Retrigger Pages build' && git push" >&2
  return 1
}

if [ -z "$(git status --porcelain)" ]; then
  echo "nothing changed - nothing to publish"
else
  git add -A
  git status --short | head -20
  n=$(git status --porcelain | wc -l | tr -d ' ')
  [ "$n" -gt 20 ] && echo "  ... and $((n - 20)) more"
  git commit -m "${1:-Update map}"
  git push
  echo "pushed - waiting for GitHub Pages to publish it..."
  verify_published
fi
