/*
 * lf_game.h — 《午夜失物招領》遊戲邏輯（純 C，不依賴 Godot）
 *
 * 管理執行期狀態：玩家查看了哪些線索、詢問了哪位來客、最後把傘交給誰。
 * 這層只做純邏輯判斷，方便獨立測試，之後再包進 Godot。
 */
#ifndef LF_GAME_H
#define LF_GAME_H

#include "lf_data.h"

#ifdef __cplusplus
extern "C" {
#endif

/* 遊戲階段 */
typedef enum {
    LF_PHASE_INVESTIGATE = 0, /* 調查中：可查看、可詢問 */
    LF_PHASE_RESOLVED,        /* 已交還：等待結局 */
} lf_phase_t;

/* 遊戲執行期狀態 */
typedef struct {
    const lf_case_def_t *case_def; /* 指向案件定義（只讀） */
    lf_phase_t phase;              /* 目前階段 */

    bool clue_seen[LF_CLUE_COUNT];     /* 每條線索是否已被檢視 */
    bool visitor_asked[LF_VISITOR_COUNT]; /* 每位來客是否已被詢問 */

    lf_visitor_t handed_to; /* 最終交給誰（未交則為 LF_VISITOR_COUNT） */
    bool handed_correct;    /* 是否交對人 */
} lf_game_t;

/* 初始化一個遊戲，綁定案件定義 */
void lf_game_init(lf_game_t *g, const lf_case_def_t *case_def);

/* 取得目前案件定義 */
const lf_case_def_t *lf_game_case(const lf_game_t *g);

/* 檢視線索：標記為已檢視，回傳該線索的描述文字 */
const char *lf_game_examine(lf_game_t *g, lf_clue_t clue);

/* 詢問來客：標記為已詢問，回傳該來客的聲稱文字 */
const char *lf_game_ask(lf_game_t *g, lf_visitor_t visitor);

/* 某位來客的聲稱是否屬實（其聲稱的線索是否真的存在） */
bool lf_game_claim_is_true(const lf_game_t *g, lf_visitor_t visitor);

/* 把物品交給某位來客，結束遊戲。回傳結局文字。 */
const char *lf_game_return(lf_game_t *g, lf_visitor_t visitor);

/* 遊戲是否已結束 */
bool lf_game_is_over(const lf_game_t *g);

#ifdef __cplusplus
}
#endif

#endif /* LF_GAME_H */