#include "jieqi/jieqi_search.h"
#include <condition_variable>
#include <mutex>
#include <queue>
#include <sstream>
#include <string>
#include <thread>
#include <vector>

#if defined(_WIN32)
#define FFI_EXPORT extern "C" __declspec(dllexport)
#else
#define FFI_EXPORT extern "C" __attribute__((visibility("default"))) __attribute__((used))
#endif

namespace {
std::mutex g_inMtx, g_outMtx, g_initMtx;
std::condition_variable g_inCv, g_outCv;
std::queue<std::string> g_inQ, g_outQ;
bool g_init = false;
std::string g_lastLine;

void pushLine(const std::string& line) {
    std::lock_guard<std::mutex> lock(g_outMtx);
    g_outQ.push(line);
    g_outCv.notify_all();
}
} // namespace

FFI_EXPORT void jieqi_init(const char* working_dir) {
    (void)working_dir;
    std::lock_guard<std::mutex> lock(g_initMtx);
    if (g_init) return;

    std::thread([]() {
        JieqiCpp::JieqiSearcher searcher;
        std::string curFen;
        while (true) {
            std::string cmd;
            {
                std::unique_lock<std::mutex> lk(g_inMtx);
                g_inCv.wait(lk, [] { return !g_inQ.empty(); });
                cmd = std::move(g_inQ.front());
                g_inQ.pop();
            }
            while (!cmd.empty() && (cmd.back() == '\n' || cmd.back() == '\r')) cmd.pop_back();
            if (cmd == "quit") break;
            if (cmd == "uci") { pushLine("id name JieqiCppEngine 1.0"); pushLine("uciok"); }
            else if (cmd == "isready") { pushLine("readyok"); }
            else if (cmd == "ucinewgame") { searcher.resetHash(); }
            else if (cmd.rfind("position fen ", 0) == 0) { curFen = cmd.substr(13); }
            else if (cmd.rfind("go", 0) == 0) {
                int timeMs = 800, maxD = 7;
                std::vector<std::string> allowed;
                std::istringstream ss(cmd);
                std::string tok;
                while (ss >> tok) {
                    if (tok == "movetime") ss >> timeMs;
                    else if (tok == "depth") ss >> maxD;
                    else if (tok == "searchmoves") { std::string mv; while (ss >> mv) allowed.push_back(mv); }
                }
                pushLine("bestmove " + searcher.findBestMove(curFen, timeMs, maxD, allowed));
            }
        }
    }).detach();
    g_init = true;
}

FFI_EXPORT void jieqi_send(const char* command) {
    if (!g_init || !command) return;
    std::lock_guard<std::mutex> lock(g_inMtx);
    g_inQ.push(std::string(command));
    g_inCv.notify_one();
}

FFI_EXPORT const char* jieqi_read_line() {
    if (!g_init) return "";
    std::unique_lock<std::mutex> lock(g_outMtx);
    g_outCv.wait(lock, [] { return !g_outQ.empty(); });
    g_lastLine = std::move(g_outQ.front());
    g_outQ.pop();
    return g_lastLine.c_str();
}
