#!/bin/sh

if ! [ -d "hekate" ]; then
  git clone https://github.com/CTCaer/hekate hekate
fi

if [ -d "dist" ]; then
  rm -rf dist
fi

mkdir -p dist

cd hekate || exit 1

TAG=$(git tag --sort=-v:refname | head -n1)
TAG=${TAG#v}

git config --local advice.mergeConflict false
git config --local advice.statusHints false

git fetch origin
git reset --hard origin/master

if ! git revert --no-edit 09322216c45f89101b401b02147e7005133b1595 f0dde780f496b3a6a8a56b9c083fd8ecc4c186d6 8ab6f0424311fe7c35dd5ae4e27b701617cc7d9a; then
  if git diff --name-only --diff-filter=U | grep -q .; then
    git diff --name-only --diff-filter=U | while IFS= read -r file; do
      git checkout --ours -- "$file"
      git add -- "$file"
    done

    git apply ../conflict.patch
    git add -A

    GIT_EDITOR=true git revert --continue
  else
    exit 1
  fi
fi

make clean
make

cp output/hekate.bin ../dist/hekate-$TAG.bin
