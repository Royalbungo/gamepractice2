/*
 * lf_game.c — 《午夜失物招領》遊戲邏輯實作（純 C）
 */
#include "lf_game.h"
#include <string.h>

void lf_game_init(lf_game_t *g, const lf_case_def_t *case_def) {
    memset(g, 0, sizeof(*g));
    g->case_def = case_def;
    g->phase = LF_PHASE_INVESTIGATE;
    g->handed_to = LF_VISITOR_COUNT;
    g->handed_correct = false;
}

const lf_case_def_t *lf_game_case(const lf_game_t *g) {
    return g->case_def;
}

const char *lf_game_examine(lf_game_t *g, lf_clue_t clue) {
    if (clue < 0 || clue >= LF_CLUE_COUNT) {
        return NULL;
    }
    g->clue_seen[clue] = true;
    return g->case_def->clues[clue].examine_text;
}

const char *lf_game_ask(lf_game_t *g, lf_visitor_t visitor) {
    if (visitor < 0 || visitor >= LF_VISITOR_COUNT) {
        return NULL;
    }
    g->visitor_asked[visitor] = true;
    return g->case_def->visitors[visitor].claim_text;
}

bool lf_game_claim_is_true(const lf_game_t *g, lf_visitor_t visitor) {
    if (visitor < 0 || visitor >= LF_VISITOR_COUNT) {
        return false;
    }
    lf_clue_t c = g->case_def->visitors[visitor].claim_clue;
    return g->case_def->clues[c].present;
}

const char *lf_game_return(lf_game_t *g, lf_visitor_t visitor) {
    if (visitor < 0 || visitor >= LF_VISITOR_COUNT) {
        return NULL;
    }
    g->phase = LF_PHASE_RESOLVED;
    g->handed_to = visitor;
    g->handed_correct = (visitor == g->case_def->correct_owner);
    return g->handed_correct ? g->case_def->correct_ending
                             : g->case_def->wrong_ending;
}

bool lf_game_is_over(const lf_game_t *g) {
    return g->phase == LF_PHASE_RESOLVED;
}