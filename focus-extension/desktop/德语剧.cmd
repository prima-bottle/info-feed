@echo off
rem Double-click: open the German series player and continue the last episode.
rem If the player is already open, it switches to it and pauses/resumes.
set "U=chrome-extension://bggepjjbnbmbemblpdgcnicocmfipplo/player.html?auto=1"
set "C1=%ProgramFiles%\Google\Chrome\Application\chrome.exe"
set "C2=%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"
set "C3=%LocalAppData%\Google\Chrome\Application\chrome.exe"
if exist "%C1%" ( start "" "%C1%" "%U%" & exit /b )
if exist "%C2%" ( start "" "%C2%" "%U%" & exit /b )
if exist "%C3%" ( start "" "%C3%" "%U%" & exit /b )
start "" msedge "%U%"
