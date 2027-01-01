#!/bin/sh
# AArpotech1 Toolbox — build on install.
# Compiles the scoped Bnd modules (drivers, code, tools) with the
# era-correct pairing: JDK 8 + the Gradle 2.1 wrapper in bnd/.
set -eu
cd "$(dirname "$0")/bnd"
if [ -z "${JAVA_HOME:-}" ]; then
  if [ -x "$HOME/workspace/jdk8/bin/java" ]; then JAVA_HOME="$HOME/workspace/jdk8"; export JAVA_HOME; fi
fi
command -v java >/dev/null 2>&1 || [ -n "${JAVA_HOME:-}" ] || {
  echo "A JDK 8 is required to build the toolbox (set JAVA_HOME)." >&2; exit 1; }
chmod +x gradlew
./gradlew :biz.aQute.bndlib:jar :biz.aQute.bnd:jar :biz.aQute.launcher:jar :org.osgi.impl.bundle.repoindex.cli:jar
echo "Toolbox built: module jars are under each module's build/libs/."
