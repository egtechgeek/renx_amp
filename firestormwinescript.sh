#!/bin/bash

SCRIPT_NAME=$(echo \"$0\" | xargs readlink -f)
SCRIPTDIR=$(dirname "$SCRIPT_NAME")

exec 6>display.log
/usr/bin/Xvfb -displayfd 6 -nolisten tcp -nolisten unix &
XVFB_PID=$!
while [[ ! -s display.log ]]; do
  sleep 1
done
read -r DPY_NUM < display.log
rm display.log

export WINEPREFIX="$SCRIPTDIR/Firestorm/.wine"
export WINEDLLOVERRIDES="mscoree,mshtml="
export WINEARCH=win64
export WINEDEBUG=fixme-all
export DISPLAY=:$DPY_NUM

wget -q -N https://raw.githubusercontent.com/Winetricks/winetricks/master/src/winetricks
chmod +x winetricks

fail_winescript() {
  echo "$1" >> winescript_log.txt
  exec 6>&-
  kill $XVFB_PID
  exit 1
}

vcrun2022_present() {
  [ -s "$WINEPREFIX/drive_c/windows/system32/vcruntime140.dll" ] &&
  [ -s "$WINEPREFIX/drive_c/windows/system32/vcruntime140_1.dll" ] &&
  [ -s "$WINEPREFIX/drive_c/windows/system32/msvcp140.dll" ]
}

PACKAGES="win7 corefonts vcrun2008 vcrun2010 msxml3 vcrun2022 xact xact_x64 d3dcompiler_43 d3dx9 d3dx9_43 d3dx11_43"
echo "" > winescript_log.txt 2>&1
for PACKAGE in $PACKAGES; do
  if ! ./winetricks -q $PACKAGE >> winescript_log.txt 2>&1; then
    if [ "$PACKAGE" = "vcrun2022" ] && vcrun2022_present; then
      echo "winetricks vcrun2022 installer failed; 64-bit Visual C++ 2015-2022 DLLs are already present" >> winescript_log.txt
    else
      fail_winescript "winetricks failed for $PACKAGE"
    fi
  fi
done
PACKAGES="dotnet452 win7"
for PACKAGE in $PACKAGES; do
  if ! ./winetricks -q $PACKAGE >> winescript_log.txt 2>&1; then
    fail_winescript "winetricks failed for $PACKAGE"
  fi
done

if [ ! -s "$WINEPREFIX/drive_c/windows/system32/d3dx11_43.dll" ]; then
  fail_winescript "Missing 64-bit d3dx11_43.dll after Winetricks"
fi
echo "64-bit d3dx11_43.dll present" >> winescript_log.txt

if ! vcrun2022_present; then
  fail_winescript "Missing 64-bit Visual C++ 2015-2022 runtime after Winetricks"
fi
echo "64-bit Visual C++ 2015-2022 runtime present" >> winescript_log.txt

CLR="$WINEPREFIX/drive_c/windows/Microsoft.NET/Framework64/v4.0.30319/clr.dll"
if [ ! -s "$CLR" ]; then
  fail_winescript "Missing 64-bit .NET runtime after Winetricks: $CLR"
fi
echo "64-bit .NET runtime present: $CLR" >> winescript_log.txt

rm -rf ~/.cache/winetricks ~/.cache/fontconfig

exec 6>&-
kill $XVFB_PID

exit 0
