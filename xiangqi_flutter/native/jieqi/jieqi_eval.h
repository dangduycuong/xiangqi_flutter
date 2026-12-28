#pragma once
#include "jieqi_board.h"
#include <algorithm>
#include <cmath>
#include <cstring>

namespace JieqiCpp {

constexpr int PST_SOLDIER[10][9] = {
    { 9,  9,  9, 11, 13, 11,  9,  9,  9},
    {19, 24, 34, 42, 44, 42, 34, 24, 19},
    {19, 24, 32, 37, 37, 37, 32, 24, 19},
    {19, 23, 27, 29, 30, 29, 27, 23, 19},
    {14, 18, 20, 27, 29, 27, 20, 18, 14},
    { 7,  0, 13,  0, 16,  0, 13,  0,  7},
    { 7,  0,  7,  0, 15,  0,  7,  0,  7},
    { 0,  0,  0,  0,  0,  0,  0,  0,  0},
    { 0,  0,  0,  0,  0,  0,  0,  0,  0},
    { 0,  0,  0,  0,  0,  0,  0,  0,  0}
};

constexpr int PST_HORSE[10][9] = {
    { 0, -3,  5,  4,  2,  4,  5, -3,  0},
    {-3,  2,  4,  6, 10,  6,  4,  2, -3},
    { 4,  6, 10, 15, 16, 15, 10,  6,  4},
    { 2, 10, 13, 14, 15, 14, 13, 10,  2},
    { 2, 12, 11, 15, 16, 15, 11, 12,  2},
    { 0,  5,  7,  7, 14,  7,  7,  5,  0},
    { 0,  2,  4,  4, -2,  4,  4,  2,  0},
    { 0, -2,  4,  0, -5,  0,  4, -2,  0},
    { 0, -3,  2,  0,  2,  0,  2, -3,  0},
    { 0, -3,  0,  0,  0,  0,  0, -3,  0}
};

inline void buildAttackMaps(const JieqiBoard& b, uint8_t atkCnt[2][SQUARES], int minAttackerVal[2][SQUARES]) {
    std::memset(atkCnt, 0, 2 * SQUARES);
    for (int s = 0; s < 2; ++s)
        for (int i = 0; i < SQUARES; ++i) minAttackerVal[s][i] = 9999;

    constexpr int ORTHO[4][2] = {{-1, 0}, {1, 0}, {0, -1}, {0, 1}};
    constexpr int DIAG[4][2] = {{-1, -1}, {-1, 1}, {1, -1}, {1, 1}};
    constexpr int ELEPH[4][2] = {{-2, -2}, {-2, 2}, {2, -2}, {2, 2}};
    constexpr int HORSE_S[8][4] = {
        {-2, -1, -1, 0}, {-2, 1, -1, 0}, {2, -1, 1, 0}, {2, 1, 1, 0},
        {-1, -2, 0, -1}, {1, -2, 0, -1}, {-1, 2, 0, 1}, {1, 2, 0, 1}
    };

    for (int sq = 0; sq < SQUARES; ++sq) {
        const Cell& p = b.cells[sq];
        if (p.side == NONE_SIDE) continue;
        int s = p.side;
        int r = sq / COLS, c = sq % COLS;
        PieceType et = p.effectiveType();
        int pVal = p.isFaceDown ? 300 : ((et == EMPTY) ? 310 : PIECE_VALUES[et]);
        bool fullAE = p.canFullBoardAdvisorElephant();

        auto mark = [&](int nr, int nc) {
            if (!isInside(nr, nc)) return;
            int to = nr * COLS + nc;
            atkCnt[s][to]++;
            if (pVal < minAttackerVal[s][to]) minAttackerVal[s][to] = pVal;
        };

        if (et == GENERAL) {
            for (auto& d : ORTHO) if (isInPalace(r + d[0], c + d[1], static_cast<Side>(s))) mark(r + d[0], c + d[1]);
        } else if (et == ADVISOR) {
            for (auto& d : DIAG) if (fullAE || isInPalace(r + d[0], c + d[1], static_cast<Side>(s))) mark(r + d[0], c + d[1]);
        } else if (et == ELEPHANT) {
            for (auto& d : ELEPH) {
                int nr = r + d[0], nc = c + d[1];
                if (!fullAE && ((s == RED && nr < 5) || (s == BLACK && nr > 4))) continue;
                if (isInside(nr, nc) && b.cells[(r + d[0] / 2) * COLS + (c + d[1] / 2)].side == NONE_SIDE) mark(nr, nc);
            }
        } else if (et == HORSE) {
            for (auto& h : HORSE_S) {
                if (isInside(r + h[0], c + h[1]) && b.cells[(r + h[2]) * COLS + (c + h[3])].side == NONE_SIDE)
                    mark(r + h[0], c + h[1]);
            }
        } else if (et == CHARIOT) {
            for (auto& d : ORTHO) {
                for (int nr = r + d[0], nc = c + d[1]; isInside(nr, nc); nr += d[0], nc += d[1]) {
                    mark(nr, nc);
                    if (b.cells[nr * COLS + nc].side != NONE_SIDE) break;
                }
            }
        } else if (et == CANNON) {
            for (auto& d : ORTHO) {
                bool mount = false;
                for (int nr = r + d[0], nc = c + d[1]; isInside(nr, nc); nr += d[0], nc += d[1]) {
                    if (!mount) {
                        if (b.cells[nr * COLS + nc].side != NONE_SIDE) mount = true;
                    } else {
                        mark(nr, nc);
                        if (b.cells[nr * COLS + nc].side != NONE_SIDE) break;
                    }
                }
            }
        } else if (et == SOLDIER) {
            mark(r + ((s == RED) ? -1 : 1), c);
            if ((s == RED) ? (r <= 4) : (r >= 5)) { mark(r, c - 1); mark(r, c + 1); }
        } else if (et == EMPTY) {
            mark(r + ((s == RED) ? -1 : 1), c);
            mark(r, c - 1); mark(r, c + 1);
            for (auto& d : DIAG) mark(r + d[0], c + d[1]);
        }
    }
}

inline int evaluatePosition(const JieqiBoard& board, Side side) {
    uint8_t atkCnt[2][SQUARES];
    int minAtk[2][SQUARES];
    buildAttackMaps(board, atkCnt, minAtk);

    int score[2] = {0, 0};
    int kingSq[2] = {-1, -1};
    int defenders[2] = {0, 0};

    for (int sq = 0; sq < SQUARES; ++sq) {
        const Cell& c = board.cells[sq];
        if (c.side == NONE_SIDE) continue;
        int s = c.side, opp = 1 - s;
        int r = (s == RED) ? (sq / COLS) : (9 - (sq / COLS));
        int col = sq % COLS;

        if (!c.isFaceDown && c.type == GENERAL) {
            kingSq[s] = sq;
            if (col != 4) score[s] -= 15;
            if (r < 9) score[s] -= 20;
            continue;
        }

        if (c.isFaceDown) {
            int val = board.expectedHiddenVal[s];
            if (c.disguise == CHARIOT) val = 680;
            else if (c.disguise == CANNON) val = 460;
            else if (c.disguise == HORSE) val = 360;
            else if (c.disguise == ADVISOR || c.disguise == ELEPHANT) val -= 45;
            else if (c.disguise == SOLDIER) val -= 20;
            if (atkCnt[opp][sq] > 0 && atkCnt[s][sq] == 0) val -= 120;
            score[s] += val;
            continue;
        }

        if (c.type == EMPTY) {
            int val = board.expectedHiddenVal[s] + 40;
            if (atkCnt[opp][sq] > 0 && atkCnt[s][sq] == 0) val -= 130;
            score[s] += val;
            continue;
        }

        int val = PIECE_VALUES[c.type];
        int bonus = 0;
        if (c.type == SOLDIER) bonus = PST_SOLDIER[r][col] * 2;
        else if (c.type == HORSE) bonus = PST_HORSE[r][col] * 2;
        else if (c.type == CHARIOT) bonus = (9 - r) * 4 + (4 - std::abs(col - 4)) * 6;
        else if (c.type == CANNON) bonus = (col == 4 ? 30 : 0) + (r <= 4 ? 15 : 0);
        else if (c.type == ADVISOR || c.type == ELEPHANT) {
            if (r >= 7 && col >= 2 && col <= 6) { defenders[s]++; bonus = 25; }
            else if (c.isJieqiPiece && r <= 4) bonus = 40;
        }

        if (atkCnt[opp][sq] > 0) {
            if (atkCnt[s][sq] == 0) bonus -= (val * 9) / 10;
            else if (minAtk[opp][sq] < val) bonus -= (val - minAtk[opp][sq]) / 2;
        }
        score[s] += val + bonus;
    }

    for (int s = 0; s < 2; ++s) {
        if (kingSq[s] == -1) continue;
        int kr = kingSq[s] / COLS, kc = kingSq[s] % COLS, opp = 1 - s;
        int attackersNearKing = 0;
        for (int sq = 0; sq < SQUARES; ++sq) {
            const Cell& c = board.cells[sq];
            if (c.side != opp || c.isFaceDown) continue;
            if (c.type == CHARIOT || c.type == HORSE || c.type == CANNON || c.type == SOLDIER ||
                (c.isJieqiPiece && (c.type == ADVISOR || c.type == ELEPHANT))) {
                int dist = std::abs(sq / COLS - kr) + std::abs(sq % COLS - kc);
                if (dist <= 4) attackersNearKing++;
            }
        }
        if (defenders[s] == 0 && attackersNearKing > 0) score[s] -= attackersNearKing * 110;
        else score[s] += defenders[s] * 35 - attackersNearKing * 24;
    }

    return (side == RED) ? (score[RED] - score[BLACK]) : (score[BLACK] - score[RED]);
}

} // namespace JieqiCpp
