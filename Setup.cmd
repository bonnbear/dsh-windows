@echo off
setlocal
chcp 65001 >nul
echo DeepSeek Harness Windows x64  0.4.0-rc.1
echo 安装官方桌面端和 Better Sidebar、Context。请先退出正在运行的 DSH。
echo Free Search 会接管默认搜索，联网搜索会把查询发送到外部服务。
choice /C 123 /N /M "1 全部安装   2 跳过 Free Search   3 取消  [1/2/3] "
if errorlevel 3 exit /b 0
set "opt="
if errorlevel 2 set "opt=-SkipSearch"
echo 首次打开 DSH 欢迎页后，请按 Ctrl+Q 完全退出，安装程序将继续安装插件并重新打开 DSH。
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install.ps1" %opt%
if errorlevel 1 (
  echo 安装未完成，请查看上方提示。
  pause
  exit /b 1
)
echo 安装完成。请在 DSH 的设置中配置模型。
pause
