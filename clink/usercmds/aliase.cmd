@echo off
REM change code page to view git status message properly
chcp 65001 > nul 2>&1

REM external editor for codex
set "EDITOR=nvim"

REM For claude code
set "CLAUDE_CODE_TMPDIR=%USERPROFILE%\Documents\ClaudeTemp"

REM clink library to load
set "CLINK_PATH=%USERPROFILE%\.config\Dotfiles\clink\clink_libs"
set "CLINK_PATH=%CLINK_PATH%;%USERPROFILE%\.config\Dotfiles\clink\clink_libs\clink-completions"
set "CLINK_PATH=%CLINK_PATH%;%USERPROFILE%\.config\Dotfiles\clink\clink_libs\clink-gizmos"
set "CLINK_THEMES_DIR=%USERPROFILE%\.config\Dotfiles\clink\themes"
set "CLINK_COLORTHEME=Minimal"

REM set komorebi environment variable
set KOMOREBI_CONFIG_HOME=%HOME%\.config\Dotfiles\komorebi
set WHKD_CONFIG_HOME=%HOME%\.config\Dotfiles\komorebi
:: if you want to use autohotkey for komorebi, don't install by scoop
set KOMOREBI_AHK_EXE=%HOME%\Program Files\AutoHotkey\v2\AutoHotkey64.exe

REM set EZA_COLOR for date(da)  [you must don't use double quotes]
set EZA_COLORS=da=38;2;90;241;188:*.pdf=38;2;255;100;100:*.pptx=38;2;255;150;100:*.PPTX=38;2;255;150;100:*.PPT=38;2;255;150;100:*.ppt=38;2;255;150;100:*.xlsx=38;2;200;255;200:*.xls=38;2;200;255;200:*.csv=38;2;200;255;200:*.lnk=38;2;255;255;150:

REM set lf environment variables
set LF_CONFIG_HOME=%HOME%\.config\Dotfiles

REM set yazi environment variables
REM set "YAZI_FILE_ONE=C:\Program Files\Git\usr\bin\file.exe"
set "YAZI_FILE_ONE=%USERPROFILE%\.config\installed\Git\usr\bin\file.exe"
set "YAZI_CONFIG_HOME=%HOME%\.config\Dotfiles\yazi"

REM set environment variables for z.lua
set _ZL_ADD_ONCE=1
set _ZL_MATCH_MODE=1
set _ZL_NO_CHECK=1

REM set environment variable for fzf
set FZF_DEFAULT_OPTS=^
--layout=reverse ^
--border ^
--color=hl:#FF0000,hl+:#00FF00 ^
--preview="bat --color=always {}" ^
--preview-window "down,50%%,hidden" ^
--bind=ctrl-j:up,^
ctrl-k:down,^
ctrl-d:half-page-down,^
ctrl-u:half-page-up,^
ctrl-l:forward-char,^
ctrl-h:backward-char,^
ctrl-a:beginning-of-line,^
ctrl-e:end-of-line,^
ctrl-i:toggle-preview,^
alt-k:preview-half-page-down,^
alt-j:preview-half-page-up

:: ========= for fzf.lua of clink ==========
:: --hidden : show hidden file, dot started file
:: --no-ignore : Apart from --hidden, fd ignores some files by its rules. like .gitignore, zip file etc..
::				 This option makes fd find all files without ignore.
:: --follow : it includes result of symlink directory files.
:: --exclude : exclude pattern
:: show relative path of files/directories for fzf_files() in fzf.lua to insert the result
set FZF_CTRL_T_COMMAND=fd --hidden --no-ignore --follow --exclude .git --color=never . $dir
:: show relative path of directories for fzf_files() in fzf.lua to go to the result
set FZF_ALT_C_COMMAND=fd --hidden --no-ignore --follow --type directory --exclude .git --color=never . $dir

REM bat config
set "BAT_CONFIG_DIR=%HOME%\.config\Dotfiles\bat"
set "BAT_CONFIG_PATH=%HOME%\.config\Dotfiles\bat\config"
:: theme cache update if bat is ok
where bat >nul 2>&1
if %errorlevel% equ 0 (
	bat cache --build >nul 2>&1
)

REM set environment variables for zoxide
set _ZO_DATA_DIR=%HOME%
doskey zl=zoxide query -ls $*
doskey z=z $*
doskey zi=zi $*


REM qutebrowser (QUTE_CONFIG_DIR / XDG_CONFIG_DIR cannot be recognized. it only is supported on linux)
doskey qutebrowser=qutebrowser --basedir %HOME%\.config\Dotfiles\qutebrowser

REM tig
set "TIGRC_USER=%USERPROFILE%\.config\Dotfiles\tig\.tigrc"

doskey ls=ls --color=always $*
doskey ll=eza --git --git-repos-no-status -al --icons=auto --sort=extension --time-style "+%%Y-%%m-%%d %%H:%%M:%%S" $*
doskey grep=grep -i --color=auto $*
doskey lf=lfcd $*
doskey nv=nvim -R -c "let g:no_man_maps = 1 | set ft=man" -


:: check package installed (use manually)
REM call check_package_installed.cmd

@echo on
