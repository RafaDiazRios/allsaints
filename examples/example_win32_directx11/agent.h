#pragma once

#include <string>
#include <windows.h>

struct ImVec4;

namespace Agent {

struct Status {
    bool running = false;
    bool paused = false;
    std::string goal;
    std::string statusMessage;
    std::string targetProcess;
};

void Init(HWND hwnd);
void Shutdown();

bool IsExecuting();

void StartGoal(const std::string& goal);
void StopGoal();

Status GetStatus();

void RenderPage(const ImVec4& accentColor);
}
