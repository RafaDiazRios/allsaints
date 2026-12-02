@echo off
powershell -ExecutionPolicy Bypass -File C:/dev/stealth/Analyze_Dll1.ps1 > C:/temp/dll1_out.txt 2>&1
type C:/temp/dll1_out.txt