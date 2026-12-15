# Simple App

The Windows desktop app is a lightweight WPF front end for the existing
`Microsoft.PowerShell_profile.ps1` engine. It starts Windows PowerShell 5.1,
loads the repository profile, and sends entered commands to that same session.

## Windows

Download `simple-windows.zip` from the GitHub Releases page, extract the
whole ZIP into one folder, and run `Simple.exe`. Keep
`Microsoft.PowerShell_profile.ps1` and `Run-Simple.ps1` beside the EXE.

Windows PowerShell 5.1 is included with supported Windows versions. The app
does not replace or rewrite the profile.

## Android status

The current profile is a Windows PowerShell 5.1 profile and contains
Windows-specific commands. Microsoft does not list Android as a supported
PowerShell platform. This release therefore does not claim to provide a
native Android runtime. The Python port is not part of the app.
