#pragma once
#include <cstdint>

namespace JieqiCpp {

constexpr int ROWS = 10;
constexpr int COLS = 9;
constexpr int SQUARES = 90;
constexpr int INF = 30000;
constexpr int MATE_SCORE = 29000;

enum Side : int { RED = 0, BLACK = 1, NONE_SIDE = 2 };

enum PieceType : int {
    EMPTY = 0,
    GENERAL = 1,
    ADVISOR = 2,
    ELEPHANT = 3,
    HORSE = 4,
    CHARIOT = 5,
    CANNON = 6,
    SOLDIER = 7
};

struct Cell {
    Side side = NONE_SIDE;
    PieceType type = EMPTY;
    PieceType disguise = EMPTY;
    bool isFaceDown = false;
    bool isJieqiPiece = false;

    PieceType effectiveType() const {
        return (isFaceDown && disguise != EMPTY) ? disguise : type;
    }

    bool canFullBoardAdvisorElephant() const {
        return !isFaceDown && type != GENERAL && isJieqiPiece;
    }
};

struct Move {
    int from = 0;
    int to = 0;
    int score = 0;
};

struct UndoInfo {
    Cell captured;
    bool wasFaceDown = false;
    PieceType oldType = EMPTY;
};

constexpr int PIECE_VALUES[8] = {0, 10000, 220, 210, 430, 950, 480, 130};

inline bool isInside(int r, int c) {
    return r >= 0 && r < ROWS && c >= 0 && c < COLS;
}

inline bool isInPalace(int r, int c, Side side) {
    if (c < 3 || c > 5) return false;
    return (side == RED) ? (r >= 7 && r <= 9) : (r >= 0 && r <= 2);
}

} // namespace JieqiCpp
