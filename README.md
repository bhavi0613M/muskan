# Valentines Project Server

This project serves the website files from the `.vscode` directory.

## Run the server

Open PowerShell in `C:\Users\TEMP\Desktop\Valentines` and run:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
.\server.ps1
```

Then open:

```
http://localhost:8000/
```

## Notes

- The server uses `.vscode/index.html` as the homepage.
- If you want to update the content, edit the files inside `.vscode`.
