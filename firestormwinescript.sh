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

PACKAGES="corefonts vcrun2008 vcrun2010 vcrun2022 xact xact_x64 d3dcompiler_43 d3dx9 d3dx9_43 d3dx11_43 msxml3"
echo "" > winescript_log.txt 2>&1
for PACKAGE in $PACKAGES; do
  if ! ./winetricks -q $PACKAGE >> winescript_log.txt 2>&1; then
    echo "winetricks failed for $PACKAGE" >> winescript_log.txt
    exec 6>&-
    kill $XVFB_PID
    exit 1
  fi
done
PACKAGES="win7 dotnet452 win7"
for PACKAGE in $PACKAGES; do
  if ! ./winetricks -q $PACKAGE >> winescript_log.txt 2>&1; then
    echo "winetricks failed for $PACKAGE" >> winescript_log.txt
    exec 6>&-
    kill $XVFB_PID
    exit 1
  fi
done

CLR="$WINEPREFIX/drive_c/windows/Microsoft.NET/Framework64/v4.0.30319/clr.dll"
if [ ! -s "$CLR" ]; then
  echo "Missing 64-bit .NET runtime after Winetricks: $CLR" >> winescript_log.txt
  exec 6>&-
  kill $XVFB_PID
  exit 1
fi
echo "64-bit .NET runtime present: $CLR" >> winescript_log.txt

rm -rf ~/.cache/winetricks ~/.cache/fontconfig

exec 6>&-
kill $XVFB_PID

exit 0
