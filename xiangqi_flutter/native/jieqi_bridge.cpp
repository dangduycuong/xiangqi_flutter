#include <condition_variable>
#include <cstring>
#include <iostream>
#include <memory>
#include <mutex>
#include <pthread.h>
#include <queue>
#include <streambuf>
#include <string>

#include "bitboard.h"
#include "endgame.h"
#include "piece.h"
#include "position.h"
#include "psqt.h"
#include "search.h"
#include "thread.h"
#include "tt.h"
#include "tune.h"
#include "uci.h"
#include "variant.h"
#include "xboard.h"

#if defined(_WIN32)
#define FFI_EXPORT extern "C" __declspec(dllexport)
#else
#define FFI_EXPORT extern "C" __attribute__((visibility("default"))) __attribute__((used))
#endif

namespace {

class QueueInputBuf : public std::streambuf {
public:
    void push_line(const std::string& line) {
        std::lock_guard<std::mutex> lock(mtx_);
        queue_.push(line + "\n");
        cv_.notify_one();
    }

protected:
    int_type underflow() override {
        if (gptr() < egptr()) {
            return traits_type::to_int_type(*gptr());
        }
        std::unique_lock<std::mutex> lock(mtx_);
        cv_.wait(lock, [this] { return !queue_.empty(); });
        current_ = std::move(queue_.front());
        queue_.pop();
        setg(current_.data(), current_.data(), current_.data() + current_.size());
        return traits_type::to_int_type(*gptr());
    }

private:
    std::mutex mtx_;
    std::condition_variable cv_;
    std::queue<std::string> queue_;
    std::string current_;
};

class QueueOutputBuf : public std::streambuf {
public:
    void push_direct(const std::string& line) {
        std::lock_guard<std::mutex> lock(mtx_);
        lines_.push(line);
        cv_.notify_one();
    }

    std::string pop_line() {
        std::unique_lock<std::mutex> lock(mtx_);
        cv_.wait(lock, [this] { return !lines_.empty(); });
        std::string line = std::move(lines_.front());
        lines_.pop();
        return line;
    }

protected:
    int_type overflow(int_type ch) override {
        if (ch != traits_type::eof()) {
            char c = static_cast<char>(ch);
            if (c == '\n') {
                std::lock_guard<std::mutex> lock(mtx_);
                lines_.push(std::move(buffer_));
                buffer_.clear();
                cv_.notify_one();
            } else if (c != '\r') {
                buffer_.push_back(c);
            }
        }
        return ch;
    }

private:
    std::mutex mtx_;
    std::condition_variable cv_;
    std::queue<std::string> lines_;
    std::string buffer_;
};

QueueInputBuf* g_in_buf = nullptr;
QueueOutputBuf* g_out_buf = nullptr;
bool g_initialized = false;
std::mutex g_init_mtx;
std::string g_last_read_line;

void* engine_thread_entry(void* arg) {
    std::string* dir_ptr = static_cast<std::string*>(arg);
    std::string dir_str = *dir_ptr;
    delete dir_ptr;

    using namespace Stockfish;
    g_out_buf->push_direct("info string cpp_step_1_start");
    std::string arg0 = dir_str + "/fairy-stockfish";
    char* argv_arr[2] = { const_cast<char*>(arg0.c_str()), nullptr };

    pieceMap.init();
    variants.init();
    g_out_buf->push_direct("info string cpp_step_2_variants");
    CommandLine::init(1, argv_arr);
    UCI::init(Options);
    Tune::init(Options);
    PSQT::init(variants.find(Options["UCI_Variant"])->second);
    Bitboards::init();
    Position::init();
    Bitbases::init();
    Endgames::init();
    g_out_buf->push_direct("info string cpp_step_3_loop");
    UCIEngine uci(1, argv_arr);
    uci.loop();
    return nullptr;
}

}  // namespace

FFI_EXPORT void jieqi_init(const char* working_dir) {
    std::lock_guard<std::mutex> lock(g_init_mtx);
    if (g_initialized) return;

    g_in_buf = new QueueInputBuf();
    g_out_buf = new QueueOutputBuf();

    std::ios::sync_with_stdio(false);
    std::cin.tie(nullptr);
    std::cout.tie(nullptr);
    std::cin.rdbuf(g_in_buf);
    std::cout.rdbuf(g_out_buf);

    std::string* dir_str = new std::string(working_dir ? working_dir : ".");

    pthread_t tid;
    pthread_attr_t attr;
    pthread_attr_init(&attr);
    pthread_attr_setstacksize(&attr, 8 * 1024 * 1024);
    pthread_attr_setdetachstate(&attr, PTHREAD_CREATE_DETACHED);
    pthread_create(&tid, &attr, engine_thread_entry, dir_str);
    pthread_attr_destroy(&attr);

    g_initialized = true;
}

FFI_EXPORT void jieqi_send(const char* command) {
    if (!g_initialized || !g_in_buf || !command) return;
    g_in_buf->push_line(std::string(command));
}

FFI_EXPORT const char* jieqi_read_line() {
    if (!g_initialized || !g_out_buf) return "";
    g_last_read_line = g_out_buf->pop_line();
    return g_last_read_line.c_str();
}
