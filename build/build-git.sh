#!/bin/bash

if [ "$#" -ne 1 ] && [ "$#" -ne 2 ]; then
  echo "Usage: $0 VERSION [apply|noclobber]" >&2
  exit 1
fi

APPLY=""
NOCLOBBER=""
DELRES=""
if [ "$#" -eq 2 ]; then
  if [ "$2" = "apply" ]; then
    APPLY="apply"
  elif [ "$2" = "noclobber" ]; then
    NOCLOBBER="noclobber"
  elif [ "$2" = "delres" ]; then
    DELRES="delres"
  else
    echo "Usage: $0 VERSION [apply|noclobber]" >&2
    exit 1
  fi
fi

if ! [ -d thunderbird-patches ]; then
  echo "No clone of https://github.com/Betterbird/thunderbird-patches.git" >&2
  echo "How did you get this build script in the first place?" >&2
  exit 1
fi

echo
echo "======================================================="
echo "Updating Betterbird patches"
cd thunderbird-patches
git pull
cd ..

DIFF=$(diff -q build-git.sh thunderbird-patches/build/build-git.sh)
if [ "|$DIFF|" != "||" ]; then
  echo "Newer version of build script available."
  echo "Please |cp thunderbird-patches/build/build-git.sh .| and restart"
  exit 1
fi

if ! [ -f bbq.sh ]; then
  echo "bbq.sh not found."
  echo "Please |cp thunderbird-patches/build/bbq.sh .| and restart"
  exit 1
fi
DIFF=$(diff -q bbq.sh thunderbird-patches/build/bbq.sh)
if [ "|$DIFF|" != "||" ]; then
  echo "Newer version of bbq.sh available."
  echo "Please |cp thunderbird-patches/build/bbq.sh .| and restart"
  exit 1
fi

if ! [ -d thunderbird-patches/"$1" ]; then
  echo "No such version" >&2
  exit 1
fi

VERSION="$1"
ARCHIVE_SUFFIX="tar.xz"

UNAME=$(uname)
# Note: uname -i is non-portable, even across GNU/Linux distributions, and it doesn't work on Mac.
UNAME_ARCH=$(uname -m)

# Windows: Cater for newer and older MozillaBuild: MINGW32_NT-6.2 or MSYS_NT-10
if [[ "$UNAME" == *"_NT-"* ]]; then
  UNAME="Windows"
fi

. ./thunderbird-patches/$VERSION/$VERSION.sh

echo
echo "======================================================="
echo "Preparing Mozilla repo"
echo "  for $MOZILLA_REPO"
echo "  at $MOZILLA_REV"
echo "  into $MOZILLA_DIR"

if [ -d $MOZILLA_DIR ]; then
  cd $MOZILLA_DIR
else
  echo "Mozilla directory $MOZILLA_DIR not found"
  echo "Do you want to clone the Mozilla repo?"
  echo "This will take 30 minutes or more and will pull 2 GB of data."
  read -p "Proceed? (Y/N) " ANSWER
  if [ "$ANSWER" != "Y" ]; then
    echo "Y not received, exiting"
    exit 1
  fi
  echo
  echo "======================================================="
  echo "Cloning $MOZILLA_REPO"
  git -c core.autocrlf=false clone --single-branch --branch release --filter=blob:none $MOZILLA_REPO $MOZILLA_DIR || exit 1
  echo
  echo "======================================================="
  echo "Cloning $COMM_REPO"
  cd $MOZILLA_DIR
  git -c core.autocrlf=false clone --single-branch --branch release --filter=blob:none $COMM_REPO comm || exit 1
fi

if [ "$UNAME" = "Windows" ] && [ "$DELRES" = "delres" ] && [ -d obj-x86_64-pc-windows-msvc ]; then
  echo
  echo "======================================================="
  echo "Deleting .rc and .res files"
  cd obj-x86_64-pc-windows-msvc
  # del /s is much faster than find.
  /C/Windows/system32/cmd.exe /C"del/s *.rc"
  /C/Windows/system32/cmd.exe /C"del/s *.res"
  cd ..
  exit 0
fi

set -e # fail on failing commands

echo
echo "======================================================="
echo "Removing old patches from $MOZILLA_DIR and updating"
git reset --hard
git clean -fd
if [ -f .git/bbq/base ]; then
  ../bbq.sh pop -a
fi
git fetch origin $MOZILLA_REV
git config advice.detachedHead false
git checkout $MOZILLA_REV
../bbq.sh init
grep -qx '/comm' .git/info/exclude || echo '/comm' >> .git/info/exclude

echo
echo "======================================================="
echo "Preparing comm repo"
echo "  for $COMM_REPO"
echo "  at $COMM_REV"

