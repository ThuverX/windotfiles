#!/bin/sh
# Compiles every shader for each graphics system Qt can use. Needs Qt's `qsb`; with Python it comes
# along as `pip install pyside6` (there it is called pyside6-qsb).
cd "$(dirname "$0")/../assets/shaders" || exit 1
QSB=$(command -v qsb || command -v pyside6-qsb) || { echo "qsb was not found"; exit 1; }
for shader in *.frag; do
  "$QSB" --glsl "100 es,120,150" --hlsl 50 --msl 12 -o "$shader.qsb" "$shader" || exit 1
done
