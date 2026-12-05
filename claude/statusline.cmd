:: statusline of claude code
:: stdout of this file is displayed under status line of claude code whenever prompt is updated

:: don't echo all command under this line
:: @ means don't echo either this line
@echo off
:: To show emoji
chcp 65001 > nul

:: setlocal - variables after this declaration are deleted after executing this script
setlocal EnableDelayedExpansion

:: jq query is in statusline.jq (same folder as this file)
:: each output line of the query is "NAME=value" (e.g. MODEL=claude-opus-5-5)

:: jq read from stdin when it didn't receive filename. (input JSON from claude code)
:: jq -r - don't use "" for output
:: jq -f - read query from file. %~dp0 - folder of this file

:: tokens=1* delims== - %%a = NAME (before first '='), %%b = value (rest of the line, '=' in value is kept)
:: set "%%a=%%b" - set batch variable NAME to value. order of lines doesn't matter
for /f "usebackq tokens=1* delims==" %%a in (`jq -r -f "%~dp0statusline.jq"`) do (
	set "%%a=%%b"
)

:: ANSI color code
set "RST=!ESC![0m"
set "DIM=!ESC![90m"
set "RED=!ESC![31m"
set "GREEN=!ESC![32m"
set "YELLOW=!ESC![33m"
set "MAGENTA=!ESC![35m"
set "CYAN=!ESC![36m"
set "SEP= !DIM!│!RST! "

:: show model name - [model] (thinking)
set "OUT=!MAGENTA![!MODEL! /!EFFORT!"
if /i "!THINK!"=="true" set "OUT=!OUT! (thinking)"
set "OUT=!OUT!]!RST!"

:: show project directory name only, not path
for %%F in ("!PROJECT!") do set "BASE=%%~nxF"
if not defined BASE set "BASE=!PROJECT!"
set "OUT=!OUT! 📁!CYAN!!BASE!!RST!"

:: get auto-compact window size: K / M (1000K -> 1M, 1500K stays 1500K)
:: if residue after dividing 1000 is 0, use 'M', if not, use K because "set /a" use only integer
set "SIZE="
set /a SR=CTX_SIZE %% 1000
if !CTX_SIZE! GEQ 1000 if !SR!==0 (
	set /a SM=CTX_SIZE/1000
	set "SIZE=!SM!M"
)
if not defined SIZE if !CTX_SIZE! GTR 0 set "SIZE=!CTX_SIZE!K"
:: "~" if the window estimate is still rough (context usage is under 10%)
if "!CTX_GUESSFLAG!"=="1" (set "CTX_GUESSFLAG=~") else set "CTX_GUESSFLAG="

:: get color by percentage for context
:: rate limits field is created after first prompt execution
set "CTXS="
if !CTX! GEQ 0 (
	call :pick C !CTX!
	set "CTXS=!C!!CTX!%%!RST!"
)
if defined SIZE set "CTXS=!CTXS! !DIM!(!CTX_GUESSFLAG!!SIZE!)!RST!"
if defined CTXS set "OUT=!OUT!!SEP!🧠!CTXS!"


:: 5 hours limit
if !FIVE! GEQ 0 (
	call :pick C !FIVE!
	set "OUT=!OUT!!SEP!⏳!C!!FIVE!%%!RST!/5h"
	if !FIVE_MIN! GEQ 0 (
		set /a H=FIVE_MIN/60, M=FIVE_MIN%%60
		set "OUT=!OUT! !DIM!(!H!h!M!m)!RST!"
	)
)

:: 7 days limit
if !SEVEN! GEQ 0 (
	call :pick C !SEVEN!
	set "OUT=!OUT!!SEP!📅!C!!SEVEN!%%!RST!/7d"
	if !SEVEN_MIN! GEQ 0 (
		set /a D7=SEVEN_MIN/1440, H7=SEVEN_MIN%%1440/60
		set "OUT=!OUT! !DIM!(!D7!d!H7!h)!RST!"
	)
)

echo !OUT!
exit /b

:: Select the color matching the percentage
:pick
if %2 GEQ 90 (set "%1=!RED!" & exit /b)
if %2 GEQ 50 (set "%1=!YELLOW!" & exit /b)
set "%1=!GREEN!"
exit /b
