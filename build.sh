#!/bin/bash
# Tạo danh sách gói cho Sileo / Zebra từ các file .deb trong thư mục debs/
set -e
rm -rf _site
mkdir -p _site/debs
cp index.html _site/
find debs -maxdepth 1 -name '*.deb' -exec cp {} _site/debs/ \;
cd _site
dpkg-scanpackages -m debs > Packages.tmp
# Chia danh mục theo tên tác giả (dòng Author trong gói), không phải sửa file .deb.
# Author có một trong các tên dưới đây -> "Tweak của tôi", còn lại -> "Tweak khác".
TEN_CUA_TOI='sleeper2009|fujb'
awk -v ten="$TEN_CUA_TOI" '
  function xuat(  i, muc, co) {
    muc = (tolower(tacgia) ~ ten) ? "Tweak của tôi" : "Tweak khác"
    for (i = 1; i <= n; i++) {
      if (dong[i] ~ /^Section:/) { dong[i] = "Section: " muc; co = 1 }
      print dong[i]
    }
    if (n && !co) print "Section: " muc
    n = 0; tacgia = ""
  }
  /^$/ { xuat(); print; next }
  /^Author:/ { tacgia = $0 }
  { dong[++n] = $0 }
  END { xuat() }
' Packages.tmp > Packages
rm Packages.tmp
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
