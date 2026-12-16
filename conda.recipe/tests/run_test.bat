setlocal EnableDelayedExpansion

IF NOT DEFINED ENABLE_CXX (set ENABLE_CXX=ON)
IF NOT DEFINED ENABLE_Fortran (set ENABLE_Fortran=ON)
IF NOT DEFINED ENABLE_Python (set ENABLE_Python=OFF)
IF NOT DEFINED ENABLE_RMQ (set ENABLE_RMQ=OFF)
IF DEFINED BUILD_DIR (
  set "builddir=%BUILD_DIR%\\build_speed"
) ELSE (
  set "builddir=build_speed"
)
if exist "!builddir!" (
  rem Ensure a fresh build
  rmdir /s /q "!builddir!"
  mkdir "!builddir!"
)
if !errorlevel! neq 0 exit /b !errorlevel!
cmake -S tests\\speedtest -B "!builddir!" -G Ninja ^
      -D CMAKE_BUILD_TYPE=Release ^
      -D ENABLE_C:BOOL=%ENABLE_CXX% ^
      -D ENABLE_CXX:BOOL=%ENABLE_CXX% ^
      -D ENABLE_Fortran:BOOL=%ENABLE_Fortran% ^
      -D ENABLE_Python:BOOL=%ENABLE_Python% ^
      -D ENABLE_RMQ:BOOL=%ENABLE_RMQ% ^
      -D COMM:STRING=ALL ^
      -D CMAKE_VERBOSE_MAKEFILE:BOOL=ON ^
      -D CMAKE_MESSAGE_LOG_LEVEL:STRING=DEBUG ^
      -D CMAKE_BUILD_PARALLEL_LEVEL=1 ^
      -D CMAKE_CXX_USE_RESPONSE_FILE_FOR_OBJECTS=1 ^
      -D CMAKE_CXX_USE_RESPONSE_FILE_FOR_LIBRARIES=1 ^
      -D CMAKE_CXX_RESPONSE_FILE_LINK_FLAG="@" ^
      -D CMAKE_Fortran_USE_RESPONSE_FILE_FOR_OBJECTS=1 ^
      -D CMAKE_Fortran_USE_RESPONSE_FILE_FOR_LIBRARIES=1 ^
      -D CMAKE_Fortran_RESPONSE_FILE_LINK_FLAG="@" ^
      -D CMAKE_NINJA_FORCE_RESPONSE_FILE=1 ^
      -D CMAKE_OBJECT_PATH_MAX=512
if !errorlevel! neq 0 exit /b !errorlevel!
cmake --build "!builddir!" --config Release
if !errorlevel! neq 0 exit /b !errorlevel!

rem C_DEFAULT_build\\speedtest_C.exe
ctest --test-dir "!builddir!" -C Release --output-on-failure -VV
if !errorlevel! neq 0 exit /b !errorlevel!

@endlocal
