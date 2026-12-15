/*
 * lf_core.h — 《午夜失物招領》C++ 包裝層（godot-cpp）
 *
 * 把純 C 核心（lf_game.c）包成 Godot 可用的類別，
 * 讓 GDScript 能直接呼叫案件邏輯。
 */
#ifndef LF_CORE_H
#define LF_CORE_H

#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/core/class_db.hpp>

#include "lf_game.h"

namespace godot {

class LostFoundCore : public RefCounted {
    GDCLASS(LostFoundCore, RefCounted)

private:
    lf_game_t game;
    bool inited = false;

protected:
    static void _bind_methods();

public:
    LostFoundCore() = default;
    ~LostFoundCore() = default;

    // 載入雨傘案，回傳是否成功
    bool load_umbrella_case();

    // 檢視線索（0..2），回傳描述文字
    String examine(int clue);

    // 詢問來客（0..1），回傳聲稱文字
    String ask(int visitor);

    // 某來客聲稱是否屬實
    bool claim_is_true(int visitor);

    // 交還物品給某來客，回傳結局文字
    String return_item(int visitor);

    // 遊戲是否結束
    bool is_over() const;

    // 真正物主索引（0=A 瘦高男人，1=B 短髮女人）
    int correct_owner() const;
};

} // namespace godot

#endif // LF_CORE_H