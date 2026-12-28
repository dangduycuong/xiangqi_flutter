#pragma once
#include "jieqi_board.h"
#include <chrono>
#include <string>
#include <vector>

namespace JieqiCpp {

class JieqiSearcher {
public:
    JieqiSearcher();
    void resetHash();
    std::string findBestMove(const std::string& fen, int moveTimeMs, int maxDepth, const std::vector<std::string>& allowedMoves);

private:
    JieqiBoard board_;
    uint64_t nodes_ = 0;
    bool stop_ = false;
    std::chrono::steady_clock::time_point deadline_;
    int killerFrom_[64][2] = {};
    int killerTo_[64][2] = {};

    int evaluate(Side side) const;
    uint64_t computeHash(Side side) const;
    void scoreMoves(std::vector<Move>& moves, int ply, uint8_t ttFrom, uint8_t ttTo) const;
    int quiescence(Side side, int alpha, int beta, int qDepth);
    int alphaBeta(Side side, int depth, int alpha, int beta, int ply);
};

} // namespace JieqiCpp
