
Install as per below

## Requirements

- Windows 10 or later
- Visual Studio 2022 with the **Desktop development with C++** workload
- MSVC v143 toolset
- Windows 10/11 SDK with DirectX 11 development libraries
- WebView2 Runtime
- NuGet, or Visual Studio's NuGet package restore support

The checked-in Visual Studio project is configured for Win32 and x64. x64 is recommended.

## Restore dependencies

From the repository root, restore the native NuGet packages declared in
`examples/example_win32_directx11/packages.config`:

```powershell
nuget restore examples\imgui_examples.sln -PackagesDirectory examples\packages
```

Alternatively, open the solution in Visual Studio and choose **Restore NuGet
Packages** if prompted.

The restore provides nlohmann/json and the Microsoft WebView2 SDK used by the
project.

## Build with Visual Studio

1. Open `examples/imgui_examples.sln`.
2. Select the `example_win32_directx11` project.
3. Select `Release` and `x64`.
4. Choose **Build → Build Solution**.

The Release executable is written to:

```text
examples\example_win32_directx11\Release\hope.exe
```

For a debug build, choose `Debug|x64`; the output is written to
`examples\example_win32_directx11\Debug\example_win32_directx11.exe`.

## Build from a Developer Command Prompt

Run the following from a Visual Studio Developer Command Prompt:

```bat
msbuild examples\imgui_examples.sln /m /p:Configuration=Release /p:Platform=x64
```

## Runtime configuration

This local build does not use Supabase or Telegram. Provider and ChatGPT network features are still present and may contact their configured services. To use the OpenAI API provider, set `OFRADR_OPENAI_API_KEY` in the environment before launching; when present, the app selects OpenAI and fetches its available models. The key is read from the environment and is not written to source or settings files.

```powershell
$env:OFRADR_OPENAI_API_KEY = "your-openai-api-key"
& ".\examples\example_win32_directx11\Release\hope.exe"
```

Keep provider credentials outside the repository. Local OAuth session data is written to `oauth.json`, which is ignored by Git.

## Licensing

Original project code is covered by [LICENSE](LICENSE). Third-party components
remain under their upstream licenses; see
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
