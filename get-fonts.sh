#!/bin/sh
# Downloads the newspaper's fonts from Google Fonts (SIL Open Font License) into fonts/.
set -eu
cd "$(dirname "$0")"
mkdir -p fonts
base=https://raw.githubusercontent.com/google/fonts/main/ofl
get() { curl -fsSL -o "fonts/$1" "$base/$2"; echo "fonts/$1"; }
get frank.ttf "librefranklin/LibreFranklin%5Bwght%5D.ttf"
get play.ttf  "playfairdisplay/PlayfairDisplay%5Bwght%5D.ttf"
get playi.ttf "playfairdisplay/PlayfairDisplay-Italic%5Bwght%5D.ttf"
get ss.ttf    "sourceserif4/SourceSerif4%5Bopsz,wght%5D.ttf"
get ssi.ttf   "sourceserif4/SourceSerif4-Italic%5Bopsz,wght%5D.ttf"
get frak.ttf  "unifrakturcook/UnifrakturCook-Bold.ttf"
curl -fsSL -o fonts/OFL.txt "$base/librefranklin/OFL.txt"
