#!/bin/sh
# AArpotech1 Toolbox — build on install.
#
# The proven recipe (this is exactly how the shipped jars were built):
# JDK 8 + Gradle 2.1, the bnd plugin resolved from the tree's own
# cnf/repo (the 2016 CloudBees repo URL is dead), modules built one
# at a time, javadoc skipped, launcher and junit released into
# dist/bundles before the embedded repo and the bnd tool are built.
# The JPM packages are cut (see bnd/biz.aQute.repository) — this
# toolbox updates the AARPOTECH way, through update.py.
set -eu
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT/bnd"

if [ -z "${JAVA_HOME:-}" ] && [ -x "$HOME/workspace/jdk8/bin/java" ]; then
  JAVA_HOME="$HOME/workspace/jdk8"; export JAVA_HOME
fi
if [ -n "${JAVA_HOME:-}" ]; then PATH="$JAVA_HOME/bin:$PATH"; export PATH; fi
command -v java >/dev/null 2>&1 || {
  echo "A JDK 8 is required to build the toolbox (set JAVA_HOME)." >&2; exit 1; }

GRADLE="$ROOT/tools/gradle-2.1/bin/gradle"
if [ ! -x "$GRADLE" ]; then
  mkdir -p "$ROOT/tools"
  curl -sL -o "$ROOT/tools/gradle-2.1-bin.zip" \
    "https://services.gradle.org/distributions/gradle-2.1-bin.zip"
  (cd "$ROOT/tools" && unzip -qo gradle-2.1-bin.zip)
fi

REPOURL="file://$ROOT/bnd/cnf/repo/"
for task in \
  :aQute.libg:jar \
  :biz.aQute.bndlib:jar \
  :biz.aQute.bnd.annotation:jar \
  :biz.aQute.junit:jar \
  :biz.aQute.launcher:jar \
  :org.osgi.impl.bundle.repoindex.cli:jar \
  :biz.aQute.launcher:release \
  :biz.aQute.junit:release \
  :biz.aQute.bnd.embedded-repo:jar \
  :biz.aQute.repository:jar \
  :biz.aQute.bnd:jar
do
  "$GRADLE" "$task" -x javadoc --offline -Pbnd_repourl="$REPOURL"
done
echo "Toolbox built: module jars are under bnd/*/generated/."
