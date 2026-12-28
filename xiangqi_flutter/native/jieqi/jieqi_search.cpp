#include "jieqi_search.h"
#include <algorithm>

namespace JieqiCpp {

namespace {

enum TTFlag : uint8_t { TT_EXACT = 0, TT_ALPHA = 1, TT_BETA = 2 };
struct TTEntry { uint64_t key = 0; int16_t depth = -1; int16_t score = 0; uint8_t flag = 0; uint8_t from = 0; uint8_t to = 0; };

constexpr size_t TT_SIZE = 1 << 18;
std::vector<TTEntry> g_tt(TT_SIZE);
uint64_t g_zobrist[SQUARES][2][8][2];
uint64_t g_zobristSide;
bool g_zInit = false;

void initZobrist() {
    if (g_zInit) return;
    uint64_t s = 0x9E3779B97F4A7C15ULL;
    auto rnd = [&s]() { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return s; };
    for (int sq = 0; sq < SQUARES; ++sq)
        for (int sd = 0; sd < 2; ++sd)
            for (int t = 0; t < 8; ++t)
                for (int fd = 0; fd < 2; ++fd) g_zobrist[sq][sd][t][fd] = rnd();
    g_zobristSide = rnd();
    g_zInit = true;
}

} // namespace

JieqiSearcher::JieqiSearcher() { initZobrist(); }
void JieqiSearcher::resetHash() { std::fill(g_tt.begin(), g_tt.end(), TTEntry{}); }

uint64_t JieqiSearcher::computeHash(Side side) const {
    uint64_t h = (side == BLACK) ? g_zobristSide : 0ULL;
    for (int sq = 0; sq < SQUARES; ++sq) {
        const Cell& c = board_.cells[sq];
        if (c.side != NONE_SIDE) h ^= g_zobrist[sq][c.side][c.effectiveType()][c.isFaceDown ? 1 : 0];
    }
    return h;
}

int JieqiSearcher::evaluate(Side side) const {
    int sRed = 0, sBlk = 0;
    for (int sq = 0; sq < SQUARES; ++sq) {
        const Cell& c = board_.cells[sq];
        if (c.side == NONE_SIDE) continue;
        int val = 0, bonus = 0;
        int r = (c.side == RED) ? (sq / COLS) : (9 - (sq / COLS));
        int col = sq % COLS;
        if (c.isFaceDown) {
            val = board_.expectedHiddenVal[c.side];
            if (c.disguise == ADVISOR || c.disguise == ELEPHANT) val -= 20;
            else if (c.disguise == CHARIOT) val += 35;
        } else if (c.type == EMPTY) {
            val = board_.expectedHiddenVal[c.side] + 15;
        } else {
            val = PIECE_VALUES[c.type];
            if (c.type == SOLDIER && r <= 4) bonus = 40 + (4 - std::abs(col - 4)) * 6;
            else if (c.type == CHARIOT) bonus = 15 + (4 - std::abs(col - 4)) * 4;
            else if (c.type == HORSE && r <= 5) bonus = 25;
            else if (c.type == CANNON && col == 4) bonus = 20;
            else if ((c.type == ADVISOR || c.type == ELEPHANT) && c.isJieqiPiece && r <= 4) bonus = 25;
        }
        if (c.side == RED) sRed += (val + bonus); else sBlk += (val + bonus);
    }
    return (side == RED) ? (sRed - sBlk) : (sBlk - sRed);
}

void JieqiSearcher::scoreMoves(std::vector<Move>& moves, int ply, uint8_t ttF, uint8_t ttT) const {
    for (auto& m : moves) {
        if (m.from == ttF && m.to == ttT) { m.score = 100000; continue; }
        const Cell& tgt = board_.cells[m.to];
        const Cell& att = board_.cells[m.from];
        if (tgt.side != NONE_SIDE) {
            int vVal = tgt.isFaceDown ? board_.expectedHiddenVal[tgt.side] : PIECE_VALUES[tgt.type];
            int aVal = att.isFaceDown ? 300 : PIECE_VALUES[att.type];
            m.score = 10000 + vVal * 10 - aVal;
        } else {
            m.score = 0;
            if (ply < 64 && ((m.from == killerFrom_[ply][0] && m.to == killerTo_[ply][0]) ||
                             (m.from == killerFrom_[ply][1] && m.to == killerTo_[ply][1]))) m.score += 5000;
            if (att.isFaceDown && (att.disguise == ADVISOR || att.disguise == ELEPHANT)) m.score += 450;
        }
    }
    std::sort(moves.begin(), moves.end(), [](const Move& a, const Move& b) { return a.score > b.score; });
}

int JieqiSearcher::quiescence(Side side, int alpha, int beta, int qDepth) {
    if ((++nodes_ & 2047) == 0 && std::chrono::steady_clock::now() >= deadline_) stop_ = true;
    if (stop_) return 0;
    int pat = evaluate(side);
    if (pat >= beta) return beta;
    if (pat > alpha) alpha = pat;
    if (qDepth <= 0) return alpha;

    std::vector<Move> caps;
    board_.generatePseudoMoves(side, caps, true);
    scoreMoves(caps, 63, 255, 255);
    Side opp = (side == RED) ? BLACK : RED;
    for (const auto& m : caps) {
        UndoInfo u = board_.makeMove(m);
        if (board_.isKingInCheck(side)) { board_.unmakeMove(m, u); continue; }
        int sc = -quiescence(opp, -beta, -alpha, qDepth - 1);
        board_.unmakeMove(m, u);
        if (stop_) return 0;
        if (sc >= beta) return beta;
        if (sc > alpha) alpha = sc;
    }
    return alpha;
}

int JieqiSearcher::alphaBeta(Side side, int depth, int alpha, int beta, int ply) {
    if ((++nodes_ & 2047) == 0 && std::chrono::steady_clock::now() >= deadline_) stop_ = true;
    if (stop_) return 0;
    int origAlpha = alpha;
    uint64_t hash = computeHash(side);
    TTEntry& tt = g_tt[hash & (TT_SIZE - 1)];
    uint8_t ttF = 255, ttT = 255;
    if (tt.key == hash) {
        ttF = tt.from; ttT = tt.to;
        if (tt.depth >= depth && ply > 0) {
            if (tt.flag == TT_EXACT) return tt.score;
            if (tt.flag == TT_ALPHA && tt.score <= alpha) return alpha;
            if (tt.flag == TT_BETA && tt.score >= beta) return beta;
        }
    }
    if (depth <= 0) return quiescence(side, alpha, beta, 4);

    std::vector<Move> moves;
    board_.generatePseudoMoves(side, moves, false);
    scoreMoves(moves, ply, ttF, ttT);
    Side opp = (side == RED) ? BLACK : RED;
    int legal = 0, bestSc = -INF;
    Move bestM{0, 0, 0};

    for (const auto& m : moves) {
        UndoInfo u = board_.makeMove(m);
        if (board_.isKingInCheck(side)) { board_.unmakeMove(m, u); continue; }
        int sc = (++legal == 1) ? -alphaBeta(opp, depth - 1, -beta, -alpha, ply + 1)
                                : -alphaBeta(opp, depth - 1, -alpha - 1, -alpha, ply + 1);
        if (legal > 1 && sc > alpha && sc < beta && !stop_) sc = -alphaBeta(opp, depth - 1, -beta, -alpha, ply + 1);
        board_.unmakeMove(m, u);
        if (stop_) return 0;
        if (sc > bestSc) { bestSc = sc; bestM = m; }
        if (sc > alpha) alpha = sc;
        if (alpha >= beta) {
            if (board_.cells[m.to].side == NONE_SIDE && ply < 64) {
                killerFrom_[ply][1] = killerFrom_[ply][0]; killerTo_[ply][1] = killerTo_[ply][0];
                killerFrom_[ply][0] = m.from; killerTo_[ply][0] = m.to;
            }
            break;
        }
    }
    if (legal == 0) return -MATE_SCORE + ply;
    tt = TTEntry{hash, static_cast<int16_t>(depth), static_cast<int16_t>(bestSc),
                 static_cast<uint8_t>(bestSc <= origAlpha ? TT_ALPHA : (bestSc >= beta ? TT_BETA : TT_EXACT)),
                 static_cast<uint8_t>(bestM.from), static_cast<uint8_t>(bestM.to)};
    return bestSc;
}

std::string JieqiSearcher::findBestMove(const std::string& fen, int moveTimeMs, int maxDepth, const std::vector<std::string>& allowed) {
    Side side = RED;
    board_.parseFen(fen, side);
    std::vector<Move> pseudo, legal;
    board_.generatePseudoMoves(side, pseudo, false);
    for (const auto& m : pseudo) {
        UndoInfo u = board_.makeMove(m);
        bool chk = board_.isKingInCheck(side);
        board_.unmakeMove(m, u);
        if (!chk && (allowed.empty() || std::find(allowed.begin(), allowed.end(), JieqiBoard::moveToUcci(m)) != allowed.end()))
            legal.push_back(m);
    }
    if (legal.empty()) {
        for (const auto& m : pseudo) {
            UndoInfo u = board_.makeMove(m);
            if (!board_.isKingInCheck(side)) legal.push_back(m);
            board_.unmakeMove(m, u);
        }
    }
    if (legal.empty()) return "0000";
    Move best = legal.front();
    if (legal.size() == 1) return JieqiBoard::moveToUcci(best);

    deadline_ = std::chrono::steady_clock::now() + std::chrono::milliseconds(std::max(50, moveTimeMs - 25));
    stop_ = false;
    Side opp = (side == RED) ? BLACK : RED;

    for (int d = 1; d <= maxDepth; ++d) {
        int alpha = -INF, iterBestSc = -INF;
        Move iterBest = best;
        scoreMoves(legal, 0, static_cast<uint8_t>(best.from), static_cast<uint8_t>(best.to));
        for (const auto& m : legal) {
            UndoInfo u = board_.makeMove(m);
            int sc = -alphaBeta(opp, d - 1, -INF, -alpha, 1);
            board_.unmakeMove(m, u);
            if (stop_) break;
            if (sc > iterBestSc) { iterBestSc = sc; iterBest = m; }
            if (sc > alpha) alpha = sc;
        }
        if (stop_) break;
        best = iterBest;
        if (iterBestSc >= MATE_SCORE - 50) break;
    }
    return JieqiBoard::moveToUcci(best);
}

} // namespace JieqiCpp
