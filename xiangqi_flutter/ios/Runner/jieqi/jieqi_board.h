#pragma once
#include "jieqi_types.h"
#include <string>
#include <vector>

namespace JieqiCpp {

class JieqiBoard {
public:
    Cell cells[SQUARES];
    int expectedHiddenVal[2] = {320, 320};

    void parseFen(const std::string& fen, Side& sideToMove);
    void computeExpectedHiddenValues();
    bool isKingInCheck(Side side) const;
    void generatePseudoMoves(Side side, std::vector<Move>& moves, bool capturesOnly = false) const;
    UndoInfo makeMove(const Move& m);
    void unmakeMove(const Move& m, const UndoInfo& u);
    static std::string moveToUcci(const Move& m);
};

} // namespace JieqiCpp