cd comm
echo
echo "======================================================="
echo "Removing old patches from $MOZILLA_DIR/comm and updating"
git reset --hard
git clean -fd
if [ -f .git/bbq/base ]; then
  ../../bbq.sh pop -a
fi
git fetch origin $COMM_REV
git config advice.detachedHead false
git checkout $COMM_REV
../../bbq.sh init
cd ..

echo
echo "======================================================="
echo "Copying patches and series file from thunderbird-patches"
if ! [ -d .git/patches ]; then
  mkdir .git/patches
fi
if ! [ -d .git/patches/branding ]; then
  mkdir .git/patches/branding
fi
if ! [ -d .git/patches/bugs ]; then
  mkdir .git/patches/bugs
fi
if ! [ -d .git/patches/cherrypicks ]; then
  mkdir .git/patches/cherrypicks
fi
if ! [ -d .git/patches/features ]; then
  mkdir .git/patches/features
fi
if ! [ -d .git/patches/misc ]; then
  mkdir .git/patches/misc
fi

if ! [ -d comm/.git/patches ]; then
  mkdir comm/.git/patches
fi
if ! [ -d comm/.git/patches/branding ]; then
  mkdir comm/.git/patches/branding
fi
if ! [ -d comm/.git/patches/bugs ]; then
  mkdir comm/.git/patches/bugs
fi
if ! [ -d comm/.git/patches/cherrypicks ]; then
  mkdir comm/.git/patches/cherrypicks
fi
if ! [ -d comm/.git/patches/features ]; then
  mkdir comm/.git/patches/features
fi
if ! [ -d comm/.git/patches/misc ]; then
  mkdir comm/.git/patches/misc
fi

