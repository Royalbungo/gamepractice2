/*
 * lf_core.cpp — 《午夜失物招領》C++ 包裝層實作
 */
#include "lf_core.h"
#include <godot_cpp/variant/utility_functions.hpp>

namespace godot {

void LostFoundCore::_bind_methods() {
    ClassDB::bind_method(D_METHOD("load_umbrella_case"), &LostFoundCore::load_umbrella_case);
    ClassDB::bind_method(D_METHOD("examine", "clue"), &LostFoundCore::examine);
    ClassDB::bind_method(D_METHOD("ask", "visitor"), &LostFoundCore::ask);
    ClassDB::bind_method(D_METHOD("claim_is_true", "visitor"), &LostFoundCore::claim_is_true);
    ClassDB::bind_method(D_METHOD("return_item", "visitor"), &LostFoundCore::return_item);
    ClassDB::bind_method(D_METHOD("is_over"), &LostFoundCore::is_over);
    ClassDB::bind_method(D_METHOD("correct_owner"), &LostFoundCore::correct_owner);
}

bool LostFoundCore::load_umbrella_case() {
    const lf_case_def_t *c = lf_case_umbrella();
    if (c == nullptr) {
        return false;
    }
    lf_game_init(&game, c);
    inited = true;
    return true;
}

String LostFoundCore::examine(int clue) {
    if (!inited) {
        return String();
    }
    const char *txt = lf_game_examine(&game, (lf_clue_t)clue);
    return txt ? String::utf8(txt) : String();
}

String LostFoundCore::ask(int visitor) {
    if (!inited) {
        return String();
    }
    const char *txt = lf_game_ask(&game, (lf_visitor_t)visitor);
    return txt ? String::utf8(txt) : String();
}

bool LostFoundCore::claim_is_true(int visitor) {
    if (!inited) {
        return false;
    }
    return lf_game_claim_is_true(&game, (lf_visitor_t)visitor);
}

String LostFoundCore::return_item(int visitor) {
    if (!inited) {
        return String();
    }
    const char *txt = lf_game_return(&game, (lf_visitor_t)visitor);
    return txt ? String::utf8(txt) : String();
}

bool LostFoundCore::is_over() const {
    if (!inited) {
        return false;
    }
    return lf_game_is_over(&game);
}

int LostFoundCore::correct_owner() const {
    if (!inited) {
        return -1;
    }
    return (int)game.case_def->correct_owner;
}

} // namespace godot