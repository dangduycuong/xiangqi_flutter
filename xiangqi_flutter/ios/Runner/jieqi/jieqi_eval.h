#pragma once
#include "jieqi_board.h"
#include <algorithm>
#include <cmath>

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

inline int evaluatePosition(const JieqiBoard& board, Side side) {
    int score[2] = {0, 0};
    int kingSq[2] = {-1, -1};
    int defenders[2] = {0, 0};

    for (int sq = 0; sq < SQUARES; ++sq) {
        const Cell& c = board.cells[sq];
        if (c.side == NONE_SIDE) continue;
        int s = c.side;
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
            if (c.disguise == ADVISOR || c.disguise == ELEPHANT) val -= 20;
            else if (c.disguise == CHARIOT) val += 35;
            score[s] += val;
            continue;
        }

        if (c.type == EMPTY) {
            score[s] += board.expectedHiddenVal[s] + 15;
            continue;
        }

        int val = PIECE_VALUES[c.type];
        int bonus = 0;
        if (c.type == SOLDIER) bonus = PST_SOLDIER[r][col] * 2;
        else if (c.type == HORSE) bonus = PST_HORSE[r][col] * 2;
        else if (c.type == CHARIOT) bonus = (9 - r) * 3 + (4 - std::abs(col - 4)) * 5;
        else if (c.type == CANNON) bonus = (col == 4 ? 25 : 0) + (r <= 4 ? 15 : 0);
        else if (c.type == ADVISOR || c.type == ELEPHANT) {
            if (r >= 7 && col >= 2 && col <= 6) { defenders[s]++; bonus = 20; }
            else if (c.isJieqiPiece && r <= 4) bonus = 30;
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
            if (c.type == CHARIOT || c.type == HORSE || c.type == CANNON || c.type == SOLDIER) {
                int dist = std::abs(sq / COLS - kr) + std::abs(sq % COLS - kc);
                if (dist <= 4) attackersNearKing++;
            }
        }
        if (defenders[s] == 0 && attackersNearKing > 0) score[s] -= attackersNearKing * 55;
        else score[s] -= attackersNearKing * 20;
    }

    return (side == RED) ? (score[RED] - score[BLACK]) : (score[BLACK] - score[RED]);
}

} // namespace JieqiCpp
