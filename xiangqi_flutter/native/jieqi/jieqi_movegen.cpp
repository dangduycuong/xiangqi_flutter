#include "jieqi_board.h"
#include <algorithm>

namespace JieqiCpp {

namespace {
constexpr int ORTHO[4][2] = {{-1, 0}, {1, 0}, {0, -1}, {0, 1}};
constexpr int DIAG[4][2] = {{-1, -1}, {-1, 1}, {1, -1}, {1, 1}};
constexpr int ELEPH[4][2] = {{-2, -2}, {-2, 2}, {2, -2}, {2, 2}};
constexpr int HORSE_STEPS[8][4] = {
    {-2, -1, -1, 0}, {-2, 1, -1, 0}, {2, -1, 1, 0}, {2, 1, 1, 0},
    {-1, -2, 0, -1}, {1, -2, 0, -1}, {-1, 2, 0, 1}, {1, 2, 0, 1}
};
} // namespace

bool JieqiBoard::isKingInCheck(Side side) const {
    int myK = -1, enK = -1;
    for (int sq = 0; sq < SQUARES; ++sq) {
        const Cell& c = cells[sq];
        if (!c.isFaceDown && c.type == GENERAL) {
            if (c.side == side) myK = sq; else enK = sq;
        }
    }
    if (myK == -1 || enK == -1) return true;

    if ((myK % COLS) == (enK % COLS)) {
        int col = myK % COLS, r1 = std::min(myK / COLS, enK / COLS), r2 = std::max(myK / COLS, enK / COLS);
        bool blocked = false;
        for (int r = r1 + 1; r < r2; ++r) {
            if (cells[r * COLS + col].side != NONE_SIDE) { blocked = true; break; }
        }
        if (!blocked) return true;
    }

    Side enemy = (side == RED) ? BLACK : RED;
    int kr = myK / COLS, kc = myK % COLS;

    for (auto& d : ORTHO) {
        int r = kr + d[0], c = kc + d[1], scr = 0;
        while (isInside(r, c)) {
            const Cell& cell = cells[r * COLS + c];
            if (cell.side != NONE_SIDE) {
                if (cell.side == enemy) {
                    PieceType et = cell.effectiveType();
                    if ((scr == 0 && et == CHARIOT) || (scr == 1 && et == CANNON)) return true;
                }
                if (++scr > 1) break;
            }
            r += d[0]; c += d[1];
        }
    }

    for (auto& h : HORSE_STEPS) {
        int hr = kr + h[0], hc = kc + h[1], lr = kr + h[2], lc = kc + h[3];
        if (isInside(hr, hc) && cells[lr * COLS + lc].side == NONE_SIDE) {
            const Cell& cell = cells[hr * COLS + hc];
            if (cell.side == enemy && cell.effectiveType() == HORSE) return true;
        }
    }

    int pr = kr + ((side == RED) ? -1 : 1);
    if (isInside(pr, kc) && cells[pr * COLS + kc].side == enemy && cells[pr * COLS + kc].effectiveType() == SOLDIER) return true;
    for (int dc : {-1, 1}) {
        if (isInside(kr, kc + dc) && cells[kr * COLS + kc + dc].side == enemy &&
            cells[kr * COLS + kc + dc].effectiveType() == SOLDIER &&
            ((enemy == RED) ? (kr <= 4) : (kr >= 5))) return true;
    }

    for (auto& d : DIAG) {
        int ar = kr + d[0], ac = kc + d[1];
        if (isInside(ar, ac) && cells[ar * COLS + ac].side == enemy &&
            cells[ar * COLS + ac].effectiveType() == ADVISOR &&
            (cells[ar * COLS + ac].canFullBoardAdvisorElephant() || isInPalace(kr, kc, enemy))) return true;
        int er = kr + d[0] * 2, ec = kc + d[1] * 2, eyer = kr + d[0], eyec = kc + d[1];
        if (isInside(er, ec) && cells[eyer * COLS + eyec].side == NONE_SIDE &&
            cells[er * COLS + ec].side == enemy && cells[er * COLS + ec].effectiveType() == ELEPHANT &&
            cells[er * COLS + ec].canFullBoardAdvisorElephant()) return true;
    }
    return false;
}

void JieqiBoard::generatePseudoMoves(Side side, std::vector<Move>& moves, bool capturesOnly) const {
    for (int sq = 0; sq < SQUARES; ++sq) {
        const Cell& p = cells[sq];
        if (p.side != side) continue;
        int r = sq / COLS, c = sq % COLS;
        PieceType et = p.effectiveType();
        bool fullAE = p.canFullBoardAdvisorElephant();

        auto push = [&](int nr, int nc) {
            if (!isInside(nr, nc)) return;
            int to = nr * COLS + nc;
            if (cells[to].side == side) return;
            if (capturesOnly && cells[to].side == NONE_SIDE) return;
            moves.push_back(Move{sq, to, 0});
        };

        if (et == GENERAL) {
            for (auto& d : ORTHO) if (isInPalace(r + d[0], c + d[1], side)) push(r + d[0], c + d[1]);
        } else if (et == ADVISOR) {
            for (auto& d : DIAG) if (fullAE || isInPalace(r + d[0], c + d[1], side)) push(r + d[0], c + d[1]);
        } else if (et == ELEPHANT) {
            for (auto& d : ELEPH) {
                int nr = r + d[0], nc = c + d[1];
                if (!fullAE && ((side == RED && nr < 5) || (side == BLACK && nr > 4))) continue;
                if (isInside(nr, nc) && cells[(r + d[0] / 2) * COLS + (c + d[1] / 2)].side == NONE_SIDE) push(nr, nc);
            }
        } else if (et == HORSE) {
            for (auto& h : HORSE_STEPS) {
                if (isInside(r + h[0], c + h[1]) && cells[(r + h[2]) * COLS + (c + h[3])].side == NONE_SIDE)
                    push(r + h[0], c + h[1]);
            }
        } else if (et == CHARIOT) {
            for (auto& d : ORTHO) {
                for (int nr = r + d[0], nc = c + d[1]; isInside(nr, nc); nr += d[0], nc += d[1]) {
                    int to = nr * COLS + nc;
                    if (cells[to].side == NONE_SIDE) { if (!capturesOnly) moves.push_back(Move{sq, to, 0}); }
                    else { if (cells[to].side != side) moves.push_back(Move{sq, to, 0}); break; }
                }
            }
        } else if (et == CANNON) {
            for (auto& d : ORTHO) {
                bool mount = false;
                for (int nr = r + d[0], nc = c + d[1]; isInside(nr, nc); nr += d[0], nc += d[1]) {
                    int to = nr * COLS + nc;
                    if (!mount) {
                        if (cells[to].side == NONE_SIDE) { if (!capturesOnly) moves.push_back(Move{sq, to, 0}); }
                        else mount = true;
                    } else if (cells[to].side != NONE_SIDE) {
                        if (cells[to].side != side) moves.push_back(Move{sq, to, 0});
                        break;
                    }
                }
            }
        } else if (et == SOLDIER) {
            push(r + ((side == RED) ? -1 : 1), c);
            if ((side == RED) ? (r <= 4) : (r >= 5)) { push(r, c - 1); push(r, c + 1); }
        } else if (et == EMPTY) {
            push(r + ((side == RED) ? -1 : 1), c);
            push(r, c - 1);
            push(r, c + 1);
            for (auto& d : DIAG) push(r + d[0], c + d[1]);
        }
    }
}

} // namespace JieqiCpp
