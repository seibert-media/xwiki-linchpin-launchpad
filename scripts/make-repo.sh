#!/usr/bin/env bash
# Lay out launchpad.xar as a Maven repository the Extension Manager can install
# from: <dir>/group/seibert/launchpad/launchpad/<version>/launchpad-<version>.{xar,pom}
# plus maven-metadata.xml. Reads the version and the extension id from the XAR's
# package.xml. Writes only into the directory given; changes nothing else.
#
# The generated POM carries the marketplace metadata (license, URL) and the
# licensing dependency that marks the extension as licensed in XWiki's
# Extension Manager. Override the licensing API version with LICENSING_VERSION;
# set it to empty to omit the dependency for a local install without licensing.
#
# Usage:
#   bash scripts/make-repo.sh /path/to/repo-dir
#
# Then make XWiki know the directory: extension.repositories in xwiki.properties
# (id:maven:file:///path), or at runtime from a Groovy page — see docs/dev-loop.md.
#
# Compatible with macOS bash 3.2.
set -euo pipefail

: "${1:?usage: make-repo.sh <output directory>}"
out="$1"
licensing_version="${LICENSING_VERSION-1.33.1}"
cd "$(dirname "$0")/.."

pkg="$(unzip -p launchpad.xar package.xml)"
version="$(printf '%s' "$pkg" | sed -n 's|.*<version>\([^<]*\)</version>.*|\1|p' | head -1)"
extension_id="$(printf '%s' "$pkg" | sed -n 's|.*<extensionId>\([^<]*\)</extensionId>.*|\1|p' | head -1)"
: "${version:?package.xml carries no <version>}"
: "${extension_id:?package.xml carries no <extensionId>; run scripts/export-xar.sh first}"

group_id="${extension_id%%:*}"
artifact_id="${extension_id##*:}"
group_path="$(printf '%s' "$group_id" | tr . /)"
dir="$out/$group_path/$artifact_id"

# The licensing dependency marks the extension as licensed in the Extension
# Manager: without a license the XAR pages are locked, with one they are
# read-only. Set LICENSING_VERSION to empty for a local build that must install
# on an instance without the licensing module in its repositories.
dependencies=""
if [ -n "$licensing_version" ]; then
  dependencies="  <dependencies>
    <dependency>
      <groupId>com.xwiki.licensing</groupId>
      <artifactId>application-licensing-licensor-api</artifactId>
      <version>$licensing_version</version>
    </dependency>
  </dependencies>"
fi

mkdir -p "$dir/$version"
cp launchpad.xar "$dir/$version/$artifact_id-$version.xar"
cat > "$dir/$version/$artifact_id-$version.pom" <<EOF
<project xmlns="http://maven.apache.org/POM/4.0.0">
  <modelVersion>4.0.0</modelVersion>
  <groupId>$group_id</groupId>
  <artifactId>$artifact_id</artifactId>
  <version>$version</version>
  <packaging>xar</packaging>
  <name>Launchpad</name>
  <description>A small Linchpin Launchpad on XWiki: app tiles, favourites, suggestions, built from wiki pages only.</description>
  <url>https://github.com/seibert-media/xwiki-linchpin-launchpad</url>
  <licenses>
    <license>
      <name>GNU Lesser General Public License 2.1</name>
      <url>https://www.gnu.org/licenses/old-licenses/lgpl-2.1.html</url>
      <distribution>repo</distribution>
    </license>
  </licenses>
  <developers>
    <developer>
      <name>Seibert Group</name>
      <url>https://www.seibert.group</url>
    </developer>
  </developers>
  <properties>
    <xwiki.extension.name>Launchpad</xwiki.extension.name>
    <xwiki.extension.category>application</xwiki.extension.category>
  </properties>
${dependencies}
</project>
EOF

# One <version> per directory that holds a pom; the newest one is "latest".
versions=""
for v in "$dir"/*/; do
  v="${v%/}"; v="${v##*/}"
  [ -f "$dir/$v/$artifact_id-$v.pom" ] && versions="$versions<version>$v</version>"
done
cat > "$dir/maven-metadata.xml" <<EOF
<metadata>
  <groupId>$group_id</groupId>
  <artifactId>$artifact_id</artifactId>
  <versioning>
    <latest>$version</latest>
    <release>$version</release>
    <versions>$versions</versions>
    <lastUpdated>$(date -u +%Y%m%d%H%M%S)</lastUpdated>
  </versioning>
</metadata>
EOF

echo "Repository at $out: $extension_id version $version"
echo "Install with: \$services.extension.install('$extension_id', '$version', 'wiki:<wiki>') or through Administration > Extensions once the repository is configured."
