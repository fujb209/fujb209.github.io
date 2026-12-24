#!/bin/bash
# Tạo danh sách gói cho Sileo / Zebra từ các file .deb trong thư mục debs/
set -e
rm -rf _site
mkdir -p _site/debs
cp index.html _site/
find debs -maxdepth 1 -name '*.deb' -exec cp {} _site/debs/ \;
cd _site
dpkg-scanpackages -m debs > Packages
gzip -9 -k -n Packages
bzip2 -9 -k Packages
xz -9 -k Packages
apt-ftparchive \
  -o APT::FTPArchive::Release::Origin="fujb209" \
  -o APT::FTPArchive::Release::Label="fujb209 Repo" \
  -o APT::FTPArchive::Release::Suite="stable" \
  -o APT::FTPArchive::Release::Codename="ios" \
  -o APT::FTPArchive::Release::Architectures="iphoneos-arm iphoneos-arm64 iphoneos-arm64e" \
  -o APT::FTPArchive::Release::Components="main" \
  -o APT::FTPArchive::Release::Description="Tweak cua fujb209" \
  release . > ../Release.tmp
mv ../Release.tmp Release
