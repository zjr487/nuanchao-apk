@echo off
chcp 65001 >nul
title 暖巢三端 APK 一键构建

echo ==========================================
echo   暖巢三端 APK 一键构建
echo   需要: Node.js 20+ / JDK 17 / Android SDK
echo ==========================================
echo.

where node >nul 2>nul
if errorlevel 1 (
  echo [错误] 未找到 Node.js，请先安装 https://nodejs.org/
  pause
  exit /b 1
)

where java >nul 2>nul
if errorlevel 1 (
  echo [错误] 未找到 JDK，请先安装 JDK 17
  pause
  exit /b 1
)

if not exist node_modules (
  echo 正在安装依赖...
  call npm install
)

node scripts\build-all.js

echo.
echo 构建完成，APK 位于 dist\ 目录
pause
