@echo off
REM This Source Code Form is subject to the terms of the Mozilla Public
REM License, v. 2.0. If a copy of the MPL was not distributed with this
REM file, You can obtain one at https://mozilla.org/MPL/2.0/.

REM Usage: deploy_snapshot.bat <component>   where <component> is "console", "loader", or "typeql-check"
SET COMPONENT=%~1
IF "%COMPONENT%"=="" (
    ECHO ERROR: missing component argument ^(expected "console", "loader", or "typeql-check"^)
    EXIT /b 1
)

REM needs to be called such that software installed
REM by Chocolatey in prepare.bat is accessible
CALL refreshenv

ECHO Building and deploying windows %COMPONENT% snapshot package...
SET DEPLOY_ARTIFACT_USERNAME=%REPO_TYPEDB_USERNAME%
SET DEPLOY_ARTIFACT_PASSWORD=%REPO_TYPEDB_PASSWORD%

REM Bazel binary must produce a `.exe` instead of a binary without a file extension, otherwise windows cannot launch the binary
git apply .github\windows\package_binary_as_exe.patch || exit /b

git rev-parse HEAD > version_snapshot.txt
set /p VER=<version_snapshot.txt
IF /I "%PROCESSOR_ARCHITECTURE%"=="ARM64" (
    SET PLATFORM=windows-arm64
    REM Bazel 8.9.0 embeds a JDK with the fix for Windows ARM64 hangs ^(bazelbuild/bazel#28520^)
    SET USE_BAZEL_VERSION=8.9.0
    REM Without CARGO_BAZEL_GENERATOR_URL, rules_rust builds a native cargo-bazel: Bazel can't delete the emulated x64 one after running it
) ELSE (
    SET PLATFORM=windows-x86_64
    SET CARGO_BAZEL_GENERATOR_URL=https://repo.typedb.com/public/public-tools/raw/versions/0.0.0/cargo-bazel-win-x86_64
)
CALL bazel --output_base=C:/b run --verbose_failures --enable_runfiles --define version=%VER% //%COMPONENT%:deploy-%PLATFORM%-zip --compilation_mode=opt -- snapshot || exit /b
