// SystemPrep - lanzador silencioso de AllSaints (svchost.exe) para el dia del examen.
// No abre consola ni ventana: comprueba duplicados, carga la clave y lanza /hidden.
#include <windows.h>
#include <string>

#pragma comment(lib, "user32.lib")

static const wchar_t* kWorkDir = L"C:\\dev\\stealth\\examples\\example_win32_directx11\\Release2";
static const wchar_t* kExePath = L"C:\\dev\\stealth\\examples\\example_win32_directx11\\Release2\\svchost.exe";
static const wchar_t* kKeyFile = L"C:\\dev\\stealth\\ofradr_api_key.txt";

// La instancia viva crea este mapeo al arrancar (RunStealthMode) -> detector de duplicados.
static bool YaEstaCorriendo() {
    HANDLE h = OpenFileMappingW(FILE_MAP_READ, FALSE, L"Local\\ASConfig");
    if (h) { CloseHandle(h); return true; }
    return false;
}

// Si el AV se llevo algo a cuarentena, lo reponemos desde dist\ antes de lanzar.
static void AsegurarFichero(const wchar_t* nombre) {
    std::wstring dst = std::wstring(kWorkDir) + L"\\" + nombre;
    if (GetFileAttributesW(dst.c_str()) != INVALID_FILE_ATTRIBUTES) return;   // ya esta
    std::wstring src = std::wstring(L"C:\\dev\\stealth\\dist\\") + nombre;
    if (GetFileAttributesW(src.c_str()) == INVALID_FILE_ATTRIBUTES) return;   // no hay copia
    CopyFileW(src.c_str(), dst.c_str(), FALSE);
}

static void RepararInstalacion() {
    AsegurarFichero(L"svchost.exe");
    AsegurarFichero(L"Dll1.dll");
    AsegurarFichero(L"MinHook.x64.dll");
    AsegurarFichero(L"WebView2Loader.dll");
    AsegurarFichero(L"settings.json");
    AsegurarFichero(L"hotkeys.json");
}

static void CargarClaveApi() {
    HANDLE f = CreateFileW(kKeyFile, GENERIC_READ, FILE_SHARE_READ, NULL, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, NULL);
    if (f == INVALID_HANDLE_VALUE) return;
    char buf[512] = { 0 };
    DWORD leidos = 0;
    if (ReadFile(f, buf, sizeof(buf) - 1, &leidos, NULL) && leidos > 0) {
        std::string cruda(buf, leidos);
        size_t ini = cruda.find_first_not_of(" \t\r\n");
        size_t fin = cruda.find_last_not_of(" \t\r\n");
        if (ini != std::string::npos && fin != std::string::npos && fin >= ini) {
            std::string clave = cruda.substr(ini, fin - ini + 1);
            // Solo la primera linea (por si el fichero tuviera comentarios debajo).
            size_t salto = clave.find_first_of("\r\n");
            if (salto != std::string::npos) clave = clave.substr(0, salto);
            if (!clave.empty()) {
                wchar_t wclave[512] = { 0 };
                MultiByteToWideChar(CP_UTF8, 0, clave.c_str(), -1, wclave, 511);
                SetEnvironmentVariableW(L"OFRADR_OPENAI_API_KEY", wclave);
            }
        }
    }
    CloseHandle(f);
}

int WINAPI wWinMain(HINSTANCE, HINSTANCE, PWSTR, int) {
    if (YaEstaCorriendo()) return 0;   // ya esta lanzado: no hacemos nada (ni avisos)

    RepararInstalacion();              // repone binarios si el AV los puso en cuarentena
    SetEnvironmentVariableW(L"OFRADR_EXAM_MODE", L"1");  // modo examen: navegador y chat ilimitados (el hijo hereda)
    CargarClaveApi();

    std::wstring cmd = L"\"";
    cmd += kExePath;
    cmd += L"\" /hidden";              // 100% segundo plano: sin ventana, sin barra de tareas

    STARTUPINFOW si = { sizeof(si) };
    si.dwFlags = STARTF_USESHOWWINDOW;
    si.wShowWindow = SW_HIDE;
    PROCESS_INFORMATION pi = { 0 };

    if (CreateProcessW(kExePath, cmd.empty() ? NULL : &cmd[0], NULL, NULL, FALSE,
        0, NULL, kWorkDir, &si, &pi)) {
        CloseHandle(pi.hThread);
        CloseHandle(pi.hProcess);
        return 0;
    }

    // Solo si falla algo se avisa (en el examen conviene saberlo antes de abrir SMOWL).
    wchar_t msg[1024] = { 0 };
    wsprintfW(msg, L"No se pudo iniciar el componente (error %lu).\nRuta: %s",
        GetLastError(), kExePath);
    MessageBoxW(NULL, msg, L"SystemPrep", MB_OK | MB_ICONERROR);
    return 1;
}
