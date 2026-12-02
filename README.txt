AAPG MISSION EDITOR FIX (unofficial)
====================================

WHAT THIS IS
A small patch that lets the Mission Editor in America's Army: Proving Grounds run on modern 64-bit Windows 10 and 11.

THE PROBLEM
If you tried to open the Mission Editor from Steam, you got one of these:
- A splash screen, then a white window, then a silent crash back to the desktop.
- If it got further, an error box saying "Set property 'System.Windows.ResourceDictionary.Source' threw an
  exception" and "The URI references a resource outside the current XPS package."

WHAT THE PATCH DOES
It fixes two small mistakes in AAMissionEditor.exe. Each fix changes a single instruction in the program:

1. The crash. The editor takes a number from Windows and squeezes it into a smaller number type. That worked on
   old 32-bit systems, but on 64-bit Windows the number doesn't fit, and the editor crashes. The patch makes it
   convert the number safely.
2. The error box. The editor loads its screens using a web-style address built from its own file path. Windows
   reads that address as an XPS document and blocks the screens it needs from loading. The patch removes that
   step, so the screens load normally.

In total, the patcher changes 10 bytes in one file. It doesn't include or share any of the game's files.

HOW TO INSTALL
1. Make sure America's Army: Proving Grounds is installed through Steam.
2. Close the game and the Mission Editor. Leave Steam running.
3. Unzip this folder somewhere easy to find, like your Desktop.
4. Double-click Apply_Patch.bat.
5. Windows asks if you want to allow it to make changes. Click Yes.
6. A black window appears. Wait until it says "Done. The Mission Editor is patched." Then press any key.

That's it. You only do this once, unless Steam updates or repairs the game (see GOOD TO KNOW).

HOW TO USE
After installing the patch, open the Mission Editor the way you always have: through Steam, using the launcher's
small editor option. It should now open and stay open. To check, create a map from the New Map screen.

What's inside:
- Apply_Patch.bat       The one you double-click to install the patch. It asks Windows for administrator
                        permission, then starts Patch.ps1.
- Restore_Original.bat  The undo button. Double-click it to put your original, unpatched editor file back.
- Patch.ps1             The script that does the work. Both .bat files run it, so keep it in the same folder.
                        It's plain text, so you can open it in Notepad and read exactly what it does.
- README.txt            This file.

How the patch works, step by step:
1. It finds your game folder by looking through your Steam libraries. If it can't find it, it asks you to paste
   the path to AAMissionEditor.exe.
2. It checks that your editor file is the exact version this patch was made for.
3. It saves a backup copy next to it, called AAMissionEditor.exe.original.
4. It changes the two instructions and saves the file.

If your editor file is a different version, or is already patched, the patcher tells you and doesn't change anything.

To undo the patch: double-click Restore_Original.bat. It copies your backup back over the patched file.

GOOD TO KNOW
- Steam updates undo it. An update or "Verify integrity of game files" puts the original file back. Just run
  Apply_Patch.bat again.
- Windows may show a warning when you run a downloaded .bat file. That's normal for files downloaded from the
  internet. You can read Patch.ps1 first if you want to see what it does.
- Tested on Windows 11 with an RTX 4090.

CREDITS AND DISCLAIMER
The fix was found and built with the help of Claude (Anthropic's AI assistant), using Claude Sonnet 5.5
(claude-sonnet-5-5) through Claude Code, with a lot of testing and debugging by the project author on a real PC.

This is an unofficial fan patch. It isn't made by, or connected to, the game's developers or the U.S. Army.
Use it at your own risk.