cp ../thunderbird-patches/$VERSION/series-moz               .git/patches/series
cp ../thunderbird-patches/$VERSION/series              comm/.git/patches/series
cp ../thunderbird-patches/$VERSION/branding/*.patch    comm/.git/patches/branding/    2>/dev/null || true
cp ../thunderbird-patches/$VERSION/bugs/*.patch        comm/.git/patches/bugs/        2>/dev/null || true
cp ../thunderbird-patches/$VERSION/cherrypicks/*.patch comm/.git/patches/cherrypicks/ 2>/dev/null || true
cp ../thunderbird-patches/$VERSION/features/*.patch    comm/.git/patches/features/    2>/dev/null || true
cp ../thunderbird-patches/$VERSION/misc/*.patch        comm/.git/patches/misc/        2>/dev/null || true

mv comm/.git/patches/branding/*-moz.patch    .git/patches/branding/    2>/dev/null || true
mv comm/.git/patches/bugs/*-moz.patch        .git/patches/bugs/        2>/dev/null || true
mv comm/.git/patches/cherrypicks/*-moz.patch .git/patches/cherrypicks/ 2>/dev/null || true
mv comm/.git/patches/features/*-moz.patch    .git/patches/features/    2>/dev/null || true
mv comm/.git/patches/misc/*-moz.patch        .git/patches/misc/        2>/dev/null || true

echo
echo "======================================================="
echo "Pushing all patches"
../bbq.sh push -a
../bbq.sh ser

cd comm
../../bbq.sh push -a
../../bbq.sh ser
cd ..

if [ "$APPLY" = "apply" ]; then
  echo
  echo "======================================================="
  echo "Patches applied, exiting."
  exit 0
fi

if [ -f ../mach_bootstrap_was_run_$VERSION ]; then
  echo
  echo "======================================================="
  echo "NOT running ./mach bootstrap since ./mach_bootstrap_was_run_$VERSION is present."
else
  echo
  echo "======================================================="
  echo "Running ./mach bootstrap ONCE. This is controlled by ./mach_bootstrap_was_run_$VERSION."
  echo "Note that this may require a restart of the shell."
  touch ../mach_bootstrap_was_run_$VERSION
  ./mach --no-interactive bootstrap --application-choice "Firefox for Desktop"
  $HOME/.cargo/bin/rustup override set $RUST_VER
  if [ "$UNAME" = "Linux" ] && [ "$UNAME_ARCH" = "aarch64" ]; then
    echo
    echo "======================================================="
    echo "./mach bootstrap on Linux/aarch64 likely failed to complete."
    echo "Please follow the instructions here:"
    echo "https://github.com/Betterbird/thunderbird-patches/blob/main/build/build-env-aarch64.MD"
    echo "You only need to do all of these steps once or whenever the Betterbird build requires updated software versions."
    exit 1
  fi
fi

if [ "$UNAME" = "Linux" ]; then
  if [ "$UNAME_ARCH" = "x86_64" ]; then
    echo
    echo "======================================================="
    echo "Copying mozconfig-Linux"
    cp ../thunderbird-patches/$VERSION/mozconfig-Linux mozconfig
  elif [ "$UNAME_ARCH" = "aarch64" ]; then
    echo
    echo "======================================================="
    echo "Copying mozconfig-Linux-aarch64"
    cp ../thunderbird-patches/$VERSION/mozconfig-Linux-aarch64 mozconfig
  fi
elif [ "$UNAME" = "Darwin" ] && [ "$UNAME_ARCH" = "x86_64" ]; then
  echo
  echo "======================================================="
  echo "Copying mozconfig-Mac"
  cp ../thunderbird-patches/$VERSION/mozconfig-Mac mozconfig
elif [ "$UNAME" = "Darwin" ] && [ "$UNAME_ARCH" = "arm64" ]; then
  echo
  echo "======================================================="
  echo "Copying mozconfig-Mac-arm64"
  cp ../thunderbird-patches/$VERSION/mozconfig-Mac-arm64 mozconfig
elif [ "$UNAME" = "Windows" ]; then
  echo
  echo "======================================================="
  echo "Copying mozconfig for Windows"
  cp ../thunderbird-patches/$VERSION/mozconfig mozconfig
fi

echo
echo "======================================================="
echo "Starting the build"
if [ "$UNAME" = "Windows" ] && [ -d obj-x86_64-pc-windows-msvc ]; then
  echo
  echo "======================================================="
  echo "Deleting .rc and .res files"
  cd obj-x86_64-pc-windows-msvc
  # del /s is much faster than find.
  /C/Windows/system32/cmd.exe /C"del/s *.rc"
  /C/Windows/system32/cmd.exe /C"del/s *.res"
  cd ..
fi
if [ "$NOCLOBBER" = "noclobber" ]; then
  echo
  echo "======================================================="
  echo "NOT running clobber."
  if [ "$UNAME" = "Linux" ]; then
    if [ "$UNAME_ARCH" = "x86_64" ] && [ -d obj-x86_64-pc-linux-gnu ]; then
      touch obj-x86_64-pc-linux-gnu/CLOBBER
    elif [ "$UNAME_ARCH" = "aarch64" ] && [ -d obj-aarch64-unknown-linux-gnu ]; then
      touch obj-aarch64-unknown-linux-gnu/CLOBBER
    fi
  elif [ "$UNAME" = "Darwin" ] && [ -d obj-x86_64-apple-darwin ] && [ "$UNAME_ARCH" = "x86_64" ]; then
    touch obj-x86_64-apple-darwin/CLOBBER
  elif [ "$UNAME" = "Darwin" ] && [ -d obj-aarch64-apple-darwin ] && [ "$UNAME_ARCH" = "arm64" ]; then
    touch obj-aarch64-apple-darwin/CLOBBER
  elif [ "$UNAME" = "Windows" ] && [ -d obj-x86_64-pc-windows-msvc ]; then
    touch obj-x86_64-pc-windows-msvc/CLOBBER
  fi
else
  echo
  echo "======================================================="
  echo "Running clobber."
  ./mach clobber
fi

./mach build

echo
echo "======================================================="
echo "Packaging"
./mach package

cd ..
if [ "$UNAME" = "Linux" ]; then
  if [ "$UNAME_ARCH" = "x86_64" ]; then
    echo
    echo "======================================================="
    echo "Find your archive here"
    ls $MOZILLA_DIR/obj-x86_64-pc-linux-gnu/dist/*.$ARCHIVE_SUFFIX
  elif [ "$UNAME_ARCH" = "aarch64" ]; then
    echo
    echo "======================================================="
    echo "Find your archive here"
    ls $MOZILLA_DIR/obj-aarch64-unknown-linux-gnu/dist/*.$ARCHIVE_SUFFIX
  fi
elif [ "$UNAME" = "Darwin" ] && [ "$UNAME_ARCH" = "x86_64" ]; then
  echo
  echo "======================================================="
  echo "Find your disk image here"
  ls $MOZILLA_DIR/obj-x86_64-apple-darwin/dist/*.mac.dmg
elif [ "$UNAME" = "Darwin" ] && [ "$UNAME_ARCH" = "arm64" ]; then
  echo
  echo "======================================================="
  echo "Find your disk image here"
  ls $MOZILLA_DIR/obj-aarch64-apple-darwin/dist/*.mac.dmg
elif [ "$UNAME" = "Windows" ]; then
  echo
  echo "======================================================="
  echo "Find your disk image here"
  ls $MOZILLA_DIR/obj-x86_64-pc-windows-msvc/dist/install/sea/*.installer.exe
fi
