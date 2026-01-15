rem Generation command
cmake -B build -DCMAKE_C_COMPILER=clang -G "Ninja Multi-Config" .
rem Build command
cmake --build build --config Release
