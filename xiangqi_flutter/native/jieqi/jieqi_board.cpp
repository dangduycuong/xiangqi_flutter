#include "jieqi_board.h"
#include <algorithm>
#include <cctype>
#include <sstream>

namespace JieqiCpp {

namespace {

PieceType charToType(char c) {
    switch (std::tolower(static_cast<unsigned char>(c))) {
        case 'k': return GENERAL;
        case 'a': return ADVISOR;
        case 'b': case 'e': return ELEPHANT;
        case 'n': case 'h': return HORSE;
        case 'r': return CHARIOT;
        case 'c': return CANNON;
        case 'p': return SOLDIER;
        default: return EMPTY;
    }
}

PieceType initDisguise(int sq, Side s) {
    int r = sq / COLS, c = sq % COLS;
    if ((s == BLACK && r == 0) || (s == RED && r == 9)) {
        if (c == 0 || c == 8) return CHARIOT;
        if (c == 1 || c == 7) return HORSE;
        if (c == 2 || c == 6) return ELEPHANT;
        if (c == 3 || c == 5) return ADVISOR;
        return GENERAL;
    }
    if (((s == BLACK && r == 2) || (s == RED && r == 7)) && (c == 1 || c == 7)) return CANNON;
    return SOLDIER;
}

} // namespace

void JieqiBoard::parseFen(const std::string& fen, Side& sideToMove) {
    for (int i = 0; i < SQUARES; ++i) cells[i] = Cell{};
    std::istringstream ss(fen);
    std::string boardPart, turnPart;
    ss >> boardPart >> turnPart;

    int sq = 0;
    for (size_t i = 0; i < boardPart.size() && sq < SQUARES; ++i) {
        char ch = boardPart[i];
        if (ch == '/') continue;
        if (std::isdigit(static_cast<unsigned char>(ch))) {
            sq += (ch - '0');
            continue;
        }
        Side s = std::isupper(static_cast<unsigned char>(ch)) ? RED : BLACK;
        char low = static_cast<char>(std::tolower(static_cast<unsigned char>(ch)));
        Cell cell;
        cell.side = s;
        if (low == 'u') {
            cell.isFaceDown = true;
            cell.isJieqiPiece = true;
            cell.disguise = initDisguise(sq, s);
        } else {
            cell.type = charToType(low);
            if (i + 1 < boardPart.size() && boardPart[i + 1] == '+') {
                cell.isJieqiPiece = true;
                ++i;
            } else {
                cell.isJieqiPiece = (cell.type != GENERAL);
            }
        }
        cells[sq++] = cell;
    }
    sideToMove = (turnPart == "b" || turnPart == "B") ? BLACK : RED;
    computeExpectedHiddenValues();
}

void JieqiBoard::computeExpectedHiddenValues() {
    const int initCnt[8] = {0, 0, 2, 2, 2, 2, 2, 5};
    for (int s = 0; s < 2; ++s) {
        int rev[8] = {0}, fd = 0;
        for (int sq = 0; sq < SQUARES; ++sq) {
            const Cell& c = cells[sq];
            if (c.side != s || c.type == GENERAL) continue;
            if (c.isFaceDown) fd++;
            else if (c.type >= ADVISOR && c.type <= SOLDIER) rev[c.type]++;
        }
        if (fd == 0) { expectedHiddenVal[s] = 300; continue; }
        int remVal = 0, remCnt = 0;
        for (int t = ADVISOR; t <= SOLDIER; ++t) {
            int rem = std::max(0, initCnt[t] - rev[t]);
            remVal += rem * PIECE_VALUES[t];
            remCnt += rem;
        }
        int avg = (remCnt > 0) ? (remVal / remCnt) : 310;
        expectedHiddenVal[s] = std::max(285, avg);
    }
}

UndoInfo JieqiBoard::makeMove(const Move& m) {
    UndoInfo u{cells[m.to], cells[m.from].isFaceDown, cells[m.from].type};
    cells[m.to] = cells[m.from];
    cells[m.from] = Cell{};
    if (cells[m.to].isFaceDown) {
        cells[m.to].isFaceDown = false;
        cells[m.to].type = EMPTY;
    }
    return u;
}

void JieqiBoard::unmakeMove(const Move& m, const UndoInfo& u) {
    cells[m.from] = cells[m.to];
    cells[m.from].isFaceDown = u.wasFaceDown;
    cells[m.from].type = u.oldType;
    cells[m.to] = u.captured;
}

std::string JieqiBoard::moveToUcci(const Move& m) {
    std::string s;
    s.push_back(static_cast<char>('a' + (m.from % COLS)));
    s.push_back(static_cast<char>('0' + (9 - (m.from / COLS))));
    s.push_back(static_cast<char>('a' + (m.to % COLS)));
    s.push_back(static_cast<char>('0' + (9 - (m.to / COLS))));
    return s;
}

} // namespace JieqiCpp
