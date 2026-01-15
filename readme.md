this is a template c repo for windows, no SLOP (hopefully i am a noob)

Compiler: Clang
Build: CMake + Ninja

configured to use UTF-8 and standalone system libs, for 0 reliance on visual studio. use [https://github.com/Jake-Shadle/xwin](xwin)

statically linked vcrt so only single binary needed for modern windows versions (anything with ucrt)

run `xwin --accept-license splat --use-winsysroot-style` in the projct root



todo: generate manifest programatically